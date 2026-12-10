import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_preferences.dart';
import '../data/dictionary_api.dart';
import '../models/dictionary_models.dart';

class DictionaryState {
  const DictionaryState({
    required this.bundle,
    this.fetchedAt,
    this.isLoading = false,
    this.errorMessage,
    this.hasCache = false,
  });

  final DictionaryBundle bundle;
  final DateTime? fetchedAt;
  final bool isLoading;
  final String? errorMessage;
  final bool hasCache;

  DictionaryState copyWith({
    DictionaryBundle? bundle,
    DateTime? fetchedAt,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool? hasCache,
  }) {
    return DictionaryState(
      bundle: bundle ?? this.bundle,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      hasCache: hasCache ?? this.hasCache,
    );
  }
}

final dictionaryControllerProvider =
    NotifierProvider<DictionaryController, DictionaryState>(
      DictionaryController.new,
    );

class DictionaryController extends Notifier<DictionaryState> {
  @override
  DictionaryState build() {
    final preferences = ref.read(sharedPreferencesProvider);
    final raw = preferences.getString(PreferenceKeys.dictionaryCache);
    final fetchedAtRaw = preferences.getString(
      PreferenceKeys.dictionaryFetchedAt,
    );
    final fetchedAt = fetchedAtRaw == null
        ? null
        : DateTime.tryParse(fetchedAtRaw);

    if (raw == null || raw.isEmpty) {
      return DictionaryState(bundle: DictionaryBundle.empty());
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        final json = Map<String, dynamic>.from(decoded);
        return DictionaryState(
          bundle: DictionaryBundle.fromJson(json),
          fetchedAt: fetchedAt,
          hasCache: true,
        );
      }
    } on FormatException {
      // 损坏的缓存不阻塞登录，下一次成功拉取会覆盖。
    }
    return DictionaryState(bundle: DictionaryBundle.empty());
  }

  Future<bool> refresh() async {
    if (state.isLoading) {
      return false;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final data = await ref.read(dictionaryApiProvider).init();
      final bundle = DictionaryBundle.fromJson(data);
      final now = DateTime.now();
      final preferences = ref.read(sharedPreferencesProvider);
      await preferences.setString(
        PreferenceKeys.dictionaryCache,
        jsonEncode(bundle.toJson()),
      );
      await preferences.setString(
        PreferenceKeys.dictionaryFetchedAt,
        now.toIso8601String(),
      );
      if (!ref.mounted) {
        return true;
      }
      state = DictionaryState(bundle: bundle, fetchedAt: now, hasCache: true);
      return true;
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: error.toString(),
        );
      }
      return false;
    }
  }

  Future<void> clear() async {
    final preferences = ref.read(sharedPreferencesProvider);
    await preferences.remove(PreferenceKeys.dictionaryCache);
    await preferences.remove(PreferenceKeys.dictionaryFetchedAt);
    state = DictionaryState(bundle: DictionaryBundle.empty());
  }
}
