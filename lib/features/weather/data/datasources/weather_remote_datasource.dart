import 'package:dio/dio.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_error_mapper.dart';
import '../models/weather_model.dart';

abstract class WeatherRemoteDataSource {
  Future<WeatherModel> getWeatherByCity(String city);
}

class WeatherRemoteDataSourceImpl implements WeatherRemoteDataSource {
  final Dio _dio;

  WeatherRemoteDataSourceImpl(this._dio);

  @override
  Future<WeatherModel> getWeatherByCity(String city) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/weather',
        queryParameters: {
          'q': city.trim(),
          'units': 'metric',
          'appid': AppConfig.openWeatherApiKey,
        },
      );
      final data = response.data;
      if (data == null) throw const ParseException();
      return WeatherModel.fromJson(data);
    } on DioException catch (e) {
      final mapped = mapDioException(e);
      if (mapped is UnauthorizedException) {
        throw const UnauthorizedException(
          'OpenWeather rejected the API key. Check OPENWEATHER_API_KEY '
          '(new keys can take up to 2 hours to activate).',
        );
      }
      if (mapped is NotFoundException) {
        throw NotFoundException('No weather found for "${city.trim()}". '
            'Check the spelling or try "City,CountryCode".');
      }
      throw mapped;
    } on AppException {
      rethrow;
    } catch (_) {
      throw const ParseException();
    }
  }
}
