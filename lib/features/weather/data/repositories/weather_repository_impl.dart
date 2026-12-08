import 'package:fpdart/fpdart.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/search_history_item.dart';
import '../../domain/entities/weather.dart';
import '../../domain/repositories/weather_repository.dart';
import '../datasources/weather_local_datasource.dart';
import '../datasources/weather_remote_datasource.dart';
import '../models/search_history_model.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  final WeatherRemoteDataSource _remoteDataSource;
  final WeatherLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;
  final Map<String, _CacheEntry> _cache = {};

  /// How long a fetched weather result is reused before hitting the API again.
  final Duration cacheTtl;

  WeatherRepositoryImpl({
    this.cacheTtl = const Duration(minutes: 10),
    required WeatherRemoteDataSource remoteDataSource,
    required WeatherLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, Weather>> getWeatherByCity(
    String city, {
    bool forceRefresh = false,
  }) async {
    final key = city.trim().toLowerCase();

    // Avoid unnecessary duplicate API requests: reuse a recent result.
    final cached = _cache[key];
    if (!forceRefresh &&
        cached != null &&
        DateTime.now().difference(cached.storedAt) < cacheTtl) {
      return Right(cached.weather);
    }

    if (!await _networkInfo.isConnected) {
      return const Left(NoInternetFailure());
    }
    try {
      final weather = await _remoteDataSource.getWeatherByCity(city);
      _cache[key] = _CacheEntry(weather, DateTime.now());
      return Right(weather);
    } on AppException catch (e) {
      return Left(failureFromException(e));
    }
  }

  @override
  Future<Either<Failure, List<SearchHistoryItem>>> getSearchHistory(
    int userId,
  ) async {
    try {
      final items = await _localDataSource.getHistory(userId);
      return Right(items);
    } on AppException catch (e) {
      return Left(failureFromException(e));
    }
  }

  @override
  Future<Either<Failure, List<SearchHistoryItem>>> saveSearchHistory(
    int userId,
    SearchHistoryItem item,
  ) async {
    try {
      final items = await _localDataSource.saveHistoryItem(
        userId,
        SearchHistoryModel.fromEntity(item),
      );
      return Right(items);
    } on AppException catch (e) {
      return Left(failureFromException(e));
    }
  }

  @override
  Future<Either<Failure, List<SearchHistoryItem>>> removeSearchHistoryItem(
    int userId,
    String cityName,
  ) async {
    try {
      final items = await _localDataSource.removeHistoryItem(userId, cityName);
      return Right(items);
    } on AppException catch (e) {
      return Left(failureFromException(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> clearSearchHistory(int userId) async {
    try {
      await _localDataSource.clearHistory(userId);
      return const Right(unit);
    } on AppException catch (e) {
      return Left(failureFromException(e));
    }
  }
}

class _CacheEntry {
  final Weather weather;
  final DateTime storedAt;
  const _CacheEntry(this.weather, this.storedAt);
}
