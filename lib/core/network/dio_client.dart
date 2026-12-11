import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/app_preferences.dart';
import 'api_exception.dart';
import 'app_messenger.dart';
import 'server_config.dart';
import '../providers/connection_status_provider.dart';
import 'session_events.dart';

final apiBaseUrlProvider = NotifierProvider<ApiBaseUrlController, String>(
  ApiBaseUrlController.new,
);

class ApiBaseUrlController extends Notifier<String> {
  @override
  String build() {
    final saved = ref
        .read(sharedPreferencesProvider)
        .getString(PreferenceKeys.apiBaseUrl);
    if (saved == null || saved.isEmpty) {
      return ServerConfig.defaultBaseUrl;
    }
    return ServerConfig.normalizeBaseUrl(saved);
  }

  Future<void> save(String rawValue) async {
    final normalized = ServerConfig.normalizeBaseUrl(rawValue);
    await ref
        .read(sharedPreferencesProvider)
        .setString(PreferenceKeys.apiBaseUrl, normalized);
    state = normalized;
  }
}

final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient(ref, ref.watch(apiBaseUrlProvider));
});

class DioClient {
  DioClient(this._ref, String baseUrl)
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 12),
          receiveTimeout: const Duration(seconds: 20),
          sendTimeout: const Duration(seconds: 20),
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      ) {
    _dio.interceptors.add(
      InterceptorsWrapper(onRequest: _onRequest, onError: _onError),
    );
  }

  final Ref _ref;
  final Dio _dio;

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool skipAuth = false,
  }) async {
    final response = await _dio.get<dynamic>(
      path,
      queryParameters: queryParameters,
      options: Options(extra: {'skip_auth': skipAuth}),
    );
    return _unwrapObject(response);
  }

  /// 返回解包后的原始 data，用于 data 为数组或 null 的接口。
  Future<Object?> getRaw(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool skipAuth = false,
  }) async {
    final response = await _dio.get<dynamic>(
      path,
      queryParameters: queryParameters,
      options: Options(extra: {'skip_auth': skipAuth}),
    );
    return _unwrap(response);
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? data,
    bool skipAuth = false,
  }) async {
    final response = await _dio.post<dynamic>(
      path,
      data: data,
      options: Options(extra: {'skip_auth': skipAuth}),
    );
    return _unwrapObject(response);
  }

  Future<Map<String, dynamic>> putJson(String path, {Object? data}) async {
    final response = await _dio.put<dynamic>(path, data: data);
    return _unwrapObject(response);
  }

  Future<Map<String, dynamic>> patchJson(String path, {Object? data}) async {
    final response = await _dio.patch<dynamic>(path, data: data);
    return _unwrapObject(response);
  }

  Future<void> postEmpty(String path) async {
    final response = await _dio.post<dynamic>(path);
    _unwrap(response);
  }

  void _onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept'] = 'application/json';
    final skipAuth = options.extra['skip_auth'] == true;
    if (!skipAuth) {
      final token = _ref
          .read(sharedPreferencesProvider)
          .getString(PreferenceKeys.authToken);
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  void _onError(DioException error, ErrorInterceptorHandler handler) {
    final apiException = ApiException.fromDioException(error);
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      _ref.read(connectionStatusProvider.notifier).markOffline();
    } else if (error.response != null) {
      _ref.read(connectionStatusProvider.notifier).markOnline();
    }

    final isLoginRequest = error.requestOptions.path == '/auth/login';
    if (error.response?.statusCode == 401 && !isLoginRequest) {
      _ref.read(unauthorizedEventProvider).add(null);
    }

    final silent = error.requestOptions.extra['silent_error_toast'] == true;
    if (!silent && error.type != DioExceptionType.cancel) {
      showAppToast(apiException.message);
    }

    handler.next(error.copyWith(error: apiException));
  }

  Map<String, dynamic> _unwrapObject(Response<dynamic> response) {
    final data = _unwrap(response);
    if (data is! Map) {
      throw const ApiException(message: '服务器返回的数据格式不正确');
    }
    return Map<String, dynamic>.from(data);
  }

  Object? _unwrap(Response<dynamic> response) {
    _ref.read(connectionStatusProvider.notifier).markOnline();
    final body = response.data;
    if (body is! Map) {
      throw const ApiException(message: '服务器响应格式不正确');
    }

    final code = body['code'];
    if (code != 0) {
      final rawErrors = body['data'] is Map
          ? (body['data'] as Map)['errors']
          : null;
      final errors = ApiException.parseErrors(rawErrors);
      final details = errors.values
          .expand((messages) => messages)
          .toSet()
          .join('；');
      final message = body['message']?.toString().trim().isNotEmpty == true
          ? body['message'].toString()
          : '业务请求失败';
      throw ApiException(
        message: details.isEmpty || details == message
            ? message
            : '$message：$details',
        code: code is int ? code : int.tryParse(code?.toString() ?? ''),
        statusCode: response.statusCode,
        errors: errors,
      );
    }
    return body['data'];
  }
}
