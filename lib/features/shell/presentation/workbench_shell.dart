import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/demo_mode/change_pin_dialog.dart';
import '../../../core/demo_mode/demo_mode_controller.dart';
import '../../../core/demo_mode/pin_unlock_dialog.dart';
import '../../../core/providers/connection_status_provider.dart';
import '../../../core/theme/app_theme.dart';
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demoEnabled = ref.watch(
      demoModeControllerProvider.select((state) => state.enabled),
    );
    final auth = ref.watch(authControllerProvider);
    final dictionary = ref.watch(dictionaryControllerProvider);
    final connection = ref.watch(connectionStatusProvider);
    final selectedIndex = _selectedIndex;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _TopStatusBar(
              deviceName: auth.deviceName,
              connection: connection,
              isRefreshing: dictionary.isLoading || auth.isRefreshing,
              isDemoMode: demoEnabled,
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
                  if (!demoEnabled) ...[
                    NavigationRail(
                      minWidth: 108,
                      labelType: NavigationRailLabelType.all,
                      selectedIndex: selectedIndex,
                      groupAlignment: -0.72,
                      leading: Padding(
                        padding: const EdgeInsets.only(bottom: 18, top: 8),
                        child: Column(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.health_and_safety,
                                color: Colors.white,
                                size: 28,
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
                      onDestinationSelected: (index) {
                        final path = workbenchDestinations[index].path;
                        if (path != currentLocation) {
                          context.go(path);
                        }
                      },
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
    );
  }
}

class _TopStatusBar extends StatelessWidget {
  const _TopStatusBar({
    required this.deviceName,
    required this.connection,
    required this.isRefreshing,
    required this.isDemoMode,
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
  final VoidCallback onRefresh;
  final ValueChanged<bool> onDemoToggle;
  final VoidCallback onExitDemo;
  final VoidCallback onChangePin;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Row(
        children: [
          if (isDemoMode) ...[
            const Icon(Icons.play_circle_outline, color: AppColors.primary),
            const SizedBox(width: 10),
            const Text(
              '客户演示模式',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 16),
            const Text(
              '仅展示当前业务视图',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ] else ...[
            const Text(
              '康复临床工作台',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 22),
            const Icon(
              Icons.tablet_android,
              size: 20,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 7),
            Text(
              deviceName,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 15,
              ),
            ),
          ],
          const Spacer(),
          _ConnectionPill(status: connection),
          const SizedBox(width: 12),
          if (!isDemoMode) ...[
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
            const SizedBox(width: 14),
            Row(
              children: [
                const Text(
                  '客户演示模式',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 8),
                Switch(value: isDemoMode, onChanged: onDemoToggle),
              ],
            ),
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
            FilledButton.tonalIcon(
              onPressed: onExitDemo,
              icon: const Icon(Icons.lock_outline),
              label: const Text('退出演示模式'),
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
