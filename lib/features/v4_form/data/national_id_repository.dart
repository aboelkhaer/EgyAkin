import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../domain/national_id.dart';

abstract class NationalIdRepository {
  /// Null when the server could not be reached (the form just doesn't fill).
  Future<NationalIdResult?> parse(String nationalId);
}

class DioNationalIdRepository implements NationalIdRepository {
  DioNationalIdRepository(this._dioFactory);

  final DioFactory _dioFactory;

  @override
  Future<NationalIdResult?> parse(String nationalId) async {
    try {
      final dio = await _dioFactory.getDio();
      // In the body, never in the URL, so the ID stays out of access logs.
      final response = await dio.post<dynamic>(
        ApiEndPoint.nationalIdParse,
        data: {'national_id': nationalId},
      );
      return NationalIdResult.fromResponse(response.data);
    } on DioException catch (error) {
      if (error.response?.statusCode == 422) {
        return NationalIdResult.fromResponse(error.response?.data);
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
