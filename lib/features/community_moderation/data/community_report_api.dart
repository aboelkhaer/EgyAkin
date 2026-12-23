import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_patient_api/patient_api_exception.dart';

/// What can be reported. A reply is a comment; [doctor] is the profile, by
/// the doctor's own id.
enum ReportItemType {
  post('post'),
  comment('comment'),
  chatMessage('chat_message'),
  doctor('doctor');

  const ReportItemType(this.wire);

  /// The server's word.
  final String wire;
}

/// One reason from the server's list, already in the doctor's language.
class ReportReason {
  const ReportReason({
    required this.key,
    required this.label,
    this.noteRequired = false,
  });

  final String key;
  final String label;
  final bool noteRequired;

  static List<ReportReason> listFromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! List) return const [];
    return [
      for (final row in data)
        if (row is Map && row['key'] != null)
          ReportReason(
            key: '${row['key']}',
            label: '${row['label'] ?? row['key']}',
            noteRequired: row['note_required'] == true,
          ),
    ];
  }
}

/// Reports of posts, comments, chat messages and doctors (v4 only). Throws
/// [PatientApiException].
abstract class CommunityReportApi {
  static const int noteMaxLength = 1000;

  /// The reasons in the order to show them.
  Future<List<ReportReason>> reasons();

  /// Sends one report and returns the server's message. Reporting the same
  /// item again is not an error: the first report is kept.
  Future<String?> report({
    required ReportItemType type,
    required int id,
    required String reason,
    String? note,
  });
}

class DioCommunityReportApi implements CommunityReportApi {
  DioCommunityReportApi(this._dioFactory);

  final DioFactory _dioFactory;

  static String get _base => '${ApiEndPoint.baseUrl}/api/v4/community';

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
  Future<List<ReportReason>> reasons() async =>
      ReportReason.listFromResponse(await _send('GET', '/report-reasons'));

  @override
  Future<String?> report({
    required ReportItemType type,
    required int id,
    required String reason,
    String? note,
  }) async {
    final text = note?.trim() ?? '';
    final body = await _send(
      'POST',
      '/reports',
      body: {
        'type': type.wire,
        'id': id,
        'reason': reason,
        if (text.isNotEmpty) 'note': text,
      },
    );
    return body is Map ? body['message']?.toString() : null;
  }
}
