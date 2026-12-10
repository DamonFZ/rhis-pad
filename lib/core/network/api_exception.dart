import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.code,
    this.statusCode,
    this.errors = const {},
    this.retryAfterSeconds,
  });

  final String message;
  final int? code;
  final int? statusCode;
  final Map<String, List<String>> errors;
  final int? retryAfterSeconds;

  factory ApiException.fromDioException(DioException error) {
    final existing = error.error;
    if (existing is ApiException) {
      return existing;
    }

    final response = error.response;
    final statusCode = response?.statusCode;
    final body = response?.data;

    if (body is Map) {
      final rawErrors = body['data'] is Map
          ? (body['data'] as Map)['errors']
          : null;
      final errors = parseErrors(rawErrors);
      final backendMessage = body['message']?.toString().trim();
      final details = errors.values
          .expand((messages) => messages)
          .where((message) => message.isNotEmpty)
          .toSet()
          .join('；');

      if (backendMessage != null && backendMessage.isNotEmpty) {
        return ApiException(
          message: details.isEmpty || details == backendMessage
              ? backendMessage
              : '$backendMessage：$details',
          code: _asInt(body['code']),
          statusCode: statusCode,
          errors: errors,
          retryAfterSeconds: _retryAfter(response),
        );
      }
    }

    return ApiException(
      message: _networkMessage(error, statusCode),
      code: body is Map ? _asInt(body['code']) : null,
      statusCode: statusCode,
      retryAfterSeconds: _retryAfter(response),
    );
  }

  static Map<String, List<String>> parseErrors(Object? rawErrors) {
    if (rawErrors is! Map) {
      return const {};
    }

    return rawErrors.map((key, value) {
      final messages = value is List
          ? value.map((item) => item.toString()).toList()
          : value == null
          ? <String>[]
          : <String>[value.toString()];
      return MapEntry(key.toString(), messages);
    });
  }

  static int? _retryAfter(Response<dynamic>? response) {
    if (response?.statusCode != 429) {
      return null;
    }
    final raw = response?.headers.value('retry-after');
    return int.tryParse(raw ?? '');
  }

  static int? _asInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '');
  }

  static String _networkMessage(DioException error, int? statusCode) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return '连接服务器超时，请检查网络或服务器地址';
      case DioExceptionType.connectionError:
        return '无法连接服务器，请检查网络与服务器地址';
      case DioExceptionType.badCertificate:
        return '服务器证书校验失败，请使用有效的 HTTPS 证书';
      case DioExceptionType.cancel:
        return '请求已取消';
      case DioExceptionType.badResponse:
        if (statusCode == 401) {
          return '登录状态已失效，请重新登录';
        }
        if (statusCode == 403) {
          return '当前账号无权限执行此操作';
        }
        if (statusCode == 404) {
          return '请求的接口或数据不存在';
        }
        if (statusCode == 405) {
          return '服务器不支持当前请求方式';
        }
        if (statusCode == 422) {
          return '提交的数据校验失败，请检查后重试';
        }
        if (statusCode == 429) {
          return '请求过于频繁，请稍后再试';
        }
        if (statusCode != null && statusCode >= 500) {
          return '服务器暂时无法处理请求，请稍后重试';
        }
        return '请求失败${statusCode == null ? '' : '（$statusCode）'}';
      case DioExceptionType.unknown:
        return error.message?.isNotEmpty == true
            ? error.message!
            : '网络异常，请稍后重试';
    }
  }

  @override
  String toString() => message;
}
