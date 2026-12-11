import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../patients/providers/patient_selection_provider.dart';
import '../models/appointment_models.dart';
import '../providers/appointments_controller.dart';
import 'appointment_form_dialog.dart';

Future<void> showAppointmentDetailDialog(
  BuildContext context,
  Appointment appointment,
) {
  return showDialog<void>(
    context: context,
    builder: (_) => AppointmentDetailDialog(appointment: appointment),
  );
}

class AppointmentDetailDialog extends ConsumerWidget {
  const AppointmentDetailDialog({super.key, required this.appointment});

  final Appointment appointment;

  Color get _statusColor {
    return switch (appointment.status) {
      AppointmentStatus.fulfilled => AppColors.success,
      AppointmentStatus.cancelled => AppColors.textSecondary,
      _ => AppColors.primary,
    };
  }

  Future<void> _setStatus(
    BuildContext context,
    WidgetRef ref,
    int status,
  ) async {
    try {
      await ref
          .read(appointmentsControllerProvider.notifier)
          .setStatus(appointment.id, status);
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      // 错误已由全局拦截器提示。
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final start = appointment.startDateTime;
    final end = appointment.endDateTime;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        appointment.displayClientName,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        appointment.statusLabel.isEmpty
                            ? AppointmentStatus.labelOf(appointment.status)
                            : appointment.statusLabel,
                        style: TextStyle(
                          color: _statusColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    if (appointment.isGuest)
                      const Chip(
                        label: Text('散客'),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                _DetailRow(
                  icon: Icons.person_outline,
                  label: '康复师',
                  value: appointment.therapist?.name ?? '未指派',
                ),
                _DetailRow(
                  icon: Icons.schedule,
                  label: '开始时间',
                  value: start == null
                      ? appointment.startTime
                      : DateTimeUtils.formatDateTime(start),
                ),
                _DetailRow(
                  icon: Icons.schedule_outlined,
                  label: '结束时间',
                  value: end == null
                      ? appointment.endTime
                      : DateTimeUtils.formatDateTime(end),
                ),
                if ((appointment.remark ?? '').isNotEmpty)
                  _DetailRow(
                    icon: Icons.notes,
                    label: '备注',
                    value: appointment.remark!,
                  ),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.end,
                  children: [
                    if (appointment.status == AppointmentStatus.booked) ...[
                      FilledButton.icon(
                        onPressed: () => _setStatus(
                          context,
                          ref,
                          AppointmentStatus.fulfilled,
                        ),
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('标记已履约'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('取消预约'),
                              content: const Text('确认取消该预约？取消后状态将变为已取消。'),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(false),
                                  child: const Text('再想想'),
                                ),
                                FilledButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(true),
                                  child: const Text('确认取消'),
                                ),
                              ],
                            ),
                          );
                          if (ok == true && context.mounted) {
                            _setStatus(
                              context,
                              ref,
                              AppointmentStatus.cancelled,
                            );
                          }
                        },
                        icon: const Icon(Icons.cancel_outlined),
                        label: const Text('取消预约'),
                      ),
                    ],
                    OutlinedButton.icon(
                      onPressed: () async {
                        Navigator.of(context).pop();
                        await showAppointmentFormDialog(
                          context,
                          existing: appointment,
                        );
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('编辑'),
                    ),
                    if (!appointment.isGuest &&
                        appointment.patientProfileId != null)
                      TextButton.icon(
                        onPressed: () {
                          ref
                            .read(patientSelectionProvider.notifier)
                            .select(appointment.patientProfileId);
                          Navigator.of(context).pop();
                          context.go('/patients');
                        },
                        icon: const Icon(Icons.folder_shared_outlined),
                        label: const Text('查看客户档案'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          SizedBox(
            width: 80,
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
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
