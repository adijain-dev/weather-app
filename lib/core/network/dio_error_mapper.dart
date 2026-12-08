import 'dart:io';

import 'package:dio/dio.dart';

import '../error/exceptions.dart';

AppException mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return const TimeoutAppException();

    case DioExceptionType.connectionError:
      return const NoInternetException();

    case DioExceptionType.badResponse:
      return _fromResponse(e.response);

    default:
      if (e.error is SocketException) return const NoInternetException();
      return const UnknownException();
  }
}

AppException _fromResponse(Response<dynamic>? response) {
  final code = response?.statusCode ?? 0;
  final serverMessage = _extractMessage(response?.data);

  if (code == 400) return BadRequestException(serverMessage ?? 'Bad request');
  if (code == 401 || code == 403) {
    return UnauthorizedException(serverMessage ?? 'Unauthorized');
  }
  if (code == 404) return NotFoundException(serverMessage ?? 'Not found');
  if (code == 429) return const RateLimitException();
  if (code >= 500) return const ServerException();
  return const UnknownException();
}

String? _extractMessage(dynamic data) {
  if (data is Map && data['message'] is String) {
    return data['message'] as String;
  }
  return null;
}
