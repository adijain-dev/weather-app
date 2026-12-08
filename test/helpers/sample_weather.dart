import 'package:weather_app/features/weather/data/models/weather_model.dart';

Map<String, dynamic> sampleWeatherJson({String name = 'London'}) => {
      'coord': {'lon': -0.13, 'lat': 51.51},
      'weather': [
        {'id': 800, 'main': 'Clear', 'description': 'clear sky', 'icon': '01d'},
      ],
      'main': {
        'temp': 12.5,
        'feels_like': 11.2,
        'temp_min': 10.0,
        'temp_max': 14.0,
        'pressure': 1015,
        'humidity': 72,
      },
      'visibility': 10000,
      'wind': {'speed': 4.1, 'deg': 240},
      'clouds': {'all': 0},
      'sys': {'country': 'GB', 'sunrise': 1700000000, 'sunset': 1700030000},
      'timezone': 3600,
      'name': name,
      'cod': 200,
    };

WeatherModel sampleWeather({String name = 'London'}) =>
    WeatherModel.fromJson(sampleWeatherJson(name: name));
