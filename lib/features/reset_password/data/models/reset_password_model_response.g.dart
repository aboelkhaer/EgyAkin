// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reset_password_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ResetPasswordModelResponse _$ResetPasswordModelResponseFromJson(
  Map<String, dynamic> json,
) => _ResetPasswordModelResponse(
  success: json['success'] as bool?,
  resetToken: json['reset_token'] as String?,
);

Map<String, dynamic> _$ResetPasswordModelResponseToJson(
  _ResetPasswordModelResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'reset_token': instance.resetToken,
};
