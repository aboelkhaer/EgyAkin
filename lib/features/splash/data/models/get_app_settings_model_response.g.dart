// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_app_settings_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GetAppSettingsModelResponse _$GetAppSettingsModelResponseFromJson(
  Map<String, dynamic> json,
) => _GetAppSettingsModelResponse(
  appFreeze: json['app_freeze'] as bool?,
  forceUpdate: json['force_update'] as bool?,
  registrationFormVersion: json['registration_form_version'] as String?,
  patientApiVersion: (json['patient_api_version'] as num?)?.toInt(),
  supportEmail: json['support_email'] as String?,
);

Map<String, dynamic> _$GetAppSettingsModelResponseToJson(
  _GetAppSettingsModelResponse instance,
) => <String, dynamic>{
  'app_freeze': instance.appFreeze,
  'force_update': instance.forceUpdate,
  'registration_form_version': instance.registrationFormVersion,
  'patient_api_version': instance.patientApiVersion,
  'support_email': instance.supportEmail,
};
