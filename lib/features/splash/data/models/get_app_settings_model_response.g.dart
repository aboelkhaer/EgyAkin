// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_app_settings_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$GetAppSettingsModelResponseImpl _$$GetAppSettingsModelResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$GetAppSettingsModelResponseImpl(
      appFreeze: json['app_freeze'] as bool?,
      forceUpdate: json['force_update'] as bool?,
      registrationFormVersion: json['registration_form_version'] as String?,
      patientApiVersion: (json['patient_api_version'] as num?)?.toInt(),
      supportEmail: json['support_email'] as String?,
    );

Map<String, dynamic> _$$GetAppSettingsModelResponseImplToJson(
        _$GetAppSettingsModelResponseImpl instance) =>
    <String, dynamic>{
      'app_freeze': instance.appFreeze,
      'force_update': instance.forceUpdate,
      'registration_form_version': instance.registrationFormVersion,
      'patient_api_version': instance.patientApiVersion,
      'support_email': instance.supportEmail,
    };
