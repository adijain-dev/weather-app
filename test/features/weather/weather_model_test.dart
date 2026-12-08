import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/data/models/weather_model.dart';

import '../../helpers/sample_weather.dart';

void main() {
  test('parses an OpenWeather /weather response', () {
    final w = WeatherModel.fromJson(sampleWeatherJson());

    expect(w.cityName, 'London');
    expect(w.country, 'GB');
    expect(w.temperature, 12.5);
    expect(w.feelsLike, 11.2);
    expect(w.humidity, 72);
    expect(w.windSpeed, 4.1);
    expect(w.pressure, 1015);
    expect(w.visibility, 10000);
    expect(w.description, 'clear sky');
    expect(w.iconCode, '01d');
    expect(w.sunrise, DateTime.fromMillisecondsSinceEpoch(1700000000 * 1000, isUtc: true));
    expect(w.timezoneOffset, 3600);
    expect(w.iconUrl, 'https://openweathermap.org/img/wn/01d@2x.png');
  });

  test('rejects a payload that is not a weather response', () {
    expect(
      () => WeatherModel.fromJson({'cod': '404', 'message': 'city not found'}),
      throwsFormatException,
    );
  });
}
