import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class NoInternetFailure extends Failure {
  const NoInternetFailure() : super('No internet connection');
}

class TimeoutFailure extends Failure {
  const TimeoutFailure() : super('Request timed out');
}

class BadRequestFailure extends Failure {
  const BadRequestFailure(super.message);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(super.message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

class RateLimitFailure extends Failure {
  const RateLimitFailure() : super('Too many requests. Try again later');
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class ParseFailure extends Failure {
  const ParseFailure() : super('Unexpected response format');
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

class ConfigFailure extends Failure {
  const ConfigFailure(super.message);
}

class UnknownFailure extends Failure {
  const UnknownFailure() : super('Something went wrong');
}
