import 'dart:io';

import 'package:dio/dio.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final request = RequestOptions(path: '/x');

  Failure offline(Object cause) => ErrorHandler.handle(
    DioException(
      requestOptions: request,
      type: DioExceptionType.connectionError,
      error: cause,
    ),
  ).failure;

  Failure answered(int status, dynamic body) => ErrorHandler.handle(
    DioException(
      requestOptions: request,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: request, statusCode: status, data: body),
    ),
  ).failure;

  test('a request that could not leave the phone is "no internet"', () {
    for (final cause in [
      const SocketException(
        "Failed host lookup: 'api.egyakin.com'",
        osError: OSError('No address associated with hostname', 7),
      ),
      const SocketException('x', osError: OSError('unreachable', 101)),
      const SocketException('x', osError: OSError('No route to host', 65)),
    ]) {
      expect(offline(cause).code, ResponseCode.noInternetConnection);
    }
  });

  // The chat sends again by itself after "no internet"; a dropped connection
  // may have reached the server, and would post the message twice.
  test('a refused or dropped connection is not', () {
    for (final cause in [
      const SocketException('x', osError: OSError('Connection reset', 104)),
      const SocketException('x', osError: OSError('refused', 111)),
      const HttpException('Connection closed'),
    ]) {
      expect(offline(cause).code, ResponseCode.defaultError);
    }
  });

  test('the maintenance answer says the app is being updated', () {
    for (final body in [
      '<html>503</html>',
      null,
      {
        'message': 'Server error',
        'errors': {'title': 'Service Unavailable'},
      },
    ]) {
      final failure = answered(503, body);
      expect(failure.code, 503);
      expect(failure.message, AppStrings.serverUpdating);
    }
  });

  test('other 503 answers and errors keep their own message', () {
    expect(answered(503, {'message': 'AI is busy'}).message, 'AI is busy');
    expect(answered(500, {'message': 'Server error'}).message, 'Server error');
  });

  test('a web page or a technical message is never shown', () {
    for (final body in [
      '<html><h1>502 Bad Gateway</h1></html>',
      null,
      {'message': 'Internal server error'},
      {'message': 'خطأ في الخادم الداخلي'},
      {'message': 'Failed to store FCM token.'},
      {'message': 'SQLSTATE[42S02]: Base table not found'},
    ]) {
      expect(answered(500, body).message, AppStrings.defaultError);
    }
  });

  test('a 401 without a message is still read as signed out', () {
    expect(answered(401, {'message': 'Unauthenticated.'}).message,
        'Unauthenticated.');
    expect(answered(401, null).code, ResponseCode.unauthorized);
  });
}
