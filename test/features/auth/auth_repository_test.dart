import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/network/network_info.dart';
import 'package:weather_app/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:weather_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:weather_app/features/auth/data/models/auth_response_model.dart';
import 'package:weather_app/features/auth/data/models/user_model.dart';
import 'package:weather_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:weather_app/features/auth/domain/entities/register_params.dart';

class MockRemote extends Mock implements AuthRemoteDataSource {}

class MockLocal extends Mock implements AuthLocalDataSource {}

class MockNetwork extends Mock implements NetworkInfo {}

const tUser = UserModel(
  id: 1,
  username: 'emilys',
  email: 'emily@x.dev',
  firstName: 'Emily',
  lastName: 'Johnson',
);

const tParams = RegisterParams(
  firstName: 'Adi',
  lastName: 'Jain',
  username: 'adij',
  email: 'adi@x.dev',
  password: 'secret1',
);

void main() {
  late MockRemote remote;
  late MockLocal local;
  late MockNetwork network;
  late AuthRepositoryImpl repo;

  setUpAll(() {
    registerFallbackValue(tUser);
    registerFallbackValue(tParams);
  });

  setUp(() {
    remote = MockRemote();
    local = MockLocal();
    network = MockNetwork();
    repo = AuthRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: local,
      networkInfo: network,
    );
    when(() => network.isConnected).thenAnswer((_) async => true);
    when(
      () => local.saveSession(
        accessToken: any(named: 'accessToken'),
        refreshToken: any(named: 'refreshToken'),
        user: any(named: 'user'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => local.saveTokens(
        accessToken: any(named: 'accessToken'),
        refreshToken: any(named: 'refreshToken'),
      ),
    ).thenAnswer((_) async {});
    when(() => local.saveUser(any())).thenAnswer((_) async {});
    when(() => local.clearSession()).thenAnswer((_) async {});
  });

  group('login', () {
    test('saves the session and returns the user', () async {
      when(
        () => remote.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenAnswer(
        (_) async => const AuthResponseModel(
          user: tUser,
          accessToken: 'access',
          refreshToken: 'refresh',
        ),
      );

      final result = await repo.login(username: 'emilys', password: 'pw');

      expect(result.isRight(), isTrue);
      verify(
        () => local.saveSession(
          accessToken: 'access',
          refreshToken: 'refresh',
          user: tUser,
        ),
      ).called(1);
    });

    test('wrong credentials -> failure, nothing saved', () async {
      when(
        () => remote.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenThrow(const BadRequestException('Invalid credentials'));

      final result = await repo.login(username: 'x', password: 'y');

      expect(result.fold((l) => l, (_) => null), isA<BadRequestFailure>());
      verifyNever(
        () => local.saveSession(
          accessToken: any(named: 'accessToken'),
          refreshToken: any(named: 'refreshToken'),
          user: any(named: 'user'),
        ),
      );
    });

    test('offline -> NoInternetFailure without calling the API', () async {
      when(() => network.isConnected).thenAnswer((_) async => false);

      final result = await repo.login(username: 'a', password: 'b');

      expect(result.fold((l) => l, (_) => null), isA<NoInternetFailure>());
      verifyNever(
        () => remote.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      );
    });
  });

  group('register (DummyJSON simulates it)', () {
    test('succeeds but does NOT create a session', () async {
      when(() => remote.register(any())).thenAnswer((_) async => tUser);

      final result = await repo.register(tParams);

      expect(result.isRight(), isTrue);
      verifyNever(
        () => local.saveSession(
          accessToken: any(named: 'accessToken'),
          refreshToken: any(named: 'refreshToken'),
          user: any(named: 'user'),
        ),
      );
    });

    test('API error is returned as a failure', () async {
      when(() => remote.register(any())).thenThrow(const ServerException());

      final result = await repo.register(tParams);

      expect(result.fold((l) => l, (_) => null), isA<ServerFailure>());
    });
  });

  group('session restoration', () {
    test('no stored token -> signed out', () async {
      when(() => local.getAccessToken()).thenAnswer((_) async => null);

      final result = await repo.checkAuthStatus();

      expect(result.getOrElse((_) => tUser), isNull);
      verifyNever(() => remote.getCurrentUser(any()));
    });

    test('valid token is verified with /auth/me', () async {
      when(() => local.getAccessToken()).thenAnswer((_) async => 'tok');
      when(() => local.getCachedUser()).thenAnswer((_) async => tUser);
      when(() => remote.getCurrentUser('tok')).thenAnswer((_) async => tUser);

      final result = await repo.checkAuthStatus();

      expect(result.getOrElse((_) => null), tUser);
      verify(() => remote.getCurrentUser('tok')).called(1);
    });

    test('expired token is refreshed via /auth/refresh', () async {
      when(() => local.getAccessToken()).thenAnswer((_) async => 'old');
      when(() => local.getCachedUser()).thenAnswer((_) async => tUser);
      when(() => local.getRefreshToken()).thenAnswer((_) async => 'r1');
      when(() => remote.getCurrentUser('old'))
          .thenThrow(const UnauthorizedException('Token Expired!'));
      when(() => remote.refreshSession('r1')).thenAnswer(
        (_) async => const TokenPairModel(accessToken: 'new', refreshToken: 'r2'),
      );
      when(() => remote.getCurrentUser('new')).thenAnswer((_) async => tUser);

      final result = await repo.checkAuthStatus();

      expect(result.getOrElse((_) => null), tUser);
      verify(
        () => local.saveTokens(accessToken: 'new', refreshToken: 'r2'),
      ).called(1);
    });

    test('refresh token rejected -> session wiped, signed out', () async {
      when(() => local.getAccessToken()).thenAnswer((_) async => 'old');
      when(() => local.getCachedUser()).thenAnswer((_) async => tUser);
      when(() => local.getRefreshToken()).thenAnswer((_) async => 'r1');
      when(() => remote.getCurrentUser('old'))
          .thenThrow(const UnauthorizedException());
      when(() => remote.refreshSession('r1'))
          .thenThrow(const UnauthorizedException());

      final result = await repo.checkAuthStatus();

      expect(result.getOrElse((_) => tUser), isNull);
      verify(() => local.clearSession()).called(1);
    });

    test('offline -> cached session is kept', () async {
      when(() => local.getAccessToken()).thenAnswer((_) async => 'tok');
      when(() => local.getCachedUser()).thenAnswer((_) async => tUser);
      when(() => network.isConnected).thenAnswer((_) async => false);

      final result = await repo.checkAuthStatus();

      expect(result.getOrElse((_) => null), tUser);
      verifyNever(() => remote.getCurrentUser(any()));
      verifyNever(() => local.clearSession());
    });

    test('server timeout -> cached session is kept', () async {
      when(() => local.getAccessToken()).thenAnswer((_) async => 'tok');
      when(() => local.getCachedUser()).thenAnswer((_) async => tUser);
      when(() => remote.getCurrentUser('tok'))
          .thenThrow(const TimeoutAppException());

      final result = await repo.checkAuthStatus();

      expect(result.getOrElse((_) => null), tUser);
    });
  });

  test('logout clears the stored session', () async {
    final result = await repo.logout();

    expect(result.isRight(), isTrue);
    verify(() => local.clearSession()).called(1);
  });
}
