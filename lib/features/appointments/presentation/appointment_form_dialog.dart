import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../dictionaries/providers/dictionary_controller.dart';
import '../../patients/models/patient_models.dart';
import '../../patients/providers/patients_controller.dart';
import '../models/appointment_models.dart';
import '../providers/appointments_controller.dart';

Future<Appointment?> showAppointmentFormDialog(
  BuildContext context, {
  Appointment? existing,
  DateTime? initialStart,
}) {
  return showDialog<Appointment>(
    context: context,
    builder: (_) =>
        AppointmentFormDialog(existing: existing, initialStart: initialStart),
  );
}

class AppointmentFormDialog extends ConsumerStatefulWidget {
  const AppointmentFormDialog({super.key, this.existing, this.initialStart});

  final Appointment? existing;
  final DateTime? initialStart;

  @override
  ConsumerState<AppointmentFormDialog> createState() =>
      _AppointmentFormDialogState();
}

class _AppointmentFormDialogState extends ConsumerState<AppointmentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _guestNameController = TextEditingController();
  final _remarkController = TextEditingController();
  final _patientQueryController = TextEditingController();
  final _patientFocus = FocusNode();

  bool _isGuest = false;
  PatientSummary? _selectedPatient;
  int? _therapistId;
  int _status = AppointmentStatus.booked;
  DateTime? _start;
  DateTime? _end;
  bool _submitting = false;
  String? _errorText;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _isGuest = existing.isGuest;
      _guestNameController.text = existing.guestName ?? '';
      _remarkController.text = existing.remark ?? '';
      _therapistId = existing.therapistId;
      _status = existing.status;
      _start = existing.startDateTime;
      _end = existing.endDateTime;
      if (!existing.isGuest && existing.clientName.isNotEmpty) {
        _patientQueryController.text = existing.clientName;
      }
    } else {
      final init = widget.initialStart ?? DateTime.now();
      _start = DateTime(init.year, init.month, init.day, init.hour, 0);
      _end = _start!.add(const Duration(hours: 1));
    }
    _patientFocus.addListener(_onPatientFocusChange);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _guestNameController.dispose();
    _remarkController.dispose();
    _patientQueryController.dispose();
    _patientFocus
      ..removeListener(_onPatientFocusChange)
      ..dispose();
    super.dispose();
  }

  void _onPatientFocusChange() {
    if (!_patientFocus.hasFocus) {
      // 延迟收起，保证点击列表项先触发
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted) setState(() {});
      });
    }
  }

  void _onPatientQueryChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      ref.read(patientsListControllerProvider.notifier).search(value);
    });
  }

  void _pickStart() async {
    final picked = await _pickDateTime(_start ?? DateTime.now());
    if (picked != null) {
      setState(() {
        _start = picked;
        if (_end == null || !_end!.isAfter(picked)) {
          _end = picked.add(const Duration(hours: 1));
        }
      });
    }
  }

  void _pickEnd() async {
    final picked = await _pickDateTime(_end ?? _start ?? DateTime.now());
    if (picked != null) {
      setState(() => _end = picked);
    }
  }

  Future<DateTime?> _pickDateTime(DateTime initial) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) {
      return null;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) {
      return null;
    }
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!_formKey.currentState!.validate()) return;
    if (!_isGuest && _selectedPatient == null) {
      setState(() => _errorText = '请选择预约客户，或开启无档案预约');
      return;
    }
    if (_start == null || _end == null) {
      setState(() => _errorText = '请选择开始与结束时间');
      return;
    }
    if (!_end!.isAfter(_start!)) {
      setState(() => _errorText = '结束时间必须晚于开始时间');
      return;
    }
    if (_therapistId == null) {
      setState(() => _errorText = '请选择康复师');
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
    });

    final fmt = DateFormat('yyyy-MM-dd HH:mm:ss');
    final data = <String, dynamic>{
      'is_guest': _isGuest,
      'therapist_id': _therapistId,
      'start_time': fmt.format(_start!),
      'end_time': fmt.format(_end!),
      'status': _status,
      'remark': _remarkController.text.trim(),
    };
    if (_isGuest) {
      data['guest_name'] = _guestNameController.text.trim();
    } else {
      data['patient_profile_id'] = _selectedPatient!.id;
    }

    try {
      final controller = ref.read(appointmentsControllerProvider.notifier);
      final existing = widget.existing;
      final result = existing == null
          ? await controller.create(data)
          : await controller.update(existing.id, data);
      if (mounted) {
        Navigator.of(context).pop(result);
      }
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
    final employees = ref.watch(
      dictionaryControllerProvider.select((s) => s.bundle.employees),
    );
    final patientState = ref.watch(patientsListControllerProvider);
    final showPatientResults =
        !_isGuest &&
        _patientFocus.hasFocus &&
        _patientQueryController.text.trim().isNotEmpty;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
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
                      Text(
                        widget.existing == null ? '新建预约' : '编辑预约',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('无档案预约'),
                    subtitle: const Text('开启后填写散客姓名，不关联客户档案'),
                    value: _isGuest,
                    onChanged: (value) {
                      setState(() {
                        _isGuest = value;
                        _selectedPatient = null;
                        _errorText = null;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  if (!_isGuest) ...[
                    TextFormField(
                      controller: _patientQueryController,
                      focusNode: _patientFocus,
                      decoration: const InputDecoration(
                        labelText: '预约客户',
                        hintText: '输入姓名 / 电话 / 编号搜索',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: _onPatientQueryChanged,
                      validator: (_) =>
                          _selectedPatient == null ? '请选择预约客户' : null,
                    ),
                    if (_selectedPatient != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: _SelectedPatientChip(
                          patient: _selectedPatient!,
                          onClear: () => setState(() {
                            _selectedPatient = null;
                            _patientQueryController.clear();
                          }),
                        ),
                      ),
                    if (showPatientResults)
                      Container(
                        constraints: const BoxConstraints(maxHeight: 180),
                        margin: const EdgeInsets.only(top: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.outline),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: patientState.isLoading
                            ? const Padding(
                                padding: EdgeInsets.all(14),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            : patientState.list.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(14),
                                child: Text(
                                  '未找到匹配客户',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                itemCount: patientState.list.length,
                                separatorBuilder: (_, __) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final p = patientState.list[index];
                                  return ListTile(
                                    dense: true,
                                    title: Text(p.name),
                                    subtitle: Text(
                                      [
                                        p.patientId,
                                        p.phone ?? '',
                                      ].where((e) => e.isNotEmpty).join(' · '),
                                    ),
                                    onTap: () {
                                      setState(() {
                                        _selectedPatient = p;
                                        _patientQueryController.text = p.name;
                                      });
                                      _patientFocus.unfocus();
                                    },
                                  );
                                },
                              ),
                      ),
                    const SizedBox(height: 16),
                  ] else ...[
                    TextFormField(
                      controller: _guestNameController,
                      decoration: const InputDecoration(
                        labelText: '姓名（散客）',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? '请填写散客姓名'
                          : null,
                    ),
                    const SizedBox(height: 16),
                  ],
                  DropdownButtonFormField<int>(
                    initialValue: _therapistId,
                    decoration: const InputDecoration(
                      labelText: '康复师',
                      prefixIcon: Icon(Icons.medical_services_outlined),
                    ),
                    items: [
                      for (final e in employees)
                        DropdownMenuItem(
                          value: e.id,
                          child: Text(
                            e.position == null || e.position!.isEmpty
                                ? e.name
                                : '${e.name}（${e.position}）',
                          ),
                        ),
                    ],
                    onChanged: (value) => setState(() => _therapistId = value),
                    validator: (_) => _therapistId == null ? '请选择康复师' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _DateTimeField(
                          label: '开始时间',
                          value: _start,
                          onTap: _pickStart,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _DateTimeField(
                          label: '结束时间',
                          value: _end,
                          onTap: _pickEnd,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    initialValue: _status,
                    decoration: const InputDecoration(
                      labelText: '状态',
                      prefixIcon: Icon(Icons.flag_outlined),
                    ),
                    items: const [
                      DropdownMenuItem(value: 1, child: Text('已预约')),
                      DropdownMenuItem(value: 2, child: Text('已履约')),
                      DropdownMenuItem(value: 0, child: Text('已取消')),
                    ],
                    onChanged: (value) =>
                        setState(() => _status = value ?? _status),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _remarkController,
                    maxLines: 3,
                    minLines: 2,
                    decoration: const InputDecoration(
                      labelText: '备注',
                      alignLabelWithHint: true,
                    ),
                  ),
                  if (_errorText != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _errorText!,
                      style: const TextStyle(color: AppColors.danger),
                    ),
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
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.check),
                        label: Text(_submitting ? '保存中…' : '保存预约'),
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

class _SelectedPatientChip extends StatelessWidget {
  const _SelectedPatientChip({required this.patient, required this.onClear});

  final PatientSummary patient;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF3F3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.person, color: AppColors.primary, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${patient.name} · ${patient.patientId}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            tooltip: '清除选择',
            onPressed: onClear,
            icon: const Icon(Icons.close, size: 20),
          ),
        ],
      ),
    );
  }
}

class _DateTimeField extends StatelessWidget {
  const _DateTimeField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.schedule),
          suffixText: value == null ? '' : DateTimeUtils.formatTime(value!),
        ),
        child: Text(
          value == null ? '请选择' : DateTimeUtils.formatDateTime(value!),
          style: TextStyle(
            color: value == null
                ? AppColors.textSecondary
                : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
