import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/session_events.dart';
import '../../../core/storage/app_preferences.dart';
import '../../dictionaries/providers/dictionary_controller.dart';
import '../data/auth_api.dart';
import '../models/auth_models.dart';

enum AuthStatus { unauthenticated, authenticated }

class AuthState {
  const AuthState({
    required this.status,
    required this.deviceName,
    this.session,
    this.isSubmitting = false,
    this.isRefreshing = false,
    this.errorMessage,
  });

  final AuthStatus status;
  final AuthSession? session;
  final String deviceName;
  final bool isSubmitting;
  final bool isRefreshing;
  final String? errorMessage;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({
    AuthStatus? status,
    AuthSession? session,
    String? deviceName,
    bool? isSubmitting,
    bool? isRefreshing,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: session ?? this.session,
      deviceName: deviceName ?? this.deviceName,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

class AuthController extends Notifier<AuthState> {
  bool _isBootstrapping = false;

  @override
  AuthState build() {
    final preferences = ref.read(sharedPreferencesProvider);
    final savedDeviceName =
        preferences.getString(PreferenceKeys.deviceName) ?? '门店1号Pad';
    final token = preferences.getString(PreferenceKeys.authToken);
    final cachedSession = preferences.getString(
      PreferenceKeys.cachedAuthSession,
    );

    AuthSession? session;
    if (cachedSession != null && cachedSession.isNotEmpty) {
      try {
        final decoded = jsonDecode(cachedSession);
        if (decoded is Map) {
          session = AuthSession.fromJson(Map<String, dynamic>.from(decoded));
        }
      } on Object {
        // 会话缓存损坏时仍保留 Token，由 /auth/me 重新恢复。
      }
    }

    if (token == null || token.isEmpty) {
      return AuthState(
        status: AuthStatus.unauthenticated,
        deviceName: savedDeviceName,
      );
    }

    final restoredDeviceName = session?.deviceName.isNotEmpty == true
        ? session!.deviceName
        : savedDeviceName;
    Future.microtask(() {
      if (ref.mounted) {
        bootstrap();
      }
    });

    return AuthState(
      status: AuthStatus.authenticated,
      session: session,
      deviceName: restoredDeviceName,
    );
  }

  Future<void> login({
    required String account,
    required String password,
    required String deviceName,
  }) async {
    if (state.isSubmitting) {
      return;
    }

    state = state.copyWith(isSubmitting: true, clearError: true);
    final preferences = ref.read(sharedPreferencesProvider);
    await preferences.setString(PreferenceKeys.deviceName, deviceName);

    try {
      final result = await ref
          .read(authApiProvider)
          .login(
            account: account.trim(),
            password: password,
            deviceName: deviceName.trim(),
          );
      await preferences.setString(PreferenceKeys.authToken, result.accessToken);
      await _persistSession(result.session);
      if (!ref.mounted) {
        return;
      }

      state = AuthState(
        status: AuthStatus.authenticated,
        session: result.session,
        deviceName: result.session.deviceName,
      );
      unawaited(bootstrap());
    } catch (error) {
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: _readableError(error),
      );
    }
  }

  Future<void> bootstrap() async {
    if (_isBootstrapping || !state.isAuthenticated) {
      return;
    }
    _isBootstrapping = true;
    state = state.copyWith(isRefreshing: true, clearError: true);

    await Future.wait([_refreshMe(), _refreshDictionaries()]);

    _isBootstrapping = false;
    if (ref.mounted && state.isAuthenticated) {
      state = state.copyWith(isRefreshing: false);
    }
  }

  Future<bool> refreshDictionaries() {
    return ref.read(dictionaryControllerProvider.notifier).refresh();
  }

  Future<void> _refreshMe() async {
    try {
      final session = await ref.read(authApiProvider).me();
      await _persistSession(session);
      if (!ref.mounted || !state.isAuthenticated) {
        return;
      }
      state = state.copyWith(
        session: session,
        deviceName: session.deviceName,
        clearError: true,
      );
    } catch (error) {
      if (!ref.mounted || !state.isAuthenticated) {
        return;
      }
      if (error is ApiException && error.statusCode == 401) {
        return;
      }
      state = state.copyWith(errorMessage: _readableError(error));
    }
  }

  Future<void> _refreshDictionaries() async {
    await ref.read(dictionaryControllerProvider.notifier).refresh();
  }

  Future<void> _persistSession(AuthSession session) async {
    final preferences = ref.read(sharedPreferencesProvider);
    await preferences.setString(
      PreferenceKeys.cachedAuthSession,
      jsonEncode(session.toJson()),
    );
    await preferences.setString(PreferenceKeys.deviceName, session.deviceName);
  }

  void handleUnauthorized() {
    if (!state.isAuthenticated) {
      return;
    }
    unawaited(_clearLocalSession());
  }

  Future<void> logout() async {
    try {
      await ref.read(authApiProvider).logout();
    } catch (_) {
      // 即使服务端注销失败，也必须清除当前 Pad 的本地登录态。
    } finally {
      await _clearLocalSession();
    }
  }

  Future<void> _clearLocalSession() async {
    final preferences = ref.read(sharedPreferencesProvider);
    await preferences.remove(PreferenceKeys.authToken);
    await preferences.remove(PreferenceKeys.cachedAuthSession);
    await ref.read(dictionaryControllerProvider.notifier).clear();
    if (!ref.mounted) {
      return;
    }
    state = AuthState(
      status: AuthStatus.unauthenticated,
      deviceName: state.deviceName,
    );
  }

  static String _readableError(Object error) {
    if (error is ApiException) {
      return error.message;
    }
    if (error is FormatException) {
      return error.message;
    }
    return error.toString();
  }
}

/// 监听 Dio 的统一 401 事件。需在应用根节点订阅。
final authUnauthorizedListenerProvider = Provider<void>((ref) {
  final subscription = ref
      .read(unauthorizedEventProvider)
      .stream
      .listen(
        (_) => ref.read(authControllerProvider.notifier).handleUnauthorized(),
      );
  ref.onDispose(subscription.cancel);
});
