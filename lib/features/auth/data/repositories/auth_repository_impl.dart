import 'package:fpdart/fpdart.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/register_params.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, User>> login({
    required String username,
    required String password,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NoInternetFailure());
    }
    try {
      final authResponse = await _remoteDataSource.login(
        username: username,
        password: password,
      );
      await _localDataSource.saveSession(
        accessToken: authResponse.accessToken,
        refreshToken: authResponse.refreshToken,
        user: authResponse.user,
      );
      return Right(authResponse.user);
    } on AppException catch (e) {
      return Left(failureFromException(e));
    }
  }

  /// DummyJSON's `/users/add` is simulated: it echoes the user back but never
  /// stores it. We therefore call it, report success, and deliberately do NOT
  /// create a session - the user has to sign in with a real DummyJSON account.
  @override
  Future<Either<Failure, User>> register(RegisterParams params) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NoInternetFailure());
    }
    try {
      final user = await _remoteDataSource.register(params);
      return Right(user);
    } on AppException catch (e) {
      return Left(failureFromException(e));
    }
  }

  /// Restores and VALIDATES the saved session:
  /// token -> GET /auth/me -> (401) POST /auth/refresh -> retry /auth/me.
  /// If the server cannot be reached, the cached session is kept so the app
  /// still opens offline. Invalid/expired sessions are wiped.
  @override
  Future<Either<Failure, User?>> checkAuthStatus() async {
    try {
      final token = await _localDataSource.getAccessToken();
      if (token == null || token.isEmpty) return const Right(null);

      final cached = await _localDataSource.getCachedUser();
      try {
        if (!await _networkInfo.isConnected) throw const NoInternetException();
        final user = await _verifySession(token);
        if (user == null) {
          await _localDataSource.clearSession();
          return const Right(null);
        }
        return Right(user);
      } on NoInternetException {
        return _keepCachedSession(cached);
      } on TimeoutAppException {
        return _keepCachedSession(cached);
      } on ServerException {
        return _keepCachedSession(cached);
      }
    } on AppException catch (e) {
      return Left(failureFromException(e));
    }
  }

  Future<Either<Failure, User?>> _keepCachedSession(UserModel? cached) async {
    if (cached == null) {
      await _localDataSource.clearSession();
      return const Right(null);
    }
    return Right(cached);
  }

  Future<User?> _verifySession(String accessToken) async {
    try {
      final user = await _remoteDataSource.getCurrentUser(accessToken);
      await _localDataSource.saveUser(user);
      return user;
    } on UnauthorizedException {
      return _refreshSession();
    }
  }

  Future<User?> _refreshSession() async {
    final refreshToken = await _localDataSource.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;
    try {
      final tokens = await _remoteDataSource.refreshSession(refreshToken);
      await _localDataSource.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      final user = await _remoteDataSource.getCurrentUser(tokens.accessToken);
      await _localDataSource.saveUser(user);
      return user;
    } on UnauthorizedException {
      return null;
    } on BadRequestException {
      return null;
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      await _localDataSource.clearSession();
      return const Right(unit);
    } on AppException catch (e) {
      return Left(failureFromException(e));
    }
  }
}
