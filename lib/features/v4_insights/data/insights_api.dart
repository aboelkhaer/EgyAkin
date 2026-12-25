import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_completeness/domain/completeness.dart';
import '../../v4_patient_api/patient_api_exception.dart';

/// Why the doctor dismissed an insight (P4-L6; `rule_looks_wrong` goes to
/// the clinical reviewer's "Reported by doctors" queue, G17).
enum InsightDismissReason {
  notRelevant('not_relevant', 'Not relevant for this patient'),
  alreadyDone('already_done', 'Already done'),
  ruleLooksWrong('rule_looks_wrong', 'The rule looks wrong'),
  other('other', 'Other');

  const InsightDismissReason(this.value, this.label);

  /// The label of the reason the server sent; "Other" for one not known.
  static String labelOf(String? value) =>
      values.firstWhere((r) => r.value == value, orElse: () => other).label;

  final String value;

  /// Translation key.
  final String label;
}

/// Medicines typed by hand and not linked to the medicines list, so the
/// medicine rules cannot read them. A count only, never the names.
class UnlinkedMedicinesNotice {
  const UnlinkedMedicinesNotice({this.count, this.message});

  static const code = 'medicines_not_linked';

  final int? count;

  /// The server's sentence, already in the user's language.
  final String? message;

  /// The notice in the response's `notices`; null when the field is absent,
  /// has another shape or says nothing to show.
  static UnlinkedMedicinesNotice? fromNotices(dynamic raw) {
    if (raw is! List) return null;
    for (final n in raw) {
      if (n is! Map || n['code'] != code) continue;
      final count = int.tryParse('${n['count']}');
      final text = n['message'];
      final message = text is String && text.trim().isNotEmpty
          ? text.trim()
          : null;
      if (count == null ? message == null : count <= 0) continue;
      return UnlinkedMedicinesNotice(count: count, message: message);
    }
    return null;
  }
}

/// Open insights and the panel's footer line.
class InsightList {
  const InsightList({
    this.items = const [],
    this.footer,
    this.unlinkedMedicines,
  });

  final List<ReviewWarning> items;
  final UnlinkedMedicinesNotice? unlinkedMedicines;

  /// "EgyAkin suggests; the doctor decides." (localized by the server).
  final String? footer;

  static InsightList fromResponse(dynamic body) {
    final map = body is Map ? body : const {};
    final data = map['data'];
    final list = data is List
        ? data
        : data is Map && data['items'] is List
        ? data['items'] as List
        : const [];
    final footer =
        map['footer']?.toString() ??
        (data is Map ? data['footer']?.toString() : null);
    return InsightList(
      items: list
          .map(ReviewWarning.fromJson)
          .whereType<ReviewWarning>()
          .toList(),
      footer: footer == null || footer.trim().isEmpty ? null : footer.trim(),
      unlinkedMedicines: UnlinkedMedicinesNotice.fromNotices(map['notices']),
    );
  }
}

/// Insights (Phase 4 task 30). Throws [PatientApiException].
abstract class InsightsApi {
  Future<InsightList> insights(
    String patientId, {
    String? episodeId,
    String? sectionId,
  });

  Future<void> dismiss(
    String patientId,
    String rule,
    InsightDismissReason reason, {
    String? note,
    String? episodeId,
  });

  /// Brings a dismissed alert back, whoever dismissed it.
  Future<void> restore(String patientId, String rule, {String? episodeId});
}

class DioInsightsApi implements InsightsApi {
  DioInsightsApi(this._dioFactory);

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
  Future<InsightList> insights(
    String patientId, {
    String? episodeId,
    String? sectionId,
  }) async => InsightList.fromResponse(
    await _send(
      'GET',
      '/patients/$patientId/insights',
      query: {'episode': ?episodeId, 'section': ?sectionId},
    ),
  );

  @override
  Future<void> dismiss(
    String patientId,
    String rule,
    InsightDismissReason reason, {
    String? note,
    String? episodeId,
  }) async => _send(
    'POST',
    '/patients/$patientId/insights/${Uri.encodeComponent(rule)}/dismiss',
    body: {
      'reason': reason.value,
      'note': ?(note == null || note.trim().isEmpty ? null : note.trim()),
      'episode_id': ?episodeId,
    },
  );

  @override
  Future<void> restore(
    String patientId,
    String rule, {
    String? episodeId,
  }) async => _send(
    'DELETE',
    '/patients/$patientId/insights/${Uri.encodeComponent(rule)}/dismiss',
    query: {'episode_id': ?episodeId},
  );
}
