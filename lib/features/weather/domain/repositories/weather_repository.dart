import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/search_history_item.dart';
import '../entities/weather.dart';

abstract class WeatherRepository {
  /// [forceRefresh] bypasses the short in-memory cache.
  Future<Either<Failure, Weather>> getWeatherByCity(
    String city, {
    bool forceRefresh = false,
  });

  Future<Either<Failure, List<SearchHistoryItem>>> getSearchHistory(int userId);

  Future<Either<Failure, List<SearchHistoryItem>>> saveSearchHistory(
    int userId,
    SearchHistoryItem item,
  );

  Future<Either<Failure, List<SearchHistoryItem>>> removeSearchHistoryItem(
    int userId,
    String cityName,
  );

  Future<Either<Failure, Unit>> clearSearchHistory(int userId);
}
