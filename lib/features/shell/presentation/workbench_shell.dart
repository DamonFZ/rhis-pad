import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/demo_mode/change_pin_dialog.dart';
import '../../../core/demo_mode/demo_mode_controller.dart';
import '../../../core/demo_mode/pin_unlock_dialog.dart';
import '../../../core/providers/connection_status_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/breakpoints.dart';
import '../../auth/providers/auth_controller.dart';
import '../../dictionaries/providers/dictionary_controller.dart';

class WorkbenchDestination {
  const WorkbenchDestination({
    required this.path,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const workbenchDestinations = [
  WorkbenchDestination(
    path: '/appointments',
    label: '预约看板',
    icon: Icons.calendar_month_outlined,
    selectedIcon: Icons.calendar_month,
  ),
  WorkbenchDestination(
    path: '/patients',
    label: '客户档案',
    icon: Icons.folder_shared_outlined,
    selectedIcon: Icons.folder_shared,
  ),
  WorkbenchDestination(
    path: '/assessments',
    label: '体态评估',
    icon: Icons.accessibility_new_outlined,
    selectedIcon: Icons.accessibility_new,
  ),
  WorkbenchDestination(
    path: '/imaging',
    label: '影像对比',
    icon: Icons.compare_outlined,
    selectedIcon: Icons.compare,
  ),
  WorkbenchDestination(
    path: '/spine-mapping',
    label: '神经映射',
    icon: Icons.hub_outlined,
    selectedIcon: Icons.hub,
  ),
];

class WorkbenchShell extends ConsumerWidget {
  const WorkbenchShell({
    super.key,
    required this.navigationShell,
    required this.currentLocation,
  });

  final Widget navigationShell;
  final String currentLocation;

  int get _selectedIndex {
    final index = workbenchDestinations.indexWhere(
      (destination) => currentLocation.startsWith(destination.path),
    );
    return index < 0 ? 0 : index;
  }

  Future<void> _onDemoToggle(
    BuildContext context,
    WidgetRef ref,
    bool value,
  ) async {
    final controller = ref.read(demoModeControllerProvider.notifier);
    if (value) {
      await controller.enter();
      return;
    }
    if (!context.mounted) {
      return;
    }
    await showPinUnlockDialog(context);
  }

  void _goTo(BuildContext context, int index) {
    final path = workbenchDestinations[index].path;
    if (path != currentLocation) {
      context.go(path);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demoEnabled = ref.watch(
      demoModeControllerProvider.select((state) => state.enabled),
    );
    final auth = ref.watch(authControllerProvider);
    final dictionary = ref.watch(dictionaryControllerProvider);
    final connection = ref.watch(connectionStatusProvider);
    final selectedIndex = _selectedIndex;

    final isTablet = Breakpoints.isTablet(context);
    final showNav = !demoEnabled;
    final showRail = showNav && isTablet;
    final showBottomBar = showNav && !isTablet;

    return Scaffold(
      body: SafeArea(
        top: true,
        bottom: false,
        child: Column(
          children: [
            _TopStatusBar(
              deviceName: auth.deviceName,
              connection: connection,
              isRefreshing: dictionary.isLoading || auth.isRefreshing,
              isDemoMode: demoEnabled,
              compact: !isTablet,
              onRefresh: () => ref
                  .read(authControllerProvider.notifier)
                  .refreshDictionaries(),
              onDemoToggle: (value) => _onDemoToggle(context, ref, value),
              onExitDemo: () => showPinUnlockDialog(context),
              onChangePin: () => showChangePinDialog(context),
              onLogout: demoEnabled
                  ? null
                  : () => ref.read(authControllerProvider.notifier).logout(),
            ),
            const Divider(height: 1),
            Expanded(
              child: Row(
                children: [
                  if (showRail) ...[
                    NavigationRail(
                      minWidth: 104,
                      labelType: NavigationRailLabelType.all,
                      selectedIndex: selectedIndex,
                      groupAlignment: -0.72,
                      leading: Padding(
                        padding: const EdgeInsets.only(bottom: 18, top: 8),
                        child: Column(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.health_and_safety,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'RHIS',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      onDestinationSelected: (index) => _goTo(context, index),
                      destinations: [
                        for (final destination in workbenchDestinations)
                          NavigationRailDestination(
                            icon: Icon(destination.icon),
                            selectedIcon: Icon(destination.selectedIcon),
                            label: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(destination.label),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                  ],
                  Expanded(child: navigationShell),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: showBottomBar
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Divider(height: 1),
                NavigationBar(
                  selectedIndex: selectedIndex,
                  height: 64,
                  onDestinationSelected: (index) => _goTo(context, index),
                  destinations: [
                    for (final destination in workbenchDestinations)
                      NavigationDestination(
                        icon: Icon(destination.icon),
                        selectedIcon: Icon(destination.selectedIcon),
                        label: destination.label,
                      ),
                  ],
                ),
              ],
            )
          : null,
    );
  }
}

class _TopStatusBar extends StatelessWidget {
  const _TopStatusBar({
    required this.deviceName,
    required this.connection,
    required this.isRefreshing,
    required this.isDemoMode,
    required this.compact,
    required this.onRefresh,
    required this.onDemoToggle,
    required this.onExitDemo,
    required this.onChangePin,
    required this.onLogout,
  });

  final String deviceName;
  final ConnectionStatus connection;
  final bool isRefreshing;
  final bool isDemoMode;
  final bool compact;
  final VoidCallback onRefresh;
  final ValueChanged<bool> onDemoToggle;
  final VoidCallback onExitDemo;
  final VoidCallback onChangePin;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final titleStyle = TextStyle(
      fontSize: compact ? 16 : 19,
      fontWeight: FontWeight.w700,
    );

    return Container(
      height: compact ? 58 : 72,
      color: AppColors.surface,
      padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 22),
      child: Row(
        children: [
          if (isDemoMode) ...[
            const Icon(Icons.play_circle_outline, color: AppColors.primary),
            SizedBox(width: compact ? 8 : 10),
            Text(
              '客户演示模式',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: compact ? 15 : 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (!compact) ...[
              const SizedBox(width: 16),
              const Text(
                '仅展示当前业务视图',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
            ],
          ] else ...[
            Text('康复临床工作台', style: titleStyle),
            SizedBox(width: compact ? 12 : 22),
            const Icon(
              Icons.tablet_android,
              size: 18,
              color: AppColors.textSecondary,
            ),
            SizedBox(width: compact ? 5 : 7),
            Flexible(
              child: Text(
                deviceName,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ),
          ],
          const Spacer(),
          _ConnectionPill(status: connection),
          SizedBox(width: compact ? 8 : 12),
          if (!isDemoMode) ...[
            if (!compact)
              IconButton.outlined(
                tooltip: '刷新字典',
                onPressed: isRefreshing ? null : onRefresh,
                icon: isRefreshing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync),
              ),
            if (!compact) SizedBox(width: compact ? 8 : 14),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '演示',
                  style: TextStyle(
                    fontSize: compact ? 13 : 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                Switch(value: isDemoMode, onChanged: onDemoToggle),
              ],
            ),
            if (!compact) ...[
              const SizedBox(width: 6),
              IconButton(
                tooltip: '修改演示 PIN',
                onPressed: onChangePin,
                icon: const Icon(Icons.password_outlined),
              ),
              TextButton.icon(
                onPressed: onLogout,
                icon: const Icon(Icons.logout, size: 20),
                label: const Text('退出登录'),
              ),
            ] else ...[
              SizedBox(width: compact ? 2 : 0),
              PopupMenuButton<String>(
                tooltip: '更多',
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  if (value == 'pin') {
                    onChangePin();
                  } else if (value == 'logout') {
                    onLogout?.call();
                  } else if (value == 'refresh') {
                    onRefresh();
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'refresh', child: Text('刷新字典')),
                  const PopupMenuItem(value: 'pin', child: Text('修改演示 PIN')),
                  const PopupMenuItem(value: 'logout', child: Text('退出登录')),
                ],
              ),
            ],
          ] else ...[
            FilledButton.tonalIcon(
              onPressed: onExitDemo,
              icon: const Icon(Icons.lock_outline),
              label: Text(compact ? '退出演示' : '退出演示模式'),
            ),
          ],
        ],
      ),
    );
  }
}

class _ConnectionPill extends StatelessWidget {
  const _ConnectionPill({required this.status});

  final ConnectionStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (status) {
      ConnectionStatus.online => (
        '同步正常',
        AppColors.success,
        Icons.cloud_done_outlined,
      ),
      ConnectionStatus.offline => (
        '网络异常',
        AppColors.danger,
        Icons.cloud_off_outlined,
      ),
      ConnectionStatus.unknown => (
        '等待同步',
        AppColors.textSecondary,
        Icons.cloud_queue_outlined,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
