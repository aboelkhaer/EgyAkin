// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_doctor_profile_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateDoctorProfileModelResponse _$UpdateDoctorProfileModelResponseFromJson(
  Map<String, dynamic> json,
) => _UpdateDoctorProfileModelResponse(
  value: json['value'] as bool?,
  data: json['data'] == null
      ? null
      : DoctorModel.fromJson(json['data'] as Map<String, dynamic>),
  message: json['message'] as String?,
);

Map<String, dynamic> _$UpdateDoctorProfileModelResponseToJson(
  _UpdateDoctorProfileModelResponse instance,
) => <String, dynamic>{
  'value': instance.value,
  'data': instance.data,
  'message': instance.message,
};
