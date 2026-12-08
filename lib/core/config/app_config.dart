import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../error/exceptions.dart';

class AppConfig {
  AppConfig._();

  static const String weatherBaseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String authBaseUrl = 'https://dummyjson.com';

  /// Optional compile-time override:
  /// `flutter build apk --dart-define=OPENWEATHER_API_KEY=xxxx`
  static const String _definedKey = String.fromEnvironment('OPENWEATHER_API_KEY');

  /// Resolution order: `--dart-define` first, then the `.env` asset.
  /// Throws [ConfigException] (shown as a normal error message in the UI)
  /// instead of crashing the app when the key is missing.
  static String get openWeatherApiKey {
    final defined = _definedKey.trim();
    if (defined.isNotEmpty) return defined;

    final fromEnv = dotenv.maybeGet('OPENWEATHER_API_KEY')?.trim();
    if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;

    throw const ConfigException(
      'OpenWeather API key is missing. Add OPENWEATHER_API_KEY to the .env file.',
    );
  }
}
