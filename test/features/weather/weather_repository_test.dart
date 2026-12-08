import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/network/network_info.dart';
import 'package:weather_app/features/weather/data/datasources/weather_local_datasource.dart';
import 'package:weather_app/features/weather/data/datasources/weather_remote_datasource.dart';
import 'package:weather_app/features/weather/data/repositories/weather_repository_impl.dart';

import '../../helpers/sample_weather.dart';

class MockRemote extends Mock implements WeatherRemoteDataSource {}

class MockLocal extends Mock implements WeatherLocalDataSource {}

class MockNetwork extends Mock implements NetworkInfo {}

void main() {
  late MockRemote remote;
  late MockNetwork network;

  WeatherRepositoryImpl buildRepo({Duration ttl = const Duration(minutes: 10)}) {
    return WeatherRepositoryImpl(
      cacheTtl: ttl,
      remoteDataSource: remote,
      localDataSource: MockLocal(),
      networkInfo: network,
    );
  }

  setUp(() {
    remote = MockRemote();
    network = MockNetwork();
    when(() => network.isConnected).thenAnswer((_) async => true);
    when(() => remote.getWeatherByCity(any()))
        .thenAnswer((_) async => sampleWeather());
  });

  test('returns parsed weather from the API', () async {
    final result = await buildRepo().getWeatherByCity('London');

    expect(result.isRight(), isTrue);
    expect(result.fold((_) => '', (w) => w.cityName), 'London');
  });

  test('duplicate searches reuse the cache (one API call)', () async {
    final repo = buildRepo();

    await repo.getWeatherByCity('London');
    await repo.getWeatherByCity('  london ');

    verify(() => remote.getWeatherByCity(any())).called(1);
  });

  test('forceRefresh bypasses the cache', () async {
    final repo = buildRepo();

    await repo.getWeatherByCity('London');
    await repo.getWeatherByCity('London', forceRefresh: true);

    verify(() => remote.getWeatherByCity(any())).called(2);
  });

  test('an expired cache entry triggers a new API call', () async {
    final repo = buildRepo(ttl: Duration.zero);

    await repo.getWeatherByCity('London');
    await repo.getWeatherByCity('London');

    verify(() => remote.getWeatherByCity(any())).called(2);
  });

  test('offline without cache -> NoInternetFailure', () async {
    when(() => network.isConnected).thenAnswer((_) async => false);

    final result = await buildRepo().getWeatherByCity('London');

    expect(result.fold((l) => l, (_) => null), isA<NoInternetFailure>());
    verifyNever(() => remote.getWeatherByCity(any()));
  });

  test('invalid city -> NotFoundFailure', () async {
    when(() => remote.getWeatherByCity(any()))
        .thenThrow(const NotFoundException('city not found'));

    final result = await buildRepo().getWeatherByCity('Nowhereville');

    expect(result.fold((l) => l, (_) => null), isA<NotFoundFailure>());
  });

  test('rate limit and bad API key map to their failures', () async {
    when(() => remote.getWeatherByCity('a')).thenThrow(const RateLimitException());
    when(() => remote.getWeatherByCity('b'))
        .thenThrow(const UnauthorizedException('bad key'));
    final repo = buildRepo();

    expect((await repo.getWeatherByCity('a')).fold((l) => l, (_) => null),
        isA<RateLimitFailure>());
    expect((await repo.getWeatherByCity('b')).fold((l) => l, (_) => null),
        isA<UnauthorizedFailure>());
  });

  test('failed requests are not cached', () async {
    when(() => remote.getWeatherByCity(any()))
        .thenThrow(const ServerException());
    final repo = buildRepo();

    await repo.getWeatherByCity('London');
    await repo.getWeatherByCity('London');

    verify(() => remote.getWeatherByCity(any())).called(2);
  });
}
