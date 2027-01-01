import 'package:dio/dio.dart';
import 'package:egy_akin/app/constants/app_strings.dart';

/// The server answers a consultation that is not there, or not this doctor's,
/// with "200 OK" and an empty list where one consultation is expected.
abstract final class MissingConsultation {
  static final _oneConsultation = RegExp(r'/consultations/\d+$');

  /// The "not found" that answer means, or null for any other answer.
  static DioException? of(Response<dynamic> answer) {
    final request = answer.requestOptions;
    final data = answer.data;
    if (request.method.toUpperCase() != 'GET' ||
        data is! List ||
        data.isNotEmpty ||
        !_oneConsultation.hasMatch(request.uri.path)) {
      return null;
    }
    return DioException.badResponse(
      statusCode: 404,
      requestOptions: request,
      response: Response<dynamic>(
        requestOptions: request,
        statusCode: 404,
        data: {'message': AppStrings.notFoundError},
      ),
    );
  }
}
