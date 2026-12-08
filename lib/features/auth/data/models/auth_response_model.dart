import 'user_model.dart';

/// Response of `POST /auth/login`.
class AuthResponseModel {
  final UserModel user;
  final String accessToken;
  final String? refreshToken;

  const AuthResponseModel({
    required this.user,
    required this.accessToken,
    this.refreshToken,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final token = (json['accessToken'] ?? json['token']) as String?;
    if (token == null || token.isEmpty) {
      throw const FormatException('Login response has no access token');
    }
    return AuthResponseModel(
      user: UserModel.fromJson(json),
      accessToken: token,
      refreshToken: json['refreshToken'] as String?,
    );
  }
}

/// Response of `POST /auth/refresh`.
class TokenPairModel {
  final String accessToken;
  final String? refreshToken;

  const TokenPairModel({required this.accessToken, this.refreshToken});

  factory TokenPairModel.fromJson(Map<String, dynamic> json) {
    final token = (json['accessToken'] ?? json['token']) as String?;
    if (token == null || token.isEmpty) {
      throw const FormatException('Refresh response has no access token');
    }
    return TokenPairModel(
      accessToken: token,
      refreshToken: json['refreshToken'] as String?,
    );
  }
}
