// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_otp_for_email_verification_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SendOTPForEmailVerificationModelResponse
_$SendOTPForEmailVerificationModelResponseFromJson(Map<String, dynamic> json) =>
    _SendOTPForEmailVerificationModelResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
    );

Map<String, dynamic> _$SendOTPForEmailVerificationModelResponseToJson(
  _SendOTPForEmailVerificationModelResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
};
