import 'package:equatable/equatable.dart';

class Weather extends Equatable {
  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final int pressure;
  final double windSpeed;
  final int cloudiness;
  final int visibility; // metres
  final String condition;
  final String description;
  final String iconCode;
  final DateTime? sunrise; // UTC
  final DateTime? sunset; // UTC
  final int timezoneOffset; // seconds from UTC
  final DateTime fetchedAt;

  const Weather({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.pressure,
    required this.windSpeed,
    required this.cloudiness,
    required this.visibility,
    required this.condition,
    required this.description,
    required this.iconCode,
    required this.timezoneOffset,
    required this.fetchedAt,
    this.sunrise,
    this.sunset,
  });

  String get iconUrl => 'https://openweathermap.org/img/wn/$iconCode@2x.png';

  @override
  List<Object?> get props => [
        cityName,
        country,
        temperature,
        feelsLike,
        tempMin,
        tempMax,
        humidity,
        pressure,
        windSpeed,
        cloudiness,
        visibility,
        condition,
        description,
        iconCode,
        sunrise,
        sunset,
        timezoneOffset,
        fetchedAt,
      ];
}
