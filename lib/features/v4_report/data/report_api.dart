import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../domain/patient_report.dart';
import '../domain/report_document.dart';

/// The v4 report of one patient (Phase 4 task 26). Throws
/// [PatientApiException].
abstract class ReportApi {
  Future<PatientReport> report(
    String patientId, {
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
  });

  /// Saves the doctor's note; returns the saved text and time.
  Future<(String?, DateTime?)> saveNote(
    String patientId,
    String note, {
    String? episodeId,
  });

  /// A new expiring link (owner only).
  Future<ReportShare> share(
    String patientId, {
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
  });

  /// Emails the link to [to] (owner only); returns when it expires.
  Future<DateTime?> email(
    String patientId,
    String to, {
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
  });
}

class DioReportApi implements ReportApi {
  DioReportApi(this._dioFactory);

  final DioFactory _dioFactory;

  static String get _base => '${ApiEndPoint.baseUrl}/api/v4';

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
  }) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '$_base$path',
        queryParameters: query,
        data: body,
        options: Options(method: method),
      );
      return response.data;
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  @override
  Future<PatientReport> report(
    String patientId, {
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
  }) async => PatientReport.fromResponse(
    await _send(
      'GET',
      '/patients/$patientId/report',
      query: {'episode': ?episodeId, 'scope': ?scope?.wire, 'lang': ?lang?.wire},
    ),
  );

  @override
  Future<(String?, DateTime?)> saveNote(
    String patientId,
    String note, {
    String? episodeId,
  }) async {
    final body = await _send(
      'POST',
      '/patients/$patientId/report-note',
      body: {'note': note, 'episode_id': ?episodeId},
    );
    final data = body is Map ? body['data'] : null;
    final saved = data is Map ? data['note'] : null;
    if (saved is Map) {
      final text = '${saved['text'] ?? ''}'.trim();
      return (
        text.isEmpty ? null : text,
        DateTime.tryParse('${saved['updated_at'] ?? ''}'),
      );
    }
    final trimmed = note.trim();
    return (trimmed.isEmpty ? null : trimmed, DateTime.now());
  }

  @override
  Future<ReportShare> share(
    String patientId, {
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
  }) async => ReportShare.fromResponse(
    await _send(
      'POST',
      '/patients/$patientId/report/share',
      body: {'episode_id': ?episodeId, 'scope': ?scope?.wire, 'lang': ?lang?.wire},
    ),
  );

  @override
  Future<DateTime?> email(
    String patientId,
    String to, {
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
  }) async => reportEmailExpiry(
    await _send(
      'POST',
      '/patients/$patientId/report/email',
      body: {
        'to': to.trim(),
        'episode_id': ?episodeId,
        'scope': ?scope?.wire,
        'lang': ?lang?.wire,
      },
    ),
  );
}
