import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/features/weather/domain/entities/weather.dart';
import 'package:weather_app/features/weather/domain/usecases/weather_usecases.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_bloc.dart';

import '../../helpers/sample_weather.dart';

class MockGetWeather extends Mock implements GetWeatherByCityUseCase {}

// One shared instance: Weather.fetchedAt is DateTime.now(), so two separately
// created samples would never be equal.
final tWeather = sampleWeather();

void main() {
  late MockGetWeather getWeather;

  setUpAll(() => registerFallbackValue(const GetWeatherParams('x')));
  setUp(() => getWeather = MockGetWeather());

  WeatherBloc build() => WeatherBloc(getWeatherByCity: getWeather);

  blocTest<WeatherBloc, WeatherState>(
    'search success -> loading, loaded',
    build: () {
      when(() => getWeather(any())).thenAnswer(
        (_) async => Right<Failure, Weather>(tWeather),
      );
      return build();
    },
    act: (b) => b.add(const WeatherRequested('London')),
    expect: () => [
      const WeatherState(status: WeatherStatus.loading, query: 'London'),
      WeatherState(
        status: WeatherStatus.loaded,
        query: 'London',
        weather: tWeather,
      ),
    ],
  );

  blocTest<WeatherBloc, WeatherState>(
    'invalid location -> loading, failure with the message',
    build: () {
      when(() => getWeather(any())).thenAnswer(
        (_) async =>
            const Left<Failure, Weather>(NotFoundFailure('city not found')),
      );
      return build();
    },
    act: (b) => b.add(const WeatherRequested('Nowhereville')),
    expect: () => [
      const WeatherState(status: WeatherStatus.loading, query: 'Nowhereville'),
      const WeatherState(
        status: WeatherStatus.failure,
        query: 'Nowhereville',
        errorMessage: 'city not found',
      ),
    ],
  );

  blocTest<WeatherBloc, WeatherState>(
    'blank input is ignored',
    build: build,
    act: (b) => b.add(const WeatherRequested('   ')),
    expect: () => <WeatherState>[],
    verify: (_) => verifyNever(() => getWeather(any())),
  );

  blocTest<WeatherBloc, WeatherState>(
    'a second request for the city that is already loading is dropped',
    build: () {
      when(() => getWeather(any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 30));
        return Right<Failure, Weather>(sampleWeather());
      });
      return build();
    },
    act: (b) {
      b.add(const WeatherRequested('London'));
      b.add(const WeatherRequested('london'));
    },
    wait: const Duration(milliseconds: 120),
    verify: (_) => verify(() => getWeather(any())).called(1),
  );

  blocTest<WeatherBloc, WeatherState>(
    'a stale slow response never overwrites a newer search',
    build: () {
      when(() => getWeather(any())).thenAnswer((invocation) async {
        final params = invocation.positionalArguments.first as GetWeatherParams;
        if (params.city == 'Slow') {
          await Future<void>.delayed(const Duration(milliseconds: 80));
        }
        return Right<Failure, Weather>(sampleWeather(name: params.city));
      });
      return build();
    },
    act: (b) {
      b.add(const WeatherRequested('Slow'));
      b.add(const WeatherRequested('Fast'));
    },
    wait: const Duration(milliseconds: 200),
    verify: (b) {
      expect(b.state.status, WeatherStatus.loaded);
      expect(b.state.weather?.cityName, 'Fast');
    },
  );
}
