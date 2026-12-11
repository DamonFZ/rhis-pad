import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/patients_api.dart';
import '../models/patient_models.dart';

class PatientDetailState {
  const PatientDetailState({
    this.patientId,
    this.detail,
    this.isLoading = false,
    this.errorMessage,
  });

  final int? patientId;
  final PatientDetailResponse? detail;
  final bool isLoading;
  final String? errorMessage;

  PatientDetailState copyWith({
    int? patientId,
    PatientDetailResponse? detail,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PatientDetailState(
      patientId: patientId ?? this.patientId,
      detail: detail ?? this.detail,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

final patientDetailControllerProvider =
    NotifierProvider<PatientDetailController, PatientDetailState>(
      PatientDetailController.new,
    );

class PatientDetailController extends Notifier<PatientDetailState> {
  @override
  PatientDetailState build() => const PatientDetailState();

  Future<void> load(int id) async {
    if (state.isLoading) return;
    state = PatientDetailState(
      patientId: id,
      isLoading: true,
    );
    try {
      final detail = await ref.read(patientsApiProvider).detail(id);
      if (!ref.mounted) return;
      state = PatientDetailState(patientId: id, detail: detail);
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  Future<void> refresh() async {
    final id = state.patientId;
    if (id == null) return;
    await load(id);
  }

  /// 购卡成功后调用，刷新客户套餐与总次数。
  Future<void> afterPurchase() => refresh();

  Future<void> afterUpgrade() => refresh();
}
