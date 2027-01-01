import 'dart:io';

import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../../app/utilities/local_files.dart';
import '../../v4_ai/data/ai_api.dart' show AiRefusal;
import '../../v4_patient_api/patient_api_exception.dart';
import '../../v4_patient_api/send_ids.dart';
import '../domain/ai_draft.dart';

/// What the doctor gives the AI: text, a recording and/or files.
class AiDraftInput {
  const AiDraftInput({
    this.text,
    this.audio,
    this.files = const [],
    this.guided = false,
    this.episodeId,
    this.sectionIds = const [],
    this.language,
    this.saveFiles = true,
  });

  final String? text;
  final File? audio;
  final List<File> files;

  /// Recorded with the guided discharge checklist.
  final bool guided;
  final String? episodeId;
  final List<String> sectionIds;
  final String? language;

  /// Keep the photos and PDFs on the patient (Medical Reports).
  final bool saveFiles;

  String get inputType {
    if (guided) return 'guided';
    final kinds = [
      if (text != null && text!.trim().isNotEmpty) 'text',
      if (audio != null) 'audio',
      if (files.isNotEmpty) 'images',
    ];
    return kinds.length == 1 ? kinds.single : 'mixed';
  }
}

/// Whole-case AI entry and guided discharge (Phase 4 task 22). Throws
/// [AiRefusal] when the AI is refused (no credits, today's limit, paused),
/// [PatientApiException] otherwise.
abstract class AiDraftApi {
  /// The doctor's drafts on this patient that wait for a review, whatever
  /// device they were made on, and what the next one takes.
  Future<AiQueue> waiting(String patientId, {String? episodeId});

  Future<AiDraft> create(
    String patientId,
    AiDraftInput input, {
    void Function(int sent, int total)? onSendProgress,
  });

  Future<AiDraft> draft(String patientId, String draftId);

  /// Closes the draft: what was left out can only be entered by hand, unless
  /// [AiDraftDecision.keepRest].
  Future<AiApplyResult> apply(
    String patientId,
    String draftId,
    AiDraftDecision d,
  );

  Future<void> discard(String patientId, String draftId);

  Future<List<GuidedPrompt>> guided(
    String patientId, {
    String? sectionId,
    String? episodeId,
  });
}

class DioAiDraftApi implements AiDraftApi {
  DioAiDraftApi(this._dioFactory);

  final DioFactory _dioFactory;
  final _ids = SendIds();

  static String get _base => '${ApiEndPoint.baseUrl}/api/v4';

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
    void Function(int, int)? onSendProgress,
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
      return response.data;
    } on DioException catch (e) {
      final refusal = AiRefusal.fromBody(e.response?.data);
      if (refusal != null) throw refusal;
      throw PatientApiException.fromDio(e);
    }
  }

  @override
  Future<AiQueue> waiting(String patientId, {String? episodeId}) async =>
      AiQueue.fromResponse(
        await _send(
          'GET',
          '/patients/$patientId/ai-draft',
          query: {'episode_id': ?episodeId},
        ),
      );

  @override
  Future<AiDraft> create(
    String patientId,
    AiDraftInput input, {
    void Function(int sent, int total)? onSendProgress,
  }) async => _ids.send(
    patientId,
    [
      input.inputType,
      input.text?.trim(),
      input.episodeId,
      input.sectionIds,
      input.saveFiles,
      for (final f in [?input.audio, ...input.files])
        [f.path, await LocalFiles.length(f)],
    ],
    (id) => _create(patientId, input, id, onSendProgress),
  );

  Future<AiDraft> _create(
    String patientId,
    AiDraftInput input,
    String clientId,
    void Function(int sent, int total)? onSendProgress,
  ) async {
    final text = input.text?.trim();
    final form = FormData.fromMap({
      'client_id': clientId,
      'input_type': input.inputType,
      'save_files': input.saveFiles ? 1 : 0,
      if (input.guided) 'guided': 1,
      'text': ?(text == null || text.isEmpty ? null : text),
      'episode_id': ?input.episodeId,
      'language': ?input.language,
    });
    for (final id in input.sectionIds) {
      form.fields.add(MapEntry('section_ids[]', id));
    }
    final audio = input.audio;
    if (audio != null) {
      form.files.add(
        MapEntry('audio', await LocalFiles.toVoiceMultipart(audio)),
      );
    }
    // The server takes photos as images[] and PDFs as files[].
    for (final f in input.files) {
      final pdf = LocalFiles.isPdf(f);
      form.files.add(
        MapEntry(pdf ? 'files[]' : 'images[]', await LocalFiles.toMultipart(f)),
      );
    }
    return AiDraft.fromResponse(
      await _send(
        'POST',
        '/patients/$patientId/ai-draft',
        body: form,
        onSendProgress: onSendProgress,
      ),
    );
  }

  @override
  Future<AiDraft> draft(String patientId, String draftId) async =>
      AiDraft.fromResponse(
        await _send('GET', '/patients/$patientId/ai-draft/$draftId'),
      );

  @override
  Future<AiApplyResult> apply(
    String patientId,
    String draftId,
    AiDraftDecision d,
  ) async => AiApplyResult.fromResponse(
    await _send(
      'POST',
      '/patients/$patientId/ai-draft/$draftId/apply',
      body: d.toJson(),
    ),
  );

  @override
  Future<void> discard(String patientId, String draftId) async =>
      _send('DELETE', '/patients/$patientId/ai-draft/$draftId');

  @override
  Future<List<GuidedPrompt>> guided(
    String patientId, {
    String? sectionId,
    String? episodeId,
  }) async => GuidedPrompt.listFromResponse(
    await _send(
      'GET',
      '/patients/$patientId/ai-draft/guided',
      query: {'section': ?sectionId, 'episode_id': ?episodeId},
    ),
  );
}
