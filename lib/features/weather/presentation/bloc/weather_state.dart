part of 'weather_bloc.dart';

enum WeatherStatus { initial, loading, loaded, failure }

class WeatherState extends Equatable {
  final WeatherStatus status;
  final Weather? weather;

  /// The city of the most recent request (used by retry / refresh).
  final String query;
  final String? errorMessage;

  const WeatherState({
    this.status = WeatherStatus.initial,
    this.weather,
    this.query = '',
    this.errorMessage,
  });

  WeatherState copyWith({
    WeatherStatus? status,
    Weather? weather,
    String? query,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WeatherState(
      status: status ?? this.status,
      weather: weather ?? this.weather,
      query: query ?? this.query,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, weather, query, errorMessage];
}
