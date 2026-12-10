import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/providers/connection_status_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../dictionaries/providers/dictionary_controller.dart';
import '../providers/auth_controller.dart';

class SessionAcceptancePage extends ConsumerWidget {
  const SessionAcceptancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final dictionary = ref.watch(dictionaryControllerProvider);
    final connection = ref.watch(connectionStatusProvider);
    final session = auth.session;
    final bundle = dictionary.bundle;
    final fetchedAt = dictionary.fetchedAt == null
        ? '尚未同步'
        : DateFormat('MM-dd HH:mm:ss').format(dictionary.fetchedAt!.toLocal());

    return Scaffold(
      appBar: AppBar(
        title: const Text('设备登录与字典验收'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: OutlinedButton.icon(
              onPressed: dictionary.isLoading
                  ? null
                  : () => ref
                        .read(authControllerProvider.notifier)
                        .refreshDictionaries(),
              icon: dictionary.isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
              label: const Text('刷新字典'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 24),
            child: TextButton.icon(
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).logout(),
              icon: const Icon(Icons.logout),
              label: const Text('注销'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (auth.errorMessage != null)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                auth.errorMessage!,
                style: const TextStyle(color: AppColors.warning),
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '当前登录',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 20),
                        _InfoRow(
                          label: '员工',
                          value: session?.user.name ?? '正在恢复…',
                        ),
                        _InfoRow(
                          label: '账号',
                          value:
                              session?.user.username ??
                              session?.user.email ??
                              '—',
                        ),
                        _InfoRow(
                          label: '岗位',
                          value: session?.user.position ?? '未提供',
                        ),
                        _InfoRow(label: '设备', value: auth.deviceName),
                        _InfoRow(
                          label: '权限',
                          value: '${session?.abilities.length ?? 0} 项',
                        ),
                        _InfoRow(
                          label: '网络',
                          value: switch (connection) {
                            ConnectionStatus.online => '已连接服务器',
                            ConnectionStatus.offline => '网络异常',
                            ConnectionStatus.unknown => '等待请求',
                          },
                        ),
                        _InfoRow(
                          label: 'API',
                          value: ref.watch(apiBaseUrlProvider),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '字典同步',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 20),
                        _InfoRow(label: '最近成功', value: fetchedAt),
                        _InfoRow(
                          label: '本地缓存',
                          value: dictionary.hasCache ? '已缓存' : '无',
                        ),
                        _InfoRow(
                          label: '员工',
                          value: '${bundle.employees.length} 人',
                        ),
                        _InfoRow(
                          label: '康复套餐',
                          value: '${bundle.rehabPackages.length} 项',
                        ),
                        _InfoRow(
                          label: '生效活动',
                          value: '${bundle.campaigns.length} 个',
                        ),
                        _InfoRow(
                          label: '评估字段',
                          value:
                              '围度 ${bundle.assessmentDictionary.circumference.fields.length} · '
                              '柔韧 ${bundle.assessmentDictionary.flexibility.fields.length} · '
                              '体态视图 ${bundle.assessmentDictionary.postureTags.views.length}',
                        ),
                        _InfoRow(
                          label: '预约状态',
                          value: '${bundle.appointmentStatuses.length} 项',
                        ),
                        _InfoRow(
                          label: '消费来源',
                          value: '${bundle.consumptionSourceTypes.length} 项',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('权限能力', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: (session?.abilities ?? const [])
                        .map(
                          (ability) => Chip(
                            label: Text(ability),
                            backgroundColor: const Color(0xFFEAF3F3),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 15,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
