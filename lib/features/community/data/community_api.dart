import 'package:dio/dio.dart';

import '../../../exports.dart';
import '../../v4_doctor_profile/data/doctor_profile_models.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import 'community_media_files.dart';

/// The community calls only API v4 has. Throws [PatientApiException].
abstract class CommunityApi {
  /// Doctors by any words of the name or workplace; [query] is two letters
  /// or more.
  Future<List<DoctorCard>> people(String query);

  /// Who the doctor asked or was asked by, then those of the same workplace.
  Future<List<DoctorModelInConsultationModelResponse>> colleagues({
    String? aboutPatientId,
  });

  /// The members of a group who can take it over; [query] may be empty.
  Future<List<DoctorModel>> members(String groupId, {String query = ''});

  /// The doctors who were invited and did not answer; the owner's to see.
  Future<List<DoctorModel>> invited(String groupId);

  Future<void> cancelInvitation(String groupId, String doctorId);

  /// The answer is the server's line for the old owner.
  Future<String?> handOverGroup(String groupId, String doctorId);

  Future<String?> removePostFromGroup(String groupId, String postId);

  /// The comment as it was saved, with `edited_at`. Its files stay as they
  /// are unless [upload] says otherwise.
  Future<CommentModelInCommunity> editComment(
    int commentId,
    String text, {
    CommunityUpload upload = CommunityUpload.none,
  });
}

class DioCommunityApi implements CommunityApi {
  DioCommunityApi(this._dioFactory);

  final DioFactory _dioFactory;

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    ProgressCallback? onSendProgress,
  }) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '${ApiEndPoint.baseUrl}/api/v4$path',
        data: body,
        queryParameters: query,
        options: Options(method: method),
        onSendProgress: onSendProgress,
      );
      return response.data;
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  static String? _message(dynamic body) =>
      body is Map ? body['message']?.toString() : null;

  static List<DoctorModel> _doctors(dynamic page) => [
    if (page is Map && page['data'] is List)
      for (final row in page['data'] as List)
        if (row is Map) DoctorModel.fromJson(Map<String, dynamic>.from(row)),
  ];

  @override
  Future<List<DoctorCard>> people(String query) async =>
      DoctorCard.listFromResponse(
        await _send('GET', '/community/people', query: {'query': query}),
      );

  @override
  Future<List<DoctorModelInConsultationModelResponse>> colleagues({
    String? aboutPatientId,
  }) async => GetConsultationSearchModelResponse.fromJson(
    Map<String, dynamic>.from(
      await _send(
        'GET',
        '/doctors/colleagues',
        query: {'about_patient_id': ?aboutPatientId},
      ),
    ),
  ).data ?? const [];

  @override
  Future<List<DoctorModel>> members(String groupId, {String query = ''}) async {
    if (query.trim().length >= 2) {
      final body = await _send(
        'POST',
        '/groups/$groupId/searchMembers',
        body: {'query': query.trim()},
      );
      return _doctors(body is Map ? body['data'] : null);
    }
    final body = await _send('GET', '/groups/$groupId/members');
    final data = body is Map ? body['data'] : null;
    return _doctors(data is Map ? data['members'] : null);
  }

  @override
  Future<List<DoctorModel>> invited(String groupId) async {
    final body = await _send('GET', '/groups/$groupId/invitations');
    final data = body is Map ? body['data'] : null;
    return _doctors(data is Map ? data['invitations'] : null);
  }

  @override
  Future<void> cancelInvitation(String groupId, String doctorId) => _send(
    'POST',
    '/groups/$groupId/removeMember',
    body: {'doctor_id': doctorId},
  );

  @override
  Future<String?> handOverGroup(String groupId, String doctorId) async =>
      _message(
        await _send(
          'PUT',
          '/groups/$groupId/owner',
          body: {'doctor_id': doctorId},
        ),
      );

  @override
  Future<String?> removePostFromGroup(String groupId, String postId) async =>
      _message(await _send('DELETE', '/groups/$groupId/posts/$postId'));

  @override
  Future<CommentModelInCommunity> editComment(
    int commentId,
    String text, {
    CommunityUpload upload = CommunityUpload.none,
  }) async {
    // Words may only go away beside a voice note, which the plain edit does
    // not know.
    final form = upload.isEmpty && text.isNotEmpty ? null : FormData();
    if (form != null) {
      form.fields.add(MapEntry('comment', text));
      upload.addTo(form);
    }
    final body = await _send(
      form == null ? 'PUT' : 'POST',
      '/feed/comments/$commentId',
      body: form ?? {'comment': text},
      onSendProgress: upload.onProgress,
    );
    final data = body is Map ? body['data'] : null;
    if (data is! Map) throw const PatientApiException(PatientApiFailure.failed);
    return CommentModelInCommunity.fromJson(Map<String, dynamic>.from(data));
  }
}
