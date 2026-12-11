import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../dictionaries/providers/dictionary_controller.dart';
import '../data/consumptions_api.dart';
import 'signature_pad_dialog.dart';

Future<void> showAnonymousOrderDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const AnonymousOrderDialog(),
  );
}

class AnonymousOrderDialog extends ConsumerStatefulWidget {
  const AnonymousOrderDialog({super.key});

  @override
  ConsumerState<AnonymousOrderDialog> createState() =>
      _AnonymousOrderDialogState();
}

class _AnonymousOrderDialogState extends ConsumerState<AnonymousOrderDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController(text: '0');
  final _contentController = TextEditingController();
  final Set<int> _therapistIds = {};
  DateTime _treatmentDate = DateTime.now();
  String? _signatureDataUrl;
  bool _submitting = false;
  String? _errorText;

  @override
  void dispose() {
    _amountController.dispose();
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
    if (_therapistIds.isEmpty) {
      setState(() => _errorText = '请至少选择 1 名服务康复师');
      return;
    }
    setState(() {
      _submitting = true;
      _errorText = null;
    });
    try {
      final amountText = _amountController.text.trim();
      await ref.read(consumptionsApiProvider).anonymous(
        amount: amountText.isEmpty ? '0' : amountText,
        therapistIds: _therapistIds.toList(),
        treatmentDate: DateTimeUtils.formatDate(_treatmentDate),
        treatmentContent: _contentController.text.trim(),
        signature: _signatureDataUrl,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('体验开单成功')),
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
        TextButton(onPressed: _pickSignature, child: const Text('重新签名')),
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
                      Text('无档案体验开单',
                          style: Theme.of(context).textTheme.titleLarge),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: '金额',
                      prefixIcon: Icon(Icons.payments_outlined),
                      hintText: '0',
                    ),
                    validator: (value) {
                      final v = value?.trim() ?? '';
                      if (v.isEmpty) return null;
                      final n = double.tryParse(v);
                      if (n == null || n < 0) return '请输入不小于 0 的金额';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text('服务康复师（可多选，必填）',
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
                        label: Text(_submitting ? '提交中…' : '确认开单'),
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
