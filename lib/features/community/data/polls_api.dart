import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import 'models/get_posts_community_model_response.dart';

/// Votes and choices of the polls in posts. Every call answers the whole
/// poll as the server has it now. Throws [PatientApiException].
abstract class PollsApi {
  /// [voted] is what the doctor wants for this choice, so the same call sent
  /// twice changes nothing.
  Future<PollModelResponse> vote(
    int pollId,
    int optionId, {
    required bool voted,
  });

  Future<PollModelResponse> addOption(int pollId, String text);
}

class DioPollsApi implements PollsApi {
  DioPollsApi(this._dioFactory);

  final DioFactory _dioFactory;

  Future<PollModelResponse> _send(String path, Object body, String key) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.post<dynamic>(
        '${ApiEndPoint.baseUrl}/api/v4/polls/$path',
        data: body,
      );
      final data = response.data;
      final poll = data is Map ? data[key] : null;
      if (poll is! Map<String, dynamic> || poll['options'] is! List) {
        throw const PatientApiException(PatientApiFailure.failed);
      }
      return PollModelResponse.fromJson(poll);
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  @override
  Future<PollModelResponse> vote(
    int pollId,
    int optionId, {
    required bool voted,
  }) => _send('$pollId/vote', {'option_id': optionId, 'voted': voted}, 'data');

  @override
  Future<PollModelResponse> addOption(int pollId, String text) =>
      _send('$pollId/options', {'option_text': text}, 'poll');
}
