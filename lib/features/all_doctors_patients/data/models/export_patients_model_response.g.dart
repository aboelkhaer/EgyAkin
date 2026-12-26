// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_patients_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExportPatientsModelResponse _$ExportPatientsModelResponseFromJson(
  Map<String, dynamic> json,
) => _ExportPatientsModelResponse(
  message: json['message'] as String?,
  fileUrl: json['file_url'] as String?,
  patientCount: (json['patient_count'] as num?)?.toInt(),
  exportId: json['export_id'] as String?,
);

Map<String, dynamic> _$ExportPatientsModelResponseToJson(
  _ExportPatientsModelResponse instance,
) => <String, dynamic>{
  'message': instance.message,
  'file_url': instance.fileUrl,
  'patient_count': instance.patientCount,
  'export_id': instance.exportId,
};
