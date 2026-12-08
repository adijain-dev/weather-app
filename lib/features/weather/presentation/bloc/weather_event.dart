part of 'weather_bloc.dart';

sealed class WeatherEvent extends Equatable {
  const WeatherEvent();

  @override
  List<Object?> get props => [];
}

class WeatherRequested extends WeatherEvent {
  final String city;

  /// true for pull-to-refresh / retry: skips the repository cache.
  final bool forceRefresh;

  const WeatherRequested(this.city, {this.forceRefresh = false});

  @override
  List<Object?> get props => [city, forceRefresh];
}
