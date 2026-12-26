// ignore_for_file: invalid_annotation_target

import 'dart:convert';

import 'package:egy_akin/features/add_patient/data/models/get_patient_history_for_add_patient.dart';
import 'package:egy_akin/features/record/domain/ai_section_report.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'ai_form_upload_analysis_model_response.freezed.dart';
part 'ai_form_upload_analysis_model_response.g.dart';

@freezed
abstract class AiFormUploadAnalysisModelResponse with _$AiFormUploadAnalysisModelResponse {
  const factory AiFormUploadAnalysisModelResponse({
    @JsonKey(name: 'extracted_text') String? extractedText,
    List<QuestionModel>? data,

    /// v4: what the doctor should look at before saving
    /// ([{question_id, index, code}]; see AiSectionReport).
    List<Map<String, dynamic>>? checks,

    /// v4: a photo or PDF was not read to its end.
    @JsonKey(name: 'reading_incomplete') bool? readingIncomplete,
  }) = _AiFormUploadAnalysisModelResponse;

  factory AiFormUploadAnalysisModelResponse.fromJson(
    Map<String, dynamic> json,
  ) =>
      _$AiFormUploadAnalysisModelResponseFromJson(json);
}

extension AiFormUploadAnalysisModelResponseX on AiFormUploadAnalysisModelResponse {
  /// Top-level `extracted_text` only (nested `data` holds questions list).
  String? get resolvedExtractedText {
    final top = extractedText;
    if (top != null && top.isNotEmpty) return top;
    return null;
  }

  /// Maps API analysis into the shape expected by [applyVoiceAnswers].
  Map<String, dynamic>? toAnswersMap() {
    final questions = data;
    if (questions != null && questions.isNotEmpty) {
      final map = <String, dynamic>{};
      for (final q in questions) {
        if (q.answer == null) continue;
        final id = q.id;
        if (id != null) {
          map[id.toString()] = q.answer;
        }
        final qText = q.question?.trim().toLowerCase();
        if (qText != null && qText.isNotEmpty) {
          map[qText] = q.answer;
        }
      }
      if (map.isNotEmpty) {
        return AiSectionReport.attach(
          map,
          checks: checks,
          incomplete: readingIncomplete,
        );
      }
    }

    final text = resolvedExtractedText;
    if (text == null || text.isEmpty) return null;
    try {
      final decoded = jsonDecode(text);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {}
    return {'extracted_text': text};
  }
}
