import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/network/dio_error_mapper.dart';

DioException _bad(int code, [dynamic data]) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: code,
      data: data,
    ),
  );
}

void main() {
  test('404 -> NotFoundException with server message (invalid city)', () {
    final e = mapDioException(_bad(404, {'message': 'city not found'}));
    expect(e, isA<NotFoundException>());
    expect(e.message, 'city not found');
  });

  test('401 -> UnauthorizedException (bad API key / token)', () {
    expect(mapDioException(_bad(401)), isA<UnauthorizedException>());
  });

  test('429 -> RateLimitException', () {
    expect(mapDioException(_bad(429)), isA<RateLimitException>());
  });

  test('5xx -> ServerException', () {
    expect(mapDioException(_bad(503)), isA<ServerException>());
  });

  test('connection error -> NoInternetException', () {
    final e = DioException(
      requestOptions: RequestOptions(path: '/x'),
      type: DioExceptionType.connectionError,
    );
    expect(mapDioException(e), isA<NoInternetException>());
  });

  test('timeouts -> TimeoutAppException', () {
    final e = DioException(
      requestOptions: RequestOptions(path: '/x'),
      type: DioExceptionType.receiveTimeout,
    );
    expect(mapDioException(e), isA<TimeoutAppException>());
  });
}
