import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_time_utils.dart';
import '../data/appointments_api.dart';
import '../models/appointment_models.dart';

class AppointmentsState {
  const AppointmentsState({
    this.list = const [],
    this.isLoading = false,
    this.errorMessage,
    this.rangeStart,
    this.rangeEnd,
    this.therapistId,
    this.status,
    this.lastLoadedKey = '',
  });

  final List<Appointment> list;
  final bool isLoading;
  final String? errorMessage;
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final int? therapistId;
  final int? status;
  final String lastLoadedKey;

  AppointmentsState copyWith({
    List<Appointment>? list,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    DateTime? rangeStart,
    DateTime? rangeEnd,
    int? therapistId,
    bool clearTherapist = false,
    int? status,
    bool clearStatus = false,
    String? lastLoadedKey,
  }) {
    return AppointmentsState(
      list: list ?? this.list,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      rangeStart: rangeStart ?? this.rangeStart,
      rangeEnd: rangeEnd ?? this.rangeEnd,
      therapistId: clearTherapist ? null : therapistId ?? this.therapistId,
      status: clearStatus ? null : status ?? this.status,
      lastLoadedKey: lastLoadedKey ?? this.lastLoadedKey,
    );
  }
}

final appointmentsControllerProvider =
    NotifierProvider<AppointmentsController, AppointmentsState>(
      AppointmentsController.new,
    );

class AppointmentsController extends Notifier<AppointmentsState> {
  @override
  AppointmentsState build() => const AppointmentsState();

  Future<void> load({
    required DateTime start,
    required DateTime end,
    int? therapistId,
    int? status,
    bool clearTherapist = false,
    bool clearStatus = false,
  }) async {
    final startDate = DateTimeUtils.formatDate(start);
    final endDate = DateTimeUtils.formatDate(end);
    final key =
        '$startDate|$endDate|${therapistId ?? 'all'}|${status ?? 'all'}';

    state = state.copyWith(
      isLoading: true,
      clearError: true,
      rangeStart: start,
      rangeEnd: end,
      therapistId: therapistId,
      clearTherapist: clearTherapist,
      status: status,
      clearStatus: clearStatus,
    );
    try {
      final list = await ref
          .read(appointmentsApiProvider)
          .list(
            startDate: startDate,
            endDate: endDate,
            therapistId: therapistId,
            status: status,
          );
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(list: list, isLoading: false, lastLoadedKey: key);
    } catch (error) {
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  Future<void> reload() async {
    final s = state;
    if (s.rangeStart == null || s.rangeEnd == null) {
      return;
    }
    await load(
      start: s.rangeStart!,
      end: s.rangeEnd!,
      therapistId: s.therapistId,
      status: s.status,
    );
  }

  Future<Appointment> create(Map<String, dynamic> data) async {
    final created = await ref.read(appointmentsApiProvider).create(data);
    await reload();
    return created;
  }

  Future<Appointment> update(int id, Map<String, dynamic> data) async {
    final updated = await ref.read(appointmentsApiProvider).update(id, data);
    await reload();
    return updated;
  }

  Future<Appointment> setStatus(int id, int status) async {
    final updated = await ref
        .read(appointmentsApiProvider)
        .updateStatus(id, status);
    if (ref.mounted) {
      state = state.copyWith(
        list: [for (final item in state.list) item.id == id ? updated : item],
      );
    }
    return updated;
  }
}
