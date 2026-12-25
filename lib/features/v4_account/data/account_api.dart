import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_patient_api/patient_api_exception.dart';

/// One thing that gives points, in the app's language.
class PointsRule {
  const PointsRule({required this.key, required this.points, this.text = ''});

  final String key;
  final int points;
  final String text;
}

class PointsBadge {
  const PointsBadge({
    required this.name,
    this.description,
    this.image,
    this.score = 0,
  });

  final String name;
  final String? description;
  final String? image;
  final int score;
}

class PointsGuide {
  const PointsGuide({this.rules = const [], this.badges = const []});

  final List<PointsRule> rules;
  final List<PointsBadge> badges;
}

/// The words other doctors use in their profiles.
enum ProfileWords { specialty, job, workingplace }

/// The signed-in account's own steps that only API v4 has. Throws
/// [PatientApiException].
abstract class AccountApi {
  /// The sign-in e-mail, and whether changing it asks for the password; an
  /// account made with Google or Apple has none.
  Future<({String email, bool needsPassword})> email();

  /// Sends a code to the new address. The answer is the server's line.
  Future<String?> requestEmailChange(String email, {String? password});

  Future<String?> confirmEmailChange(String email, String code);

  Future<String?> removePhoto();

  Future<List<String>> suggestions(ProfileWords field, String query);

  Future<PointsGuide> pointsGuide();

  /// Agreement name to the version that was agreed to.
  Future<Map<String, int>> agreements();

  Future<void> agree(String agreement, int version);
}

class DioAccountApi implements AccountApi {
  DioAccountApi(this._dioFactory);

  final DioFactory _dioFactory;

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
  }) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '${ApiEndPoint.baseUrl}/api/v4$path',
        data: body,
        queryParameters: query,
        options: Options(method: method),
      );
      return response.data;
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  static String? _message(dynamic body) =>
      body is Map ? body['message']?.toString() : null;

  static dynamic _data(dynamic body) => body is Map ? body['data'] : null;

  static int _int(dynamic v) => v is num ? v.round() : int.tryParse('$v') ?? 0;

  static String? _text(dynamic v) {
    final text = v?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }

  @override
  Future<({String email, bool needsPassword})> email() async {
    final data = _data(await _send('GET', '/me/email'));
    return (
      email: data is Map ? _text(data['email']) ?? '' : '',
      needsPassword: data is! Map || data['needs_password'] != false,
    );
  }

  @override
  Future<String?> requestEmailChange(String email, {String? password}) async =>
      _message(
        await _send(
          'POST',
          '/me/email',
          body: {'email': email, 'password': ?password},
        ),
      );

  @override
  Future<String?> confirmEmailChange(String email, String code) async =>
      _message(
        await _send(
          'POST',
          '/me/email/confirm',
          body: {'email': email, 'code': code},
        ),
      );

  @override
  Future<String?> removePhoto() async =>
      _message(await _send('DELETE', '/me/photo'));

  @override
  Future<List<String>> suggestions(ProfileWords field, String query) async {
    final data = _data(
      await _send(
        'GET',
        '/profile-suggestions/${field.name}',
        query: {'query': query},
      ),
    );
    return [
      if (data is List)
        for (final word in data) ?_text(word),
    ];
  }

  @override
  Future<PointsGuide> pointsGuide() async {
    final data = _data(await _send('GET', '/points-guide'));
    if (data is! Map) return const PointsGuide();
    final rules = data['rules'];
    final badges = data['badges'];
    return PointsGuide(
      rules: [
        if (rules is List)
          for (final rule in rules)
            if (rule is Map)
              PointsRule(
                key: '${rule['key']}',
                points: _int(rule['points']),
                text: _text(rule['text']) ?? '',
              ),
      ],
      badges: [
        if (badges is List)
          for (final badge in badges)
            if (badge is Map && _text(badge['name']) != null)
              PointsBadge(
                name: _text(badge['name'])!,
                description: _text(badge['description']),
                image: _text(badge['image']),
                score: _int(badge['score']),
              ),
      ],
    );
  }

  @override
  Future<Map<String, int>> agreements() async {
    final data = _data(await _send('GET', '/me/agreements'));
    return {
      if (data is Map)
        for (final e in data.entries) '${e.key}': _int(e.value),
    };
  }

  @override
  Future<void> agree(String agreement, int version) => _send(
    'PUT',
    '/me/agreements',
    body: {'agreement': agreement, 'version': version},
  );
}
