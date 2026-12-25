import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_patient_api/patient_api_exception.dart';

/// What deleting the account removes and what stays in the registry.
class AccountDeletionPreview {
  const AccountDeletionPreview({
    this.removed = const {},
    this.kept = const {},
    this.needsPassword = false,
    this.appleSignIn = false,
  });

  factory AccountDeletionPreview.fromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map || data['needs_password'] is! bool) {
      throw const PatientApiException(PatientApiFailure.failed);
    }
    return AccountDeletionPreview(
      removed: _counts(data['removed']),
      kept: _counts(data['kept']),
      needsPassword: data['needs_password'] == true,
      appleSignIn: data['apple_sign_in'] == true,
    );
  }

  /// Counts by the server's key, e.g. `posts`.
  final Map<String, int> removed;
  final Map<String, int> kept;

  /// False for accounts that sign in with Google or Apple.
  final bool needsPassword;

  /// Apple is told that the account is gone, with a fresh Apple code.
  final bool appleSignIn;

  static Map<String, int> _counts(dynamic raw) => {
    if (raw is Map)
      for (final entry in raw.entries)
        '${entry.key}': int.tryParse('${entry.value}') ?? 0,
  };
}

/// A one-time Apple code and the app or site it was given to.
class AppleCode {
  const AppleCode({required this.code, required this.clientId});

  final String code;
  final String clientId;
}

/// Deleting the signed-in account (v4 only). Throws [PatientApiException].
abstract class AccountDeletionApi {
  Future<AccountDeletionPreview> preview();

  /// Deletes at once; every token of the account is dead afterwards.
  /// [handoverTo] is the doctor who gets the account's cases.
  Future<void> delete({String? password, AppleCode? apple, String? handoverTo});
}

class DioAccountDeletionApi implements AccountDeletionApi {
  DioAccountDeletionApi(this._dioFactory);

  final DioFactory _dioFactory;

  static String get _base => '${ApiEndPoint.baseUrl}/api/v4/account';

  Future<dynamic> _send(String method, String path, {Object? body}) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '$_base$path',
        data: body,
        options: Options(method: method),
      );
      return response.data;
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  @override
  Future<AccountDeletionPreview> preview() async =>
      AccountDeletionPreview.fromResponse(await _send('GET', '/deletion'));

  @override
  Future<void> delete({
    String? password,
    AppleCode? apple,
    String? handoverTo,
  }) => _send(
    'POST',
    '/delete',
    body: {
      'confirm': true,
      'password': ?password,
      'apple_authorization_code': ?apple?.code,
      'apple_client_id': ?apple?.clientId,
      'handover_to': ?handoverTo,
    },
  );
}
