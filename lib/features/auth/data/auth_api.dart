import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../models/auth_models.dart';

final authApiProvider = Provider<AuthApi>((ref) {
  return AuthApi(ref.watch(dioClientProvider));
});

class AuthApi {
  AuthApi(this._client);

  final DioClient _client;

  Future<LoginResult> login({
    required String account,
    required String password,
    required String deviceName,
  }) async {
    final data = await _client.postJson(
      '/auth/login',
      skipAuth: true,
      data: {
        'account': account,
        'password': password,
        'device_name': deviceName,
      },
    );
    return LoginResult.fromJson(data);
  }

  Future<AuthSession> me() async {
    final data = await _client.getJson('/auth/me');
    return AuthSession.fromJson(data);
  }

  Future<void> logout() {
    return _client.postEmpty('/auth/logout');
  }
}
