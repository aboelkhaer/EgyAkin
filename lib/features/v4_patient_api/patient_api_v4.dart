import 'dart:async';
import 'dart:io' show File;

import 'package:dio/dio.dart';

import '../../app/constants/api_end_point.dart';
import '../../app/services/dio_factory.dart';
import '../../app/shared/functions/clean_old_temp_files.dart';
import '../../app/utilities/local_files.dart';
import '../v4_completeness/domain/completeness.dart';
import '../v4_events/domain/event_record.dart';
import '../v4_form/domain/form_models.dart';
import '../v4_form/domain/patient_calculations.dart';
import '../v4_patient_file/domain/patient_overview.dart';
import '../v4_patient_file/domain/patient_summary.dart' show PatientFileItem;
import 'patient_api_exception.dart';
import 'patient_api_models.dart';
import 'send_ids.dart';

/// The v4 patient API (P2-L1 contract). Every call throws
/// [PatientApiException] on failure. Identity never goes in a URL: the
/// national ID travels in request bodies only.
class PatientApiV4 {
  PatientApiV4(this._dioFactory);

  final DioFactory _dioFactory;
  final _ids = SendIds();

  /// Adds something: trying again after a lost answer does not add it twice.
  Future<dynamic> _add(String path, Map<String, dynamic> body) => _ids.send(
    path,
    body,
    (id) => _send('POST', path, body: {...body, 'client_id': id}),
  );

  static String get _base => '${ApiEndPoint.baseUrl}/api/v4';

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
    void Function(int? status)? onStatus,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '$_base$path',
        queryParameters: query,
        data: body,
        options: Options(method: method),
        onSendProgress: onSendProgress,
      );
      onStatus?.call(response.statusCode);
      return response.data;
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  Map<String, dynamic> _q(Map<String, Object?> q) => {
    for (final e in q.entries)
      if (e.value != null && '${e.value}'.isNotEmpty) e.key: _nested(e.value),
  };

  /// A list inside a map (the filter sheet) by index, `sheet[26][0]=…`: the
  /// address would repeat one name, and the server keeps only its last.
  static Object? _nested(Object? value, [bool inside = false]) =>
      switch (value) {
        final Map<dynamic, dynamic> map => <String, Object?>{
          for (final e in map.entries) '${e.key}': _nested(e.value, true),
        },
        final List<dynamic> list when inside => <String, Object?>{
          for (final (i, item) in list.indexed) '$i': _nested(item, true),
        },
        _ => value,
      };

  // Patients

  Future<PatientListPage> patients({
    int page = 1,
    Map<String, Object?> filters = const {},
  }) async => PatientListPage.fromResponse(
    await _send('GET', '/patients', query: _q({'page': page, ...filters})),
  );

  /// `{type, value, country}`.
  Future<LookupResult> lookup({
    required String type,
    required String value,
    String country = 'EG',
  }) async => LookupResult.fromResponse(
    await _send(
      'POST',
      '/patients/lookup',
      body: {'type': type, 'value': value, 'country': country},
    ),
  );

  /// 409 → [PatientApiFailure.duplicate] with the existing file's card.
  /// `existed`: 200 instead of 201, an earlier try with the same `client_id`
  /// already made this file and nothing in [body] was saved.
  Future<({PatientOverview file, bool existed})> create(
    Map<String, dynamic> body,
  ) async {
    int? status;
    final data = await _send(
      'POST',
      '/patients',
      body: body,
      onStatus: (s) => status = s,
    );
    return (file: PatientOverview.fromResponse(data), existed: status == 200);
  }

  /// Soft delete; the owner or an admin (403 otherwise).
  Future<void> deletePatient(String patientId) =>
      _send('DELETE', '/patients/$patientId');

  Future<PatientOverview> overview(String patientId) async =>
      PatientOverview.fromResponse(await _send('GET', '/patients/$patientId'));

  /// One report on a "files" question; the stored file as listed under
  /// Reports & files.
  Future<PatientFileItem?> addFile(
    String patientId,
    File file, {
    required String questionId,
    String? episodeId,
    void Function(int sent, int total)? onProgress,
  }) async {
    final path = '/patients/$patientId/files';
    final answer = await _ids.send(
      path,
      [questionId, episodeId, file.path, await LocalFiles.length(file)],
      (id) async => _send(
        'POST',
        path,
        body: FormData.fromMap({
          'question_id': questionId,
          'episode_id': ?episodeId,
          'client_id': id,
          'file': await LocalFiles.toMultipart(file),
        }),
        onSendProgress: onProgress,
      ),
    );
    return PatientFileItem.fromJson(answer is Map ? answer['data'] : null);
  }

  /// The doctor of the case or an admin (403 otherwise); the file is deleted.
  Future<void> removeFile(
    String patientId,
    String reference, {
    required String questionId,
    String? episodeId,
  }) => _send(
    'DELETE',
    '/patients/$patientId/files',
    body: {
      'question_id': questionId,
      'episode_id': ?episodeId,
      'reference': reference,
    },
  );

  Future<List<JourneyItem>> journey(String patientId) async =>
      JourneyItem.listFromResponse(
        await _send('GET', '/patients/$patientId/journey'),
      );

  Future<CompletenessReport> completeness(
    String patientId, {
    String? episodeId,
  }) async => CompletenessReport.fromResponse(
    await _send(
      'GET',
      '/patients/$patientId/completeness',
      query: _q({'episode': episodeId}),
    ),
  );

  Future<CompletenessReport> review(
    String patientId, {
    String? episodeId,
  }) async => CompletenessReport.fromResponse(
    await _send(
      'GET',
      '/patients/$patientId/review',
      query: _q({'episode': episodeId}),
    ),
  );

  /// Every active calculation for the patient or [episodeId] (P4-L4),
  /// formulas waiting for medical review left out.
  Future<List<PatientCalculation>> calculations(
    String patientId, {
    String? episodeId,
  }) async => PatientCalculation.listFromResponse(
    await _send(
      'GET',
      '/patients/$patientId/calculations',
      query: _q({'episode': episodeId}),
    ),
  );

  /// The built form of one episode (sections, questions, conditions,
  /// answers). Patient-level sections come with every episode's form.
  Future<PatientForm> form(String patientId, {String? episodeId}) async =>
      PatientForm.fromResponse(
        await _send(
          'GET',
          '/patients/$patientId/form',
          query: _q({'episode': episodeId}),
        ),
      );

  // Episodes

  /// Batch save. Each item: `{question_id, episode_id?, value?, other?,
  /// state?}`; `episode_id` null for patient-level questions.
  Future<AnswersSaveResult> saveAnswers(
    String patientId,
    List<Map<String, dynamic>> answers, {
    Map<String, dynamic> extra = const {},
  }) async => AnswersSaveResult.fromResponse(
    await _send(
      'PUT',
      '/patients/$patientId/answers',
      body: {'answers': answers, ...extra},
    ),
  );

  // Event records (repeating sections, P3-L2)

  Future<List<EventRecord>> instances(
    String patientId,
    String episodeId,
    String sectionId,
  ) async => EventRecord.listFromResponse(
    await _send(
      'GET',
      '/patients/$patientId/episodes/$episodeId/instances',
      query: {'section': sectionId},
    ),
  );

  Future<EventRecord?> addInstance(
    String patientId,
    String episodeId,
    String sectionId,
    DateTime occurredAt,
  ) async => EventRecord.fromResponse(
    await _add('/patients/$patientId/episodes/$episodeId/instances', {
      'section_id': sectionId,
      'occurred_at': _day(occurredAt),
    }),
  );

  Future<void> updateInstance(
    String patientId,
    String instanceId,
    DateTime occurredAt,
  ) => _send(
    'PUT',
    '/patients/$patientId/instances/$instanceId',
    body: {'occurred_at': _day(occurredAt)},
  );

  Future<void> deleteInstance(String patientId, String instanceId) =>
      _send('DELETE', '/patients/$patientId/instances/$instanceId');

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  Future<PatientEpisode?> addClassification(
    String patientId,
    Map<String, dynamic> body,
  ) async => episodeFromResponse(
    await _send('POST', '/patients/$patientId/classifications', body: body),
  );

  /// End, change stage, or `status=removed` (added by mistake).
  Future<PatientEpisode?> updateClassification(
    String patientId,
    String episodeId,
    Map<String, dynamic> body,
  ) async => episodeFromResponse(
    await _send(
      'PATCH',
      '/patients/$patientId/classifications/$episodeId',
      body: body,
    ),
  );

  Future<PatientEpisode?> submitEpisode(
    String patientId,
    String episodeId,
  ) async => episodeFromResponse(
    await _send('POST', '/patients/$patientId/episodes/$episodeId/submit'),
  );

  /// Asks the administrator to open a submitted episode again.
  Future<PatientEpisode?> requestReopen(
    String patientId,
    String episodeId,
    String reason,
  ) async => episodeFromResponse(
    await _send(
      'POST',
      '/patients/$patientId/episodes/$episodeId/reopen-request',
      body: {'reason': reason},
    ),
  );

  // Labs

  Future<List<Observation>> observations(
    String patientId, {
    String? questionId,
    String? episodeId,
  }) async => Observation.listFromResponse(
    await _send(
      'GET',
      '/patients/$patientId/observations',
      query: _q({'question_id': questionId, 'episode': episodeId}),
    ),
  );

  Future<Observation?> addObservation(
    String patientId,
    Map<String, dynamic> body,
  ) async => Observation.fromResponse(
    await _add('/patients/$patientId/observations', body),
  );

  /// Every reading of one day (a lab sheet, a dialysis session): all are
  /// saved, or none. A refusal names each by its place, `readings.2`.
  Future<List<Observation>> addDayObservations(
    String patientId,
    Map<String, dynamic> body,
  ) async => Observation.listFromResponse(
    await _add('/patients/$patientId/observations/day', body),
  );

  Future<Observation?> updateObservation(
    String patientId,
    String observationId,
    Map<String, dynamic> body,
  ) async => Observation.fromResponse(
    await _send(
      'PATCH',
      '/patients/$patientId/observations/$observationId',
      body: body,
    ),
  );

  Future<void> deleteObservation(String patientId, String observationId) =>
      _send('DELETE', '/patients/$patientId/observations/$observationId');

  // Care team, consent

  Future<List<CareMember>> addContributor(
    String patientId,
    String userId,
  ) async => careTeamFromResponse(
    await _send('POST', '/patients/$patientId/contributors/$userId'),
  );

  Future<List<CareMember>> removeContributor(
    String patientId,
    String userId,
  ) async => careTeamFromResponse(
    await _send('DELETE', '/patients/$patientId/contributors/$userId'),
  );

  Future<ConsentRecord?> recordConsent(
    String patientId,
    Map<String, dynamic> body,
  ) async => ConsentRecord.fromResponse(
    await _send('POST', '/patients/$patientId/consent', body: body),
  );

  // Lists

  /// `GET v4/identifier-types` (admin data; app falls back to
  /// [IdentifierType.fallback]).
  Future<List<IdentifierType>> identifierTypes() async =>
      IdentifierType.listFromResponse(await _send('GET', '/identifier-types'));

  /// The options of each select question of one section, by question id
  /// (`GET questions/{section}`, the same list the old add patient showed).
  Future<Map<String, List<String>>> sectionOptions(String sectionId) async {
    final body = await _send('GET', '/questions/$sectionId');
    final rows = body is Map ? body['data'] : null;
    if (rows is! List) return const {};
    return {
      for (final row in rows)
        if (row is Map && row['type'] == 'select' && row['values'] is List)
          '${row['id']}': [
            for (final v in row['values'] as List)
              if (v != null && '$v'.trim().isNotEmpty) '$v',
          ],
    };
  }

  /// Uploads the signed consent photo (`method=written`).
  Future<ConsentRecord?> uploadConsent(
    String patientId, {
    required Map<String, dynamic> fields,
    required String filePath,
  }) async {
    final photo = File(filePath);
    final saved = await _send(
      'POST',
      '/patients/$patientId/consent',
      body: FormData.fromMap({
        ...fields,
        'file': await LocalFiles.toMultipart(photo),
      }),
    );
    unawaited(deleteTempCopies([photo]));
    return ConsentRecord.fromResponse(saved);
  }

  /// The printable consent form (AR + EN), opened in the system viewer.
  static String get consentFormUrl => '$_base/consent-form.pdf';

  Future<List<ClassificationNode>> classifications() async =>
      ClassificationNode.listFromResponse(
        await _send('GET', '/classifications'),
      );

  Future<List<Center>> centers({String? search}) async =>
      Center.listFromResponse(
        await _send('GET', '/centers', query: _q({'search': search})),
      );

  Future<Center?> requestCenter({
    required String name,
    String? governorate,
    String? city,
  }) async => Center.fromResponse(
    await _send(
      'POST',
      '/centers',
      body: _q({'name': name, 'governorate': governorate, 'city': city}),
    ),
  );

  Future<MyCenters> myCenters() async =>
      MyCenters.fromResponse(await _send('GET', '/me/centers'));

  Future<MyCenters> setMainCenter(String centerId) async =>
      MyCenters.fromResponse(
        await _send('PUT', '/me/center', body: {'center_id': centerId}),
      );

  /// Public: called before sign-in from the sign-up screen.
  Future<CenterInvite> centerInvite(String token) async =>
      CenterInvite.fromResponse(
        token,
        await _send('GET', '/center-invites/${Uri.encodeComponent(token)}'),
      );

  /// A signed-in doctor joins the invite's center. P2-L6 answers with the
  /// me/centers shape (main_center, centers); `center` is still read first.
  Future<Center?> acceptCenterInvite(String token) async {
    final body = await _send(
      'POST',
      '/center-invites/${Uri.encodeComponent(token)}/accept',
    );
    final data = body is Map ? body['data'] : null;
    if (data is! Map) return null;
    return Center.fromJson(data['center']) ??
        Center.fromJson(data['main_center']);
  }

  // Studies

  Future<List<Study>> studies() async =>
      Study.listFromResponse(await _send('GET', '/studies'));

  Future<Study?> createStudy({
    required String name,
    required String type,
    String? supervisorName,
  }) async => Study.fromResponse(
    await _send(
      'POST',
      '/studies',
      body: _q({'name': name, 'type': type, 'supervisor_name': supervisorName}),
    ),
  );

  Future<Study?> tagStudy(String studyId, String patientId) async =>
      Study.fromResponse(
        await _send(
          'POST',
          '/studies/$studyId/patients',
          body: {'patient_id': patientId},
        ),
      );

  // Data assistant

  Future<AssistantStatus> assistantStatus() async =>
      AssistantStatus.fromResponse(await _send('GET', '/me/assistant'));

  Future<AssistantStatus> setSupervisor(String doctorId) async =>
      AssistantStatus.fromResponse(
        await _send('PUT', '/me/assistant', body: {'supervisor_id': doctorId}),
      );

  Future<List<SupervisorDoctor>> searchSupervisors(String search) async =>
      SupervisorDoctor.listFromResponse(
        await _send(
          'GET',
          '/me/assistant/supervisors',
          query: _q({'search': search}),
        ),
      );

  Future<List<DictionaryItem>> dictionaryItems(
    String key, {
    String? search,
    String? parent,
  }) async => DictionaryItem.listFromResponse(
    await _send(
      'GET',
      '/dictionaries/$key/items',
      query: _q({'search': search, 'parent': parent}),
    ),
  );
}
