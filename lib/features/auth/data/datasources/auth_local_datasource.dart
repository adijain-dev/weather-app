import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> saveSession({
    required String accessToken,
    String? refreshToken,
    required UserModel user,
  });

  Future<void> saveTokens({required String accessToken, String? refreshToken});

  Future<void> saveUser(UserModel user);

  Future<String?> getAccessToken();

  Future<String?> getRefreshToken();

  Future<UserModel?> getCachedUser();

  Future<void> clearSession();
}

/// Stores tokens and the cached profile in the platform keystore
/// (Android Keystore / iOS Keychain) via flutter_secure_storage.
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  static const _accessTokenKey = 'auth_access_token';
  static const _refreshTokenKey = 'auth_refresh_token';
  static const _userKey = 'auth_cached_user';

  final FlutterSecureStorage _storage;

  AuthLocalDataSourceImpl(this._storage);

  Future<T> _guard<T>(String what, Future<T> Function() action) async {
    try {
      return await action();
    } catch (e) {
      throw CacheException('Failed to $what: $e');
    }
  }

  @override
  Future<void> saveSession({
    required String accessToken,
    String? refreshToken,
    required UserModel user,
  }) {
    return _guard('save session', () async {
      await _storage.write(key: _accessTokenKey, value: accessToken);
      if (refreshToken != null) {
        await _storage.write(key: _refreshTokenKey, value: refreshToken);
      } else {
        await _storage.delete(key: _refreshTokenKey);
      }
      await _storage.write(key: _userKey, value: jsonEncode(user.toJson()));
    });
  }

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) {
    return _guard('save tokens', () async {
      await _storage.write(key: _accessTokenKey, value: accessToken);
      if (refreshToken != null) {
        await _storage.write(key: _refreshTokenKey, value: refreshToken);
      }
    });
  }

  @override
  Future<void> saveUser(UserModel user) {
    return _guard('save user', () {
      return _storage.write(key: _userKey, value: jsonEncode(user.toJson()));
    });
  }

  @override
  Future<String?> getAccessToken() {
    return _guard('read access token', () => _storage.read(key: _accessTokenKey));
  }

  @override
  Future<String?> getRefreshToken() {
    return _guard(
      'read refresh token',
      () => _storage.read(key: _refreshTokenKey),
    );
  }

  @override
  Future<UserModel?> getCachedUser() {
    return _guard('read cached user', () async {
      final raw = await _storage.read(key: _userKey);
      if (raw == null || raw.isEmpty) return null;
      return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    });
  }

  @override
  Future<void> clearSession() {
    return _guard('clear session', () async {
      await _storage.delete(key: _accessTokenKey);
      await _storage.delete(key: _refreshTokenKey);
      await _storage.delete(key: _userKey);
    });
  }
}
