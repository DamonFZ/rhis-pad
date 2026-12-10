import '../../../core/network/json_value.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    this.username,
    this.email,
    this.position,
    this.resignedAt,
  });

  final int id;
  final String name;
  final String? username;
  final String? email;
  final String? position;
  final String? resignedAt;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: readInt(json['id']),
      name: readString(json['name']),
      username: readNullableString(json['username']),
      email: readNullableString(json['email']),
      position: readNullableString(json['position']),
      resignedAt: readNullableString(json['resigned_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'username': username,
    'email': email,
    'position': position,
    'resigned_at': resignedAt,
  };
}

class AuthSession {
  const AuthSession({
    required this.user,
    required this.deviceName,
    required this.abilities,
    this.expiresAt,
    this.lastUsedAt,
    this.tokenType,
  });

  final AuthUser user;
  final String deviceName;
  final List<String> abilities;
  final String? expiresAt;
  final String? lastUsedAt;
  final String? tokenType;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final rawUser = asJsonMap(json['user']);
    if (rawUser == null) {
      throw const FormatException('登录信息缺少 user');
    }
    return AuthSession(
      user: AuthUser.fromJson(rawUser),
      deviceName: readString(json['device_name']),
      abilities: readStringList(json['abilities']),
      expiresAt: readNullableString(json['expires_at']),
      lastUsedAt: readNullableString(json['last_used_at']),
      tokenType: readNullableString(json['token_type']),
    );
  }

  Map<String, dynamic> toJson() => {
    'user': user.toJson(),
    'device_name': deviceName,
    'abilities': abilities,
    'expires_at': expiresAt,
    'last_used_at': lastUsedAt,
    'token_type': tokenType,
  };
}

class LoginResult {
  const LoginResult({required this.accessToken, required this.session});

  final String accessToken;
  final AuthSession session;

  factory LoginResult.fromJson(Map<String, dynamic> json) {
    final accessToken = readNullableString(json['access_token']);
    if (accessToken == null || accessToken.isEmpty) {
      throw const FormatException('登录响应缺少 access_token');
    }
    return LoginResult(
      accessToken: accessToken,
      session: AuthSession.fromJson(json),
    );
  }
}
