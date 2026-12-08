import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/weather.dart';
import '../../domain/usecases/weather_usecases.dart';

part 'weather_event.dart';
part 'weather_state.dart';

/// Loads the weather of ONE city at a time. Screens create their own instance,
/// so state never leaks between screens or between users.
class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  final GetWeatherByCityUseCase _getWeatherByCity;
  int _latestRequest = 0;

  WeatherBloc({required GetWeatherByCityUseCase getWeatherByCity})
      : _getWeatherByCity = getWeatherByCity,
        super(const WeatherState()) {
    on<WeatherRequested>(_onRequested);
  }

  Future<void> _onRequested(
    WeatherRequested event,
    Emitter<WeatherState> emit,
  ) async {
    final city = event.city.trim();
    if (city.isEmpty) return;

    // Ignore a duplicate request for the city that is already loading.
    if (state.status == WeatherStatus.loading &&
        state.query.toLowerCase() == city.toLowerCase()) {
      return;
    }

    final requestId = ++_latestRequest;
    emit(
      state.copyWith(
        status: WeatherStatus.loading,
        query: city,
        clearError: true,
      ),
    );

    final result = await _getWeatherByCity(
      GetWeatherParams(city, forceRefresh: event.forceRefresh),
    );

    // A newer request was started meanwhile: drop this stale response.
    if (requestId != _latestRequest) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: WeatherStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (weather) => emit(
        state.copyWith(
          status: WeatherStatus.loaded,
          weather: weather,
          clearError: true,
        ),
      ),
    );
  }
}
