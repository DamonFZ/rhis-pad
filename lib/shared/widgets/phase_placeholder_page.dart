import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/demo_mode/demo_mode_controller.dart';
import '../../core/providers/connection_status_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../features/auth/providers/auth_controller.dart';
import '../../features/dictionaries/providers/dictionary_controller.dart';

class PhasePlaceholderPage extends ConsumerWidget {
  const PhasePlaceholderPage({
    super.key,
    required this.moduleName,
    required this.icon,
    required this.description,
    required this.contractStatus,
  });

  final String moduleName;
  final IconData icon;
  final String description;
  final String contractStatus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dictionary = ref.watch(dictionaryControllerProvider);
    final isDemoMode = ref.watch(
      demoModeControllerProvider.select((state) => state.enabled),
    );
    final bundle = dictionary.bundle;
    final assessment = bundle.assessmentDictionary;
    final fetchedAt = dictionary.fetchedAt == null
        ? '尚未成功同步'
        : '最近同步 ${DateFormat('MM-dd HH:mm').format(dictionary.fetchedAt!.toLocal())}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
      children: [
        Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFFE2F0EF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: AppColors.primary, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    moduleName,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            if (!isDemoMode)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2F5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'PHASE 0 · 骨架就绪',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
        if (!isDemoMode) ...[
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8EB),
              border: Border.all(color: const Color(0xFFF0D9AE)),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: AppColors.warning),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    contractStatus,
                    style: const TextStyle(
                      color: Color(0xFF79520F),
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 7,
                child: _DictionaryPreview(
                  moduleName: moduleName,
                  employees: bundle.employees.length,
                  packages: bundle.rehabPackages.length,
                  campaigns: bundle.campaigns.length,
                  appointmentStatuses: bundle.appointmentStatuses.length,
                  consumptionSources: bundle.consumptionSourceTypes.length,
                  assessmentTypes: assessment.assessmentTypes.length,
                  assessmentStatuses: assessment.statuses.length,
                  circumferenceFields: assessment.circumference.fields.length,
                  flexibilityFields: assessment.flexibility.fields.length,
                  postureViews: assessment.postureTags.views.length,
                  postureFields: assessment.postureTags.views.fold(
                    0,
                    (count, view) => count + view.fields.length,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 5,
                child: _DeviceStatus(
                  fetchedAt: fetchedAt,
                  hasCache: dictionary.hasCache,
                  isLoading: dictionary.isLoading,
                  errorMessage: dictionary.errorMessage,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _DictionaryPreview extends StatelessWidget {
  const _DictionaryPreview({
    required this.moduleName,
    required this.employees,
    required this.packages,
    required this.campaigns,
    required this.appointmentStatuses,
    required this.consumptionSources,
    required this.assessmentTypes,
    required this.assessmentStatuses,
    required this.circumferenceFields,
    required this.flexibilityFields,
    required this.postureViews,
    required this.postureFields,
  });

  final String moduleName;
  final int employees;
  final int packages;
  final int campaigns;
  final int appointmentStatuses;
  final int consumptionSources;
  final int assessmentTypes;
  final int assessmentStatuses;
  final int circumferenceFields;
  final int flexibilityFields;
  final int postureViews;
  final int postureFields;

  @override
  Widget build(BuildContext context) {
    final items = switch (moduleName) {
      '预约看板' => [
        _Metric('预约状态', appointmentStatuses, '项'),
        _Metric('可预约员工', employees, '人'),
        _Metric('消费来源', consumptionSources, '项'),
      ],
      '客户档案' => [
        _Metric('在岗员工', employees, '人'),
        _Metric('康复套餐字典', packages, '项'),
        _Metric('生效活动', campaigns, '个'),
      ],
      '体态评估' => [
        _Metric('评估类型', assessmentTypes, '项'),
        _Metric('围度字段', circumferenceFields, '项'),
        _Metric('柔韧字段', flexibilityFields, '项'),
        _Metric('体态字段', postureFields, '项'),
      ],
      _ => [
        _Metric('在岗员工', employees, '人'),
        _Metric('评估状态', assessmentStatuses, '项'),
        _Metric('体态视图', postureViews, '组'),
      ],
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('已加载基础字典', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            const Text(
              '数量来自 GET /dictionaries/init，仅用于联调验收。',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: items
                  .map(
                    (item) => SizedBox(
                      width: 150,
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.label,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text.rich(
                              TextSpan(
                                text: '${item.value}',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 30,
                                  fontWeight: FontWeight.w700,
                                ),
                                children: [
                                  TextSpan(
                                    text: ' ${item.unit}',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric {
  const _Metric(this.label, this.value, this.unit);

  final String label;
  final int value;
  final String unit;
}

class _DeviceStatus extends ConsumerWidget {
  const _DeviceStatus({
    required this.fetchedAt,
    required this.hasCache,
    required this.isLoading,
    required this.errorMessage,
  });

  final String fetchedAt;
  final bool hasCache;
  final bool isLoading;
  final String? errorMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connection = ref.watch(connectionStatusProvider);
    final isAuthenticated = ref.watch(
      authControllerProvider.select((state) => state.isAuthenticated),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('设备与同步状态', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 18),
            _StatusRow(
              label: '服务器',
              value: switch (connection) {
                ConnectionStatus.online => '连接正常',
                ConnectionStatus.offline => '当前不可达',
                ConnectionStatus.unknown => '等待请求',
              },
              color: connection == ConnectionStatus.offline
                  ? AppColors.danger
                  : AppColors.success,
            ),
            _StatusRow(
              label: '字典',
              value: isLoading ? '正在同步…' : fetchedAt,
              color: AppColors.textPrimary,
            ),
            _StatusRow(
              label: '离线缓存',
              value: hasCache ? '已保存在本机' : '暂无缓存',
              color: AppColors.textPrimary,
            ),
            _StatusRow(
              label: '登录会话',
              value: isAuthenticated ? '设备会话有效' : '未登录',
              color: AppColors.textPrimary,
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                errorMessage!,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.danger, fontSize: 13),
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              '财务与套餐数据仅展示后端返回结果，客户端不计算剩余次数或到期日。',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
