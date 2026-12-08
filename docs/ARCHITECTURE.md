# Architecture

Feature-first Clean Architecture. Dependencies point inwards: Presentation -> Domain <- Data.

```
lib/
  core/        config (AppConfig), error (exceptions -> failures), network (Dio, error mapper,
               connectivity), router (GoRouter + guards), di (GetIt), utils, shared widgets
  features/
    auth/      data (remote DummyJSON, local secure storage, repository impl)
               domain (User, use cases, repository contract)
               presentation (AuthBloc, Splash/Login/Register)
    weather/   data (OpenWeather remote, SharedPreferences history, repository impl + cache)
               domain (Weather, SearchHistoryItem, use cases, repository contract)
               presentation (WeatherBloc, HistoryBloc, Home/Results/History pages, widgets)
```

## Layers
- **Presentation** only dispatches events and renders states. No API, storage or business rules in widgets.
- **Domain** is plain Dart: entities, `UseCase<Type, Params>`, repository interfaces. Results are `Either<Failure, T>` (fpdart).
- **Data** owns Dio calls, JSON models, secure/shared storage. Raw `DioException`s become typed `AppException`s
  (`dio_error_mapper.dart`), repositories turn those into `Failure`s with user-readable messages.

## State management (BLoC)
- `AuthBloc` (app-wide singleton): `initial -> loading -> authenticated | unauthenticated | registered | failure`.
  GoRouter listens to it and redirects (session protection).
- `HistoryBloc`: created in a `ShellRoute` per signed-in user and disposed on logout, so users never see each other's data.
- `WeatherBloc`: one per screen (Home, each Results page) - loads one city, ignores duplicate in-flight requests and
  drops stale responses.

## Authentication & session
1. Login -> access + refresh token and profile saved with `flutter_secure_storage`.
2. App start -> `/auth/me`; 401 -> `/auth/refresh` -> retry; still invalid -> `clearSession()` -> Login.
3. No connection / timeout / 5xx while verifying -> cached session kept (app works offline).
4. `AuthSessionValidationRequested` runs on every app resume.
5. Registration (`/users/add`) is simulated by DummyJSON, so no session is created.

## Weather & history
- `WeatherRepositoryImpl` caches results per city for 10 minutes (`forceRefresh` for pull-to-refresh / retry).
- API key: `--dart-define` first, then `.env`; a missing key surfaces as a normal error message, not a crash.
- History key `weather_search_history_<userId>` in SharedPreferences, newest first, de-duplicated, max 20,
  corrupt entries skipped.

## Routing
`/splash`, `/login`, `/register` (public) and `/home`, `/results?city=`, `/history` (inside the authenticated shell).
