import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/search_history_item.dart';
import '../entities/weather.dart';
import '../repositories/weather_repository.dart';

class GetWeatherParams extends Equatable {
  final String city;
  final bool forceRefresh;

  const GetWeatherParams(this.city, {this.forceRefresh = false});

  @override
  List<Object?> get props => [city, forceRefresh];
}

class GetWeatherByCityUseCase implements UseCase<Weather, GetWeatherParams> {
  final WeatherRepository _repository;
  GetWeatherByCityUseCase(this._repository);

  @override
  Future<Either<Failure, Weather>> call(GetWeatherParams params) {
    return _repository.getWeatherByCity(
      params.city,
      forceRefresh: params.forceRefresh,
    );
  }
}

class GetSearchHistoryUseCase implements UseCase<List<SearchHistoryItem>, int> {
  final WeatherRepository _repository;
  GetSearchHistoryUseCase(this._repository);

  @override
  Future<Either<Failure, List<SearchHistoryItem>>> call(int userId) {
    return _repository.getSearchHistory(userId);
  }
}

class SaveHistoryParams extends Equatable {
  final int userId;
  final SearchHistoryItem item;

  const SaveHistoryParams({required this.userId, required this.item});

  @override
  List<Object?> get props => [userId, item];
}

class SaveSearchHistoryUseCase
    implements UseCase<List<SearchHistoryItem>, SaveHistoryParams> {
  final WeatherRepository _repository;
  SaveSearchHistoryUseCase(this._repository);

  @override
  Future<Either<Failure, List<SearchHistoryItem>>> call(
    SaveHistoryParams params,
  ) {
    return _repository.saveSearchHistory(params.userId, params.item);
  }
}

class RemoveHistoryParams extends Equatable {
  final int userId;
  final String cityName;

  const RemoveHistoryParams({required this.userId, required this.cityName});

  @override
  List<Object?> get props => [userId, cityName];
}

class RemoveSearchHistoryItemUseCase
    implements UseCase<List<SearchHistoryItem>, RemoveHistoryParams> {
  final WeatherRepository _repository;
  RemoveSearchHistoryItemUseCase(this._repository);

  @override
  Future<Either<Failure, List<SearchHistoryItem>>> call(
    RemoveHistoryParams params,
  ) {
    return _repository.removeSearchHistoryItem(params.userId, params.cityName);
  }
}

class ClearSearchHistoryUseCase implements UseCase<Unit, int> {
  final WeatherRepository _repository;
  ClearSearchHistoryUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(int userId) {
    return _repository.clearSearchHistory(userId);
  }
}
