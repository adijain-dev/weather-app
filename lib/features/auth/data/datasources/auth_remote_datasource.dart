import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_error_mapper.dart';
import '../../domain/entities/register_params.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  /// `POST /auth/login`
  Future<AuthResponseModel> login({
    required String username,
    required String password,
  });

  /// `POST /users/add` - DummyJSON only *simulates* this: nothing is stored
  /// server-side, so the returned user can never log in afterwards.
  Future<UserModel> register(RegisterParams params);

  /// `GET /auth/me` using the given access token.
  Future<UserModel> getCurrentUser(String accessToken);

  /// `POST /auth/refresh`
  Future<TokenPairModel> refreshSession(String refreshToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  static const int _tokenLifetimeMins = 60;
  final Dio _dio;

  AuthRemoteDataSourceImpl(this._dio);

  @override
  Future<AuthResponseModel> login({
    required String username,
    required String password,
  }) {
    return _guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'username': username,
          'password': password,
          'expiresInMins': _tokenLifetimeMins,
        },
      );
      return AuthResponseModel.fromJson(_body(response));
    });
  }

  @override
  Future<UserModel> register(RegisterParams params) {
    return _guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/users/add',
        data: {
          'firstName': params.firstName,
          'lastName': params.lastName,
          'username': params.username,
          'email': params.email,
          'password': params.password,
        },
      );
      return UserModel.fromJson(_body(response));
    });
  }

  @override
  Future<UserModel> getCurrentUser(String accessToken) {
    return _guard(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/auth/me',
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );
      return UserModel.fromJson(_body(response));
    });
  }

  @override
  Future<TokenPairModel> refreshSession(String refreshToken) {
    return _guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {
          'refreshToken': refreshToken,
          'expiresInMins': _tokenLifetimeMins,
        },
      );
      return TokenPairModel.fromJson(_body(response));
    });
  }

  Map<String, dynamic> _body(Response<Map<String, dynamic>> response) {
    final data = response.data;
    if (data == null) throw const ParseException();
    return data;
  }

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw mapDioException(e);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const ParseException();
    }
  }
}
