import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../dictionaries/providers/dictionary_controller.dart';
import '../../patients/models/patient_models.dart';
import '../../patients/providers/patient_detail_controller.dart';
import '../data/consumptions_api.dart';
import 'signature_pad_dialog.dart';

Future<void> showQuickDeductDialog(
  BuildContext context, {
  required PatientSummary patient,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => QuickDeductDialog(patient: patient),
  );
}

class QuickDeductDialog extends ConsumerStatefulWidget {
  const QuickDeductDialog({super.key, required this.patient});

  final PatientSummary patient;

  @override
  ConsumerState<QuickDeductDialog> createState() =>
      _QuickDeductDialogState();
}

class _QuickDeductDialogState extends ConsumerState<QuickDeductDialog> {
  final _formKey = GlobalKey<FormState>();
  final _contentController = TextEditingController();
  late List<PatientPackage> _activePackages;
  int? _packageId;
  int _deducted = 1;
  final Set<int> _therapistIds = {};
  DateTime _treatmentDate = DateTime.now();
  String? _signatureDataUrl;
  bool _submitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _activePackages =
        widget.patient.activePackages.where((p) => p.isActive).toList();
    if (_activePackages.length == 1) {
      _packageId = _activePackages.first.id;
    }
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickSignature() async {
    final result = await showSignaturePadDialog(context);
    if (result != null) {
      setState(() => _signatureDataUrl = result);
    }
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!_formKey.currentState!.validate()) return;
    if (_packageId == null) {
      setState(() => _errorText = '请选择套餐');
      return;
    }
    if (_therapistIds.isEmpty) {
      setState(() => _errorText = '请至少选择 1 名服务康复师');
      return;
    }
    setState(() {
      _submitting = true;
      _errorText = null;
    });
    try {
      await ref.read(consumptionsApiProvider).deduct(
        patientProfileId: widget.patient.id,
        patientPackageId: _packageId!,
        deductedSessions: _deducted,
        therapistIds: _therapistIds.toList(),
        treatmentDate: DateTimeUtils.formatDate(_treatmentDate),
        treatmentContent: _contentController.text.trim(),
        signature: _signatureDataUrl,
      );
      await ref.read(patientDetailControllerProvider.notifier).refresh();
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('划扣成功，已刷新客户余额')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorText = error is ApiException ? error.message : error.toString();
      });
    }
  }

  Widget _signatureTrigger() {
    if (_signatureDataUrl == null) {
      return OutlinedButton.icon(
        onPressed: _pickSignature,
        icon: const Icon(Icons.draw_outlined),
        label: const Text('点击客户签名（选填）'),
      );
    }
    final bytes = base64Decode(
      _signatureDataUrl!.replaceFirst('data:image/png;base64,', ''),
    );
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.outline),
            borderRadius: BorderRadius.circular(6),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.memory(bytes, width: 90, height: 50, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(width: 10),
        TextButton(
          onPressed: _pickSignature,
          child: const Text('重新签名'),
        ),
        TextButton(
          onPressed: () => setState(() => _signatureDataUrl = null),
          child: const Text('清除'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final employees = ref.watch(
      dictionaryControllerProvider.select((s) => s.bundle.employees),
    );

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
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
                      Text('快速划扣',
                          style: Theme.of(context).textTheme.titleLarge),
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
                      labelText: '选择有效套餐',
                      prefixIcon: Icon(Icons.card_membership_outlined),
                    ),
                    items: [
                      for (final p in _activePackages)
                        DropdownMenuItem(
                          value: p.id,
                          child: Text(
                            '${p.packageName} · 剩余 ${p.remainingSessions} 次',
                          ),
                        ),
                    ],
                    onChanged: _activePackages.isEmpty
                        ? null
                        : (value) => setState(() => _packageId = value),
                    validator: (_) =>
                        _packageId == null ? '请选择套餐' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    initialValue: '$_deducted',
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '扣减次数',
                      prefixIcon: Icon(Icons.exposure_minus_1),
                    ),
                    onChanged: (value) {
                      final n = int.tryParse(value.trim());
                      if (n != null && n >= 1) {
                        _deducted = n;
                      }
                    },
                    validator: (value) {
                      final n = int.tryParse(value?.trim() ?? '');
                      if (n == null || n < 1) return '请输入 ≥1 的正整数';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text('服务康复师（可多选）',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final e in employees)
                        FilterChip(
                          label: Text(e.name),
                          selected: _therapistIds.contains(e.id),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _therapistIds.add(e.id);
                              } else {
                                _therapistIds.remove(e.id);
                              }
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _treatmentDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() => _treatmentDate = picked);
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: '康复日期',
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(
                        DateFormat('yyyy-MM-dd').format(_treatmentDate),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _contentController,
                    maxLines: 2,
                    minLines: 1,
                    decoration: const InputDecoration(
                      labelText: '康复内容（选填）',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _signatureTrigger(),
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
                        label: Text(_submitting ? '提交中…' : '确认划扣'),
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
