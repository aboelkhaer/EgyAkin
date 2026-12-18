import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../domain/completeness.dart';

abstract class CompletenessRepository {
  Future<CompletenessReport> completeness(String patientId);
  Future<CompletenessReport> review(String patientId);
}

class DioCompletenessRepository implements CompletenessRepository {
  DioCompletenessRepository(this._dioFactory);

  final DioFactory _dioFactory;

  Future<CompletenessReport> _get(String url) async {
    final dio = await _dioFactory.getDio();
    final response = await dio.get<dynamic>(url);
    return CompletenessReport.fromResponse(response.data);
  }

  @override
  Future<CompletenessReport> completeness(String patientId) =>
      _get(ApiEndPoint.patientCompleteness(patientId));

  @override
  Future<CompletenessReport> review(String patientId) =>
      _get(ApiEndPoint.patientReview(patientId));
}
