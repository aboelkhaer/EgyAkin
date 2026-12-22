import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import 'challenge_models.dart';

/// The weekly challenge and its leaderboard. Throws [PatientApiException].
abstract class ChallengeApi {
  /// Null in a week with no challenge.
  Future<Challenge?> current();

  /// Opens the questions and starts the server's clock; again changes
  /// nothing.
  Future<Challenge> start(int id);

  /// Sends my only attempt: question id → place of the chosen option. A
  /// question left out counts as wrong.
  Future<Challenge> answer(int id, Map<int, int> answers);

  Future<Leaderboard> leaderboard(LeaderboardPeriod period);
}

/// Reasons the server gives with a refusal, after which the challenge on
/// screen is out of date.
extension ChallengeRefusal on PatientApiException {
  bool get challengeChanged => const {
    'challenge_closed',
    'not_started',
    'already_answered',
  }.contains(code);
}

class DioChallengeApi implements ChallengeApi {
  DioChallengeApi(this._dioFactory);

  final DioFactory _dioFactory;

  static String get _base => '${ApiEndPoint.baseUrl}/api/v4';

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, Object?>? query,
  }) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '$_base$path',
        data: body,
        queryParameters: query,
        options: Options(method: method),
      );
      return response.data;
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  static T _found<T extends Object>(T? value) =>
      value ?? (throw const PatientApiException(PatientApiFailure.failed));

  @override
  Future<Challenge?> current() async =>
      Challenge.fromResponse(await _send('GET', '/challenges/current'));

  @override
  Future<Challenge> start(int id) async => _found(
    Challenge.fromResponse(await _send('POST', '/challenges/$id/start')),
  );

  @override
  Future<Challenge> answer(int id, Map<int, int> answers) async => _found(
    Challenge.fromResponse(
      await _send(
        'POST',
        '/challenges/$id/attempt',
        body: {
          'answers': {for (final e in answers.entries) '${e.key}': e.value},
        },
      ),
    ),
  );

  @override
  Future<Leaderboard> leaderboard(LeaderboardPeriod period) async => _found(
    Leaderboard.fromResponse(
      await _send('GET', '/leaderboard', query: {'period': period.name}),
    ),
  );
}
