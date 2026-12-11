import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../dictionaries/providers/dictionary_controller.dart';
import '../data/patients_api.dart';
import '../models/patient_models.dart';
import '../providers/patient_detail_controller.dart';

const salesTypeOptions = <int, String>{
  1: '自主开发',
  2: '康复续卡',
  3: '协助开单',
};

Future<void> showPurchasePackageDialog(
  BuildContext context, {
  required PatientSummary patient,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => PurchasePackageDialog(patient: patient),
  );
}

class PurchasePackageDialog extends ConsumerStatefulWidget {
  const PurchasePackageDialog({super.key, required this.patient});

  final PatientSummary patient;

  @override
  ConsumerState<PurchasePackageDialog> createState() =>
      _PurchasePackageDialogState();
}

class _PurchasePackageDialogState extends ConsumerState<PurchasePackageDialog> {
  final _formKey = GlobalKey<FormState>();
  int? _packageId;
  final Set<int> _salesEmployeeIds = {};
  int _salesType = 1;
  DateTime _purchaseDate = DateTime.now();
  bool _submitting = false;
  String? _errorText;

  String? _activeCampaignHint(int? packageId) {
    if (packageId == null) return null;
    final campaigns = ref.read(dictionaryControllerProvider).bundle.campaigns;
    final today = DateTimeUtils.formatDate(DateTime.now());
    for (final campaign in campaigns) {
      if (campaign.startDate.compareTo(today) > 0 ||
          campaign.endDate.compareTo(today) < 0) {
        continue;
      }
      final rule = campaign.rules.where(
        (r) => r.rehabPackageId == packageId,
      );
      if (rule.isNotEmpty) {
        return '活动《${campaign.name}》期间预计赠 ${rule.first.extraCount} 次，'
            '最终以提交结果为准';
      }
    }
    return null;
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!_formKey.currentState!.validate()) return;
    if (_salesEmployeeIds.isEmpty) {
      setState(() => _errorText = '请至少选择 1 名开单员工');
      return;
    }
    setState(() {
      _submitting = true;
      _errorText = null;
    });
    try {
      await ref.read(patientsApiProvider).purchase(
        patientId: widget.patient.id,
        rehabPackageId: _packageId!,
        salesEmployeeIds: _salesEmployeeIds.toList(),
        salesType: _salesType,
        purchaseDate: DateTimeUtils.formatDate(_purchaseDate),
      );
      await ref.read(patientDetailControllerProvider.notifier).afterPurchase();
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorText = error is ApiException ? error.message : error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final packages = ref.watch(
      dictionaryControllerProvider.select((s) => s.bundle.rehabPackages),
    );
    final employees = ref.watch(
      dictionaryControllerProvider.select((s) => s.bundle.employees),
    );
    final hint = _activeCampaignHint(_packageId);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text('购买套餐', style: Theme.of(context).textTheme.titleLarge),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '客户：${widget.patient.name}（${widget.patient.patientId}）',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    initialValue: _packageId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: '康复套餐',
                      prefixIcon: Icon(Icons.card_membership_outlined),
                    ),
                    items: [
                      for (final p in packages)
                        DropdownMenuItem(
                          value: p.id,
                          child: Text(
                            '${p.name} · ${p.price ?? '—'}元'
                            ' · ${p.totalSessions}次',
                          ),
                        ),
                    ],
                    onChanged: (value) => setState(() => _packageId = value),
                    validator: (_) => _packageId == null ? '请选择套餐' : null,
                  ),
                  if (hint != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8EB),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.local_offer_outlined,
                              color: AppColors.warning, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(hint,
                                style: const TextStyle(
                                    color: Color(0xFF79520F), fontSize: 13)),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Text('开单员工（销售，可多选）',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final e in employees)
                        FilterChip(
                          label: Text(e.name),
                          selected: _salesEmployeeIds.contains(e.id),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _salesEmployeeIds.add(e.id);
                              } else {
                                _salesEmployeeIds.remove(e.id);
                              }
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    initialValue: _salesType,
                    decoration: const InputDecoration(
                      labelText: '提成类型',
                      prefixIcon: Icon(Icons.percent),
                    ),
                    items: [
                      for (final entry in salesTypeOptions.entries)
                        DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                    ],
                    onChanged: (value) =>
                        setState(() => _salesType = value ?? _salesType),
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _purchaseDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() => _purchaseDate = picked);
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: '购买日期',
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(DateFormat('yyyy-MM-dd').format(_purchaseDate)),
                    ),
                  ),
                  if (_errorText != null) ...[
                    const SizedBox(height: 12),
                    Text(_errorText!,
                        style: const TextStyle(color: AppColors.danger)),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _submitting
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Text('取消'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: _submitting ? null : _submit,
                        icon: _submitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.check),
                        label: Text(_submitting ? '提交中…' : '确认购买'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
