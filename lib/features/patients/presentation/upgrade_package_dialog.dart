import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../dictionaries/providers/dictionary_controller.dart';
import '../data/patients_api.dart';
import '../models/patient_models.dart';
import '../providers/patient_detail_controller.dart';
import 'purchase_package_dialog.dart';

Future<void> showUpgradePackageDialog(
  BuildContext context, {
  required PatientSummary patient,
  required PatientPackage sourcePackage,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => UpgradePackageDialog(
      patient: patient,
      sourcePackage: sourcePackage,
    ),
  );
}

class UpgradePackageDialog extends ConsumerStatefulWidget {
  const UpgradePackageDialog({
    super.key,
    required this.patient,
    required this.sourcePackage,
  });

  final PatientSummary patient;
  final PatientPackage sourcePackage;

  @override
  ConsumerState<UpgradePackageDialog> createState() =>
      _UpgradePackageDialogState();
}

class _UpgradePackageDialogState extends ConsumerState<UpgradePackageDialog> {
  final _formKey = GlobalKey<FormState>();
  final _diffController = TextEditingController();
  int? _targetPackageId;
  final Set<int> _salesEmployeeIds = {};
  int _salesType = 1;
  bool _submitting = false;
  String? _errorText;

  @override
  void dispose() {
    _diffController.dispose();
    super.dispose();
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
      final diffText = _diffController.text.trim();
      await ref.read(patientsApiProvider).upgrade(
        patientId: widget.patient.id,
        packageId: widget.sourcePackage.id,
        rehabPackageId: _targetPackageId!,
        salesEmployeeIds: _salesEmployeeIds.toList(),
        salesType: _salesType,
        diff: diffText.isEmpty ? null : diffText,
      );
      await ref.read(patientDetailControllerProvider.notifier).afterUpgrade();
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
                      Text('升级套餐', style: Theme.of(context).textTheme.titleLarge),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '原套餐：${widget.sourcePackage.packageName}'
                      '（剩余 ${widget.sourcePackage.remainingSessions} 次）',
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    initialValue: _targetPackageId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: '升级到康复套餐',
                      prefixIcon: Icon(Icons.arrow_circle_up_outlined),
                    ),
                    items: [
                      for (final p in packages)
                        if (p.id != widget.sourcePackage.id)
                          DropdownMenuItem(
                            value: p.id,
                            child: Text(
                              '${p.name} · ${p.price ?? '—'}元'
                              ' · ${p.totalSessions}次',
                            ),
                          ),
                    ],
                    onChanged: (value) =>
                        setState(() => _targetPackageId = value),
                    validator: (_) =>
                        _targetPackageId == null ? '请选择目标套餐' : null,
                  ),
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
                  TextFormField(
                    controller: _diffController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: '补差价金额（选填）',
                      prefixIcon: Icon(Icons.payments_outlined),
                      hintText: '由门店输入，客户端不自动计算',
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
                        label: Text(_submitting ? '提交中…' : '确认升级'),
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
