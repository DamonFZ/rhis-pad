import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/patients_api.dart';
import '../models/patient_models.dart';

class PatientsListState {
  const PatientsListState({
    this.list = const [],
    this.pagination,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.keyword = '',
  });

  final List<PatientSummary> list;
  final Pagination? pagination;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;
  final String keyword;

  PatientsListState copyWith({
    List<PatientSummary>? list,
    Pagination? pagination,
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearError = false,
    String? keyword,
  }) {
    return PatientsListState(
      list: list ?? this.list,
      pagination: pagination ?? this.pagination,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      keyword: keyword ?? this.keyword,
    );
  }
}

final patientsListControllerProvider =
    NotifierProvider<PatientsListController, PatientsListState>(
      PatientsListController.new,
    );

class PatientsListController extends Notifier<PatientsListState> {
  @override
  PatientsListState build() => const PatientsListState();

  Future<void> search(String keyword, {int perPage = 20}) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      keyword: keyword,
      list: const [],
      pagination: null,
    );
    try {
      final result = await ref
          .read(patientsApiProvider)
          .list(keyword: keyword, page: 1, perPage: perPage);
      if (!ref.mounted) {
        return;
      }
      state = PatientsListState(
        list: result.list,
        pagination: result.pagination,
        keyword: keyword,
      );
    } catch (error) {
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  Future<void> loadMore({int perPage = 20}) async {
    final pagination = state.pagination;
    if (state.isLoadingMore ||
        pagination == null ||
        pagination.currentPage >= pagination.totalPages) {
      return;
    }
    state = state.copyWith(isLoadingMore: true, clearError: true);
    try {
      final result = await ref
          .read(patientsApiProvider)
          .list(
            keyword: state.keyword,
            page: pagination.currentPage + 1,
            perPage: perPage,
          );
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(
        list: [...state.list, ...result.list],
        pagination: result.pagination,
        isLoadingMore: false,
      );
    } catch (error) {
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(
        isLoadingMore: false,
        errorMessage: error.toString(),
      );
    }
  }
}
