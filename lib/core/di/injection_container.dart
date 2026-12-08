import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/weather/data/datasources/weather_local_datasource.dart';
import '../../features/weather/data/datasources/weather_remote_datasource.dart';
import '../../features/weather/data/repositories/weather_repository_impl.dart';
import '../../features/weather/domain/repositories/weather_repository.dart';
import '../../features/weather/domain/usecases/weather_usecases.dart';
import '../../features/weather/presentation/bloc/history_bloc.dart';
import '../../features/weather/presentation/bloc/weather_bloc.dart';
import '../config/app_config.dart';
import '../network/dio_client.dart';
import '../network/network_info.dart';
import '../router/app_router.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  final sharedPreferences = await SharedPreferences.getInstance();

  // ---- Core ----
  sl.registerSingleton<SharedPreferences>(sharedPreferences);
  sl.registerLazySingleton<Connectivity>(() => Connectivity());
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));
  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );

  // ---- Auth (DummyJSON) ----
  sl.registerLazySingleton<Dio>(
    () => createDio(baseUrl: AppConfig.authBaseUrl),
    instanceName: 'authDio',
  );
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl<Dio>(instanceName: 'authDio')),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => CheckAuthStatusUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton<AuthBloc>(
    () => AuthBloc(
      loginUseCase: sl(),
      registerUseCase: sl(),
      checkAuthStatusUseCase: sl(),
      logoutUseCase: sl(),
    ),
  );
  sl.registerLazySingleton<AppRouter>(() => AppRouter(sl()));

  // ---- Weather (OpenWeather) ----
  sl.registerLazySingleton<Dio>(
    () => createDio(baseUrl: AppConfig.weatherBaseUrl),
    instanceName: 'weatherDio',
  );
  sl.registerLazySingleton<WeatherRemoteDataSource>(
    () => WeatherRemoteDataSourceImpl(sl<Dio>(instanceName: 'weatherDio')),
  );
  sl.registerLazySingleton<WeatherLocalDataSource>(
    () => WeatherLocalDataSourceImpl(sl()),
  );
  // Singleton so its short-lived in-memory cache survives screen changes.
  sl.registerLazySingleton<WeatherRepository>(
    () => WeatherRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetWeatherByCityUseCase(sl()));
  sl.registerLazySingleton(() => GetSearchHistoryUseCase(sl()));
  sl.registerLazySingleton(() => SaveSearchHistoryUseCase(sl()));
  sl.registerLazySingleton(() => RemoveSearchHistoryItemUseCase(sl()));
  sl.registerLazySingleton(() => ClearSearchHistoryUseCase(sl()));

  // Blocs that belong to a screen / signed-in user are factories.
  sl.registerFactory<WeatherBloc>(
    () => WeatherBloc(getWeatherByCity: sl()),
  );
  sl.registerFactoryParam<HistoryBloc, int, void>(
    (userId, _) => HistoryBloc(
      userId: userId,
      getHistory: sl(),
      saveItem: sl(),
      removeItem: sl(),
      clearAll: sl(),
    ),
  );
}
