import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_patient_api/patient_api_exception.dart';

/// The invitation of a consultation, as its link shows it before sign-in.
class ConsultationInvitation {
  const ConsultationInvitation({
    required this.open,
    this.message,
    this.inviterName,
    this.inviterPlace,
    this.email,
  });

  /// It can still be used; otherwise [message] says why not.
  final bool open;
  final String? message;
  final String? inviterName;
  final String? inviterPlace;

  /// The address it was sent to, only while it can be used.
  final String? email;

  static ConsultationInvitation? fromResponse(Object? body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map) return null;
    final inviter = data['inviter'];
    return ConsultationInvitation(
      open: data['state'] == 'open',
      message: _text(data['message']),
      inviterName: inviter is Map ? _text(inviter['name']) : null,
      inviterPlace: inviter is Map ? _text(inviter['workingplace']) : null,
      email: _text(data['email']),
    );
  }

  static String? _text(Object? value) {
    final text = '${value ?? ''}'.trim();
    return text.isEmpty ? null : text;
  }
}

/// Throws [PatientApiException]; its message is the server's own reason.
abstract class ConsultationInviteApi {
  /// Who invites and whether the link still works. Needs no sign-in.
  Future<ConsultationInvitation> invitation(String token);

  /// Joins with the signed-in account; answers the consultation's id.
  Future<int> accept(String token);
}

class DioConsultationInviteApi implements ConsultationInviteApi {
  DioConsultationInviteApi(this._dioFactory);

  final DioFactory _dioFactory;

  Future<dynamic> _send(String method, String token, [String after = '']) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '${ApiEndPoint.baseUrl}/api/v4/consultation-invites/'
        '${Uri.encodeComponent(token)}$after',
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
  Future<ConsultationInvitation> invitation(String token) async =>
      _found(ConsultationInvitation.fromResponse(await _send('GET', token)));

  @override
  Future<int> accept(String token) async {
    final body = await _send('POST', token, '/accept');
    final data = body is Map ? body['data'] : null;
    return _found(
      data is Map ? int.tryParse('${data['consultation_id']}') : null,
    );
  }
}
