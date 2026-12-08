import '../../domain/entities/weather.dart';

class WeatherModel extends Weather {
  const WeatherModel({
    required super.cityName,
    required super.country,
    required super.temperature,
    required super.feelsLike,
    required super.tempMin,
    required super.tempMax,
    required super.humidity,
    required super.pressure,
    required super.windSpeed,
    required super.cloudiness,
    required super.visibility,
    required super.condition,
    required super.description,
    required super.iconCode,
    required super.timezoneOffset,
    required super.fetchedAt,
    super.sunrise,
    super.sunset,
  });

  /// Parses the OpenWeather `GET /data/2.5/weather` response.
  /// Throws [FormatException] when the payload is not a weather response.
  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final main = json['main'];
    if (main is! Map<String, dynamic>) {
      throw const FormatException('Missing "main" section');
    }
    final sys = json['sys'] as Map<String, dynamic>? ?? const {};
    final wind = json['wind'] as Map<String, dynamic>? ?? const {};
    final clouds = json['clouds'] as Map<String, dynamic>? ?? const {};
    final weatherList = json['weather'] as List<dynamic>? ?? const [];
    final info = weatherList.isNotEmpty && weatherList.first is Map
        ? Map<String, dynamic>.from(weatherList.first as Map)
        : <String, dynamic>{};

    DateTime? unix(dynamic seconds) => seconds is num
        ? DateTime.fromMillisecondsSinceEpoch(seconds.toInt() * 1000, isUtc: true)
        : null;

    return WeatherModel(
      cityName: json['name'] as String? ?? '',
      country: sys['country'] as String? ?? '',
      temperature: (main['temp'] as num?)?.toDouble() ?? 0.0,
      feelsLike: (main['feels_like'] as num?)?.toDouble() ?? 0.0,
      tempMin: (main['temp_min'] as num?)?.toDouble() ?? 0.0,
      tempMax: (main['temp_max'] as num?)?.toDouble() ?? 0.0,
      humidity: (main['humidity'] as num?)?.toInt() ?? 0,
      pressure: (main['pressure'] as num?)?.toInt() ?? 0,
      windSpeed: (wind['speed'] as num?)?.toDouble() ?? 0.0,
      cloudiness: (clouds['all'] as num?)?.toInt() ?? 0,
      visibility: (json['visibility'] as num?)?.toInt() ?? 0,
      condition: info['main'] as String? ?? '',
      description: info['description'] as String? ?? '',
      iconCode: info['icon'] as String? ?? '01d',
      sunrise: unix(sys['sunrise']),
      sunset: unix(sys['sunset']),
      timezoneOffset: (json['timezone'] as num?)?.toInt() ?? 0,
      fetchedAt: DateTime.now(),
    );
  }
}
