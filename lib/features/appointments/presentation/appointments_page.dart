import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/breakpoints.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../consumptions/providers/consumption_entries.dart';
import '../../dictionaries/providers/dictionary_controller.dart';
import '../models/appointment_models.dart';
import '../providers/appointments_controller.dart';
import 'appointment_detail_dialog.dart';
import 'appointment_form_dialog.dart';

enum _ViewMode { day, week }

class AppointmentsPage extends ConsumerStatefulWidget {
  const AppointmentsPage({super.key});

  @override
  ConsumerState<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends ConsumerState<AppointmentsPage> {
  late DateTime _weekStart;
  late DateTime _selectedDay;
  _ViewMode _view = _ViewMode.day;
  int? _filterTherapist;
  int? _filterStatus;
  bool _didInit = false;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _weekStart = DateTimeUtils.startOfWeek(today);
    _selectedDay = DateTimeUtils.startOfDay(today);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInit) {
      _didInit = true;
      Future(() => _reload());
    }
  }

  void _reload() {
    if (!mounted) return;
    final end = _weekStart.add(const Duration(days: 6));
    ref
        .read(appointmentsControllerProvider.notifier)
        .load(
          start: _weekStart,
          end: end,
          therapistId: _filterTherapist,
          status: _filterStatus,
        );
  }

  void _shiftWeek(int delta) {
    setState(() {
      _weekStart = _weekStart.add(Duration(days: 7 * delta));
      if (_view == _ViewMode.week) {
        _selectedDay = _weekStart;
      }
    });
    _reload();
  }

  void _goToday() {
    final today = DateTime.now();
    setState(() {
      _weekStart = DateTimeUtils.startOfWeek(today);
      _selectedDay = DateTimeUtils.startOfDay(today);
    });
    _reload();
  }

  List<Appointment> _onDay(DateTime day) {
    final state = ref.read(appointmentsControllerProvider);
    final list = state.list.where((a) {
      final t = a.startDateTime;
      return t != null && DateTimeUtils.isSameDay(t, day);
    }).toList();
    list.sort((a, b) {
      final ta = a.startDateTime;
      final tb = b.startDateTime;
      if (ta == null || tb == null) return 0;
      return ta.compareTo(tb);
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Breakpoints.isTablet(context);
    final state = ref.watch(appointmentsControllerProvider);
    final employees = ref.watch(
      dictionaryControllerProvider.select((s) => s.bundle.employees),
    );
    final weekDays = DateTimeUtils.weekDates(_weekStart);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            showAppointmentFormDialog(context, initialStart: _selectedDay),
        icon: const Icon(Icons.add),
        label: const Text('新建预约'),
      ),
      body: Column(
        children: [
          _buildToolbar(isTablet, employees, weekDays),
          const Divider(height: 1),
          Expanded(
            child: state.isLoading && state.list.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : _view == _ViewMode.week
                ? _buildWeekView(weekDays, isTablet)
                : _buildDayView(),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar(
    bool isTablet,
    List<dynamic> employees,
    List<DateTime> weekDays,
  ) {
    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.fromLTRB(
        isTablet ? 20 : 12,
        12,
        isTablet ? 20 : 12,
        12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Builder(
            builder: (context) {
              final topRow = Row(
                children: [
                  Text('预约看板',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(width: 12),
                  SegmentedButton<_ViewMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: _ViewMode.day,
                        label: Text('日'),
                        icon: Icon(Icons.view_day_outlined),
                      ),
                      ButtonSegment(
                        value: _ViewMode.week,
                        label: Text('周'),
                        icon: Icon(Icons.view_week_outlined),
                      ),
                    ],
                    selected: {_view},
                    onSelectionChanged: (set) =>
                        setState(() => _view = set.first),
                  ),
                  if (isTablet)
                    const Spacer()
                  else
                    const SizedBox(width: 16),
                  IconButton(
                    tooltip: '上一周',
                    onPressed: () => _shiftWeek(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  TextButton(onPressed: _goToday, child: const Text('今天')),
                  IconButton(
                    tooltip: '下一周',
                    onPressed: () => _shiftWeek(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                  SizedBox(width: isTablet ? 12 : 8),
                  SizedBox(
                    width: isTablet ? 170 : 140,
                    child: DropdownButtonFormField<int>(
                      isDense: true,
                      initialValue: _filterTherapist,
                      decoration: const InputDecoration(
                        isCollapsed: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        hintText: '全部康复师',
                      ),
                      items: [
                        const DropdownMenuItem<int>(
                          value: null,
                          child: Text('全部康复师'),
                        ),
                        for (final e in employees)
                          DropdownMenuItem<int>(value: e.id, child: Text(e.name)),
                      ],
                      onChanged: (value) {
                        setState(() => _filterTherapist = value);
                        _reload();
                      },
                    ),
                  ),
                ],
              );
              if (isTablet) return topRow;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: topRow,
              );
            },
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _statusChip(null, '全部'),
                _statusChip(1, '已预约'),
                _statusChip(2, '已履约'),
                _statusChip(0, '已取消'),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: '无档案体验开单',
                  onPressed: ref.watch(anonymousOrderEntryProvider) == null
                      ? null
                      : () => ref
                          .read(anonymousOrderEntryProvider)!(context),
                  icon: const Icon(Icons.add_task_outlined),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                  ),
                ),
                IconButton(
                  tooltip: '划扣记录',
                  onPressed: ref.watch(consumptionRecordsEntryProvider) == null
                      ? null
                      : () => ref
                          .read(consumptionRecordsEntryProvider)!(context),
                  icon: const Icon(Icons.receipt_long_outlined),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                  ),
                ),
              ],
            ),
          ),
          if (!isTablet) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 58,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: weekDays.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final day = weekDays[index];
                  final selected = DateTimeUtils.isSameDay(day, _selectedDay);
                  final isToday = DateTimeUtils.isSameDay(day, DateTime.now());
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedDay = day);
                      if (_view != _ViewMode.day) {
                        setState(() => _view = _ViewMode.day);
                      }
                    },
                    child: Container(
                      width: 58,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: isToday && !selected
                            ? Border.all(color: AppColors.primary)
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            DateTimeUtils.formatWeekday(
                              day,
                            ).replaceAll('星期', '周'),
                            style: TextStyle(
                              fontSize: 12,
                              color: selected
                                  ? Colors.white70
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statusChip(int? status, String label) {
    final selected = _filterStatus == status;
    final color = switch (status) {
      1 => AppColors.primary,
      2 => AppColors.success,
      0 => AppColors.textSecondary,
      _ => AppColors.textSecondary,
    };
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: color.withValues(alpha: 0.15),
        labelStyle: TextStyle(
          color: selected ? color : AppColors.textSecondary,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
        onSelected: (_) {
          setState(() => _filterStatus = status);
          _reload();
        },
      ),
    );
  }

  Widget _buildDayView() {
    final items = _onDay(_selectedDay);
    if (items.isEmpty) {
      return _EmptyDay(day: _selectedDay);
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) =>
          _AppointmentCard(appointment: items[index]),
    );
  }

  Widget _buildWeekView(List<DateTime> weekDays, bool isTablet) {
    final child = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final day in weekDays)
          Expanded(
            child: _DayColumn(day: day, items: _onDay(day)),
          ),
      ],
    );
    if (isTablet) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
        child: child,
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      child: SizedBox(width: weekDays.length * 150.0, child: child),
    );
  }
}

class _DayColumn extends StatelessWidget {
  const _DayColumn({required this.day, required this.items});

  final DateTime day;
  final List<Appointment> items;

  @override
  Widget build(BuildContext context) {
    final isToday = DateTimeUtils.isSameDay(day, DateTime.now());
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isToday ? AppColors.primary : AppColors.outline,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isToday ? AppColors.primary : AppColors.background,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(11),
              ),
            ),
            child: Column(
              children: [
                Text(
                  DateTimeUtils.formatWeekday(day).replaceAll('星期', '周'),
                  style: TextStyle(
                    fontSize: 12,
                    color: isToday ? Colors.white70 : AppColors.textSecondary,
                  ),
                ),
                Text(
                  '${day.month}/${day.day}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isToday ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: items.isEmpty
                ? const Center(
                    child: Text(
                      '无预约',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(6),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (context, index) => _AppointmentCard(
                      appointment: items[index],
                      compact: true,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({required this.appointment, this.compact = false});

  final Appointment appointment;
  final bool compact;

  Color get _statusColor {
    return switch (appointment.status) {
      AppointmentStatus.fulfilled => AppColors.success,
      AppointmentStatus.cancelled => AppColors.textSecondary,
      _ => AppColors.primary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final start = appointment.startDateTime;
    final end = appointment.endDateTime;
    final cancelled = appointment.status == AppointmentStatus.cancelled;

    return InkWell(
      onTap: () => showAppointmentDetailDialog(context, appointment),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.outline),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: compact ? 56 : 68,
              decoration: BoxDecoration(
                color: _statusColor,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(12),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 15,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          start == null
                              ? appointment.startTime
                              : '${DateTimeUtils.formatTime(start)}'
                                    '${end == null ? '' : ' - ${DateTimeUtils.formatTime(end)}'}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            appointment.statusLabel.isEmpty
                                ? AppointmentStatus.labelOf(appointment.status)
                                : appointment.statusLabel,
                            style: TextStyle(
                              fontSize: 11,
                              color: _statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      appointment.displayClientName,
                      style: TextStyle(
                        fontSize: compact ? 14 : 16,
                        fontWeight: FontWeight.w600,
                        decoration: cancelled
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: cancelled
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                      ),
                    ),
                    if (!compact) ...[
                      const SizedBox(height: 2),
                      Text(
                        '康复师：${appointment.therapist?.name ?? '未指派'}'
                        '${appointment.isGuest ? ' · 散客' : ''}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyDay extends StatelessWidget {
  const _EmptyDay({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.event_available_outlined,
            size: 56,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 12),
          Text(
            '${DateTimeUtils.formatMd(day)} 暂无预约',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
