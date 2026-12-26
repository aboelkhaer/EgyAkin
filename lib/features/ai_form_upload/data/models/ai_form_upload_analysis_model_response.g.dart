// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_form_upload_analysis_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AiFormUploadAnalysisModelResponse _$AiFormUploadAnalysisModelResponseFromJson(
  Map<String, dynamic> json,
) => _AiFormUploadAnalysisModelResponse(
  extractedText: json['extracted_text'] as String?,
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => QuestionModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  checks: (json['checks'] as List<dynamic>?)
      ?.map((e) => e as Map<String, dynamic>)
      .toList(),
  readingIncomplete: json['reading_incomplete'] as bool?,
);

Map<String, dynamic> _$AiFormUploadAnalysisModelResponseToJson(
  _AiFormUploadAnalysisModelResponse instance,
) => <String, dynamic>{
  'extracted_text': instance.extractedText,
  'data': instance.data,
  'checks': instance.checks,
  'reading_incomplete': instance.readingIncomplete,
};
