import 'exceptions.dart';
import 'failures.dart';

Failure failureFromException(AppException e) {
  return switch (e) {
    NoInternetException() => const NoInternetFailure(),
    TimeoutAppException() => const TimeoutFailure(),
    BadRequestException(:final message) => BadRequestFailure(message),
    UnauthorizedException(:final message) => UnauthorizedFailure(message),
    NotFoundException(:final message) => NotFoundFailure(message),
    RateLimitException() => const RateLimitFailure(),
    ServerException(:final message) => ServerFailure(message),
    ParseException() => const ParseFailure(),
    CacheException(:final message) => CacheFailure(message),
    ConfigException(:final message) => ConfigFailure(message),
    UnknownException() => const UnknownFailure(),
  };
}
