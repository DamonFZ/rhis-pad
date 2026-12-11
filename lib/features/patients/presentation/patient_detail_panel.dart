import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/demo_mode/demo_mode_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/breakpoints.dart';
import '../../consumptions/models/consumption_models.dart';
import '../../consumptions/providers/consumption_entries.dart';
import '../models/patient_models.dart';
import '../providers/patient_detail_controller.dart';
import 'purchase_package_dialog.dart';
import 'upgrade_package_dialog.dart';

class PatientDetailPanel extends ConsumerStatefulWidget {
  const PatientDetailPanel({super.key, required this.patientId});

  final int patientId;

  @override
  ConsumerState<PatientDetailPanel> createState() =>
      _PatientDetailPanelState();
}

class _PatientDetailPanelState extends ConsumerState<PatientDetailPanel> {
  int? _loadedId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadedId != widget.patientId) {
      _loadedId = widget.patientId;
      Future(() {
        if (mounted) {
          ref
              .read(patientDetailControllerProvider.notifier)
              .load(widget.patientId);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(patientDetailControllerProvider);
    final demo = ref.watch(
      demoModeControllerProvider.select((s) => s.enabled),
    );

    if (state.isLoading && state.detail == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.detail == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.person_search_outlined,
                size: 56, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            Text(
              state.errorMessage ?? '选择左侧客户查看详情',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    final detail = state.detail!;
    final active = detail.packages.where((p) => p.isActive).toList();
    final history = detail.packages.where((p) => !p.isActive).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        _buildHeader(detail, demo),
        const SizedBox(height: 16),
        _buildActions(detail, demo),
        const SizedBox(height: 20),
        _SectionTitle(title: '有效套餐（${active.length}）'),
        const SizedBox(height: 10),
        if (active.isEmpty)
          const _EmptyHint(text: '暂无有效套餐'),
        for (final pkg in active)
          _PackageCard(
            pkg: pkg,
            demo: demo,
            onUpgrade: demo
                ? null
                : () => showUpgradePackageDialog(
                    context,
                    patient: detail.patient,
                    sourcePackage: pkg,
                  ),
          ),
        const SizedBox(height: 20),
        _SectionTitle(title: '历史套餐（${history.length}）'),
        const SizedBox(height: 10),
        if (history.isEmpty)
          const _EmptyHint(text: '暂无历史套餐'),
        for (final pkg in history)
          _PackageCard(pkg: pkg, demo: demo, isHistory: true),
        const SizedBox(height: 20),
        _SectionTitle(title: '近期消费记录'),
        const SizedBox(height: 10),
        if (detail.recentConsumptions.isEmpty)
          const _EmptyHint(text: '暂无消费记录'),
        for (final record in detail.recentConsumptions)
          _ConsumptionTile(record: record, hideAmount: demo),
      ],
    );
  }

  Widget _buildHeader(PatientDetailResponse detail, bool demo) {
    final p = detail.patient;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    p.name.isNotEmpty ? p.name.characters.first : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        [
                          '编号 ${p.patientId}',
                          if (p.phone != null && p.phone!.isNotEmpty)
                            p.phone!,
                          if (p.membershipNo != null &&
                              p.membershipNo!.isNotEmpty)
                            '会员 ${p.membershipNo}',
                        ].join(' · '),
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                if (!demo)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7F6EE),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${p.totalRemainingSessions}',
                          style: const TextStyle(
                            color: AppColors.success,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Text(
                          '可用总次数',
                          style: TextStyle(
                            color: AppColors.success,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            if (p.initialSymptoms != null &&
                p.initialSymptoms!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                '初始症状：${p.initialSymptoms}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActions(PatientDetailResponse detail, bool demo) {
    final deductLauncher = ref.watch(quickDeductEntryProvider);
    final isTablet = Breakpoints.isTablet(context);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        FilledButton.icon(
          onPressed: deductLauncher == null
              ? null
              : () => deductLauncher(context, detail.patient),
          icon: const Icon(Icons.flash_on_outlined),
          label: const Text('快速划扣'),
        ),
        if (!demo)
          OutlinedButton.icon(
            onPressed: () => showPurchasePackageDialog(
              context,
              patient: detail.patient,
            ),
            icon: const Icon(Icons.add_card_outlined),
            label: const Text('购买套餐'),
          ),
        if (isTablet && !demo)
          OutlinedButton.icon(
            onPressed: () => ref
                .read(patientDetailControllerProvider.notifier)
                .refresh(),
            icon: const Icon(Icons.refresh),
            label: const Text('刷新'),
          ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Text(text,
          style: const TextStyle(color: AppColors.textSecondary)),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.pkg,
    required this.demo,
    this.isHistory = false,
    this.onUpgrade,
  });

  final PatientPackage pkg;
  final bool demo;
  final bool isHistory;
  final VoidCallback? onUpgrade;

  @override
  Widget build(BuildContext context) {
    final validity = pkg.isPermanent
        ? '永久有效'
        : (pkg.expiryDate ?? '—');
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    pkg.packageName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${pkg.remainingSessions}/${pkg.totalSessions} 次',
                  style: TextStyle(
                    color: isHistory
                        ? AppColors.textSecondary
                        : AppColors.success,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '编号 ${pkg.packageCode} · 类型 ${pkg.packageType}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '购买：${pkg.purchaseDate} · 到期：$validity',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            if (!demo) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 14,
                children: [
                  if (pkg.price != null) Text('售价 ¥${pkg.price}'),
                  if (pkg.originalPrice != null)
                    Text('原价 ¥${pkg.originalPrice}'),
                  if (pkg.averagePrice != null)
                    Text('均价 ¥${pkg.averagePrice}'),
                ],
              ),
            ],
            if (!isHistory && onUpgrade != null) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onUpgrade,
                  icon: const Icon(Icons.arrow_upward, size: 18),
                  label: const Text('升级套餐'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ConsumptionTile extends StatelessWidget {
  const _ConsumptionTile({required this.record, required this.hideAmount});

  final ConsumptionRecord record;
  final bool hideAmount;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          radius: 18,
          backgroundColor: record.isAnonymous
              ? const Color(0xFFF1EFE9)
              : const Color(0xFFE7F0FA),
          child: Icon(
            record.isAnonymous
                ? Icons.person_outline
                : Icons.receipt_long_outlined,
            size: 20,
            color: AppColors.textSecondary,
          ),
        ),
        title: Text(
          record.treatmentContent?.isNotEmpty == true
              ? record.treatmentContent!
              : (record.packageName ?? record.sourceLabel),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          [
            record.treatmentDate ?? '',
            record.sourceLabel,
            if (record.packageName != null &&
                record.packageName!.isNotEmpty)
              record.packageName!,
            if (record.therapists.isNotEmpty)
              '康复师：${record.therapists.map((t) => t.name).join('、')}',
          ].where((e) => e.isNotEmpty).join(' · '),
        ),
        trailing: hideAmount || (record.amount?.isEmpty ?? true)
            ? null
            : Text(
                '¥${record.amount}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
      ),
    );
  }
}
