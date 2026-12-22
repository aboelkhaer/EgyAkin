import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import 'doctor_invite.dart';

/// Inviting colleagues to EGYAKIN. Throws [PatientApiException]; a server
/// from before v4.1 answers `notFound`.
abstract class DoctorInviteApi {
  Future<DoctorInvite> mine();

  /// Who sent the link. Needs no sign-in.
  Future<DoctorInviter> inviter(String token);

  /// Notes that this new account came through the link; answers the server's
  /// words of thanks. `duplicate` when the link is not for this account.
  Future<String> accept(String token);
}

class DioDoctorInviteApi implements DoctorInviteApi {
  DioDoctorInviteApi(this._dioFactory);

  final DioFactory _dioFactory;

  Future<dynamic> _send(String method, String path) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '${ApiEndPoint.baseUrl}/api/v4$path',
        options: Options(method: method),
      );
      return response.data;
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  static T _found<T extends Object>(T? value) =>
      value ?? (throw const PatientApiException(PatientApiFailure.failed));

  static String _path(String token) =>
      '/doctor-invites/${Uri.encodeComponent(token)}';

  @override
  Future<DoctorInvite> mine() async =>
      _found(DoctorInvite.fromResponse(await _send('GET', '/me/invite')));

  @override
  Future<DoctorInviter> inviter(String token) async =>
      _found(DoctorInviter.fromResponse(await _send('GET', _path(token))));

  @override
  Future<String> accept(String token) async {
    final body = await _send('POST', '${_path(token)}/accept');
    return body is Map ? '${body['message'] ?? ''}'.trim() : '';
  }
}
