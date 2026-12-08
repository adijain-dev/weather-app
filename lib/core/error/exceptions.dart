sealed class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

class NoInternetException extends AppException {
  const NoInternetException() : super('No internet connection');
}

class TimeoutAppException extends AppException {
  const TimeoutAppException() : super('Request timed out');
}

class BadRequestException extends AppException {
  const BadRequestException([super.message = 'Bad request']);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Unauthorized']);
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Not found']);
}

class RateLimitException extends AppException {
  const RateLimitException() : super('Too many requests. Try again later');
}

class ServerException extends AppException {
  const ServerException([super.message = 'Server error']);
}

class ParseException extends AppException {
  const ParseException() : super('Unexpected response format');
}

class CacheException extends AppException {
  const CacheException([super.message = 'Local storage error']);
}

class ConfigException extends AppException {
  const ConfigException([super.message = 'App configuration error']);
}

class UnknownException extends AppException {
  const UnknownException() : super('Something went wrong');
}
