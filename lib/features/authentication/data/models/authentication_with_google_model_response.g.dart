// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'authentication_with_google_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AuthenticationWithGoogleModelResponse
_$AuthenticationWithGoogleModelResponseFromJson(Map<String, dynamic> json) =>
    _AuthenticationWithGoogleModelResponse(
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : AuthenticationWithGoogleDataModelResponse.fromJson(
              json['data'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$AuthenticationWithGoogleModelResponseToJson(
  _AuthenticationWithGoogleModelResponse instance,
) => <String, dynamic>{'message': instance.message, 'data': instance.data};

_AuthenticationWithGoogleDataModelResponse
_$AuthenticationWithGoogleDataModelResponseFromJson(
  Map<String, dynamic> json,
) => _AuthenticationWithGoogleDataModelResponse(
  doctorModel: json['user'] == null
      ? null
      : DoctorModel.fromJson(json['user'] as Map<String, dynamic>),
  token: json['token'] as String?,
  provider: json['provider'] as String?,
  permissions: (json['permissions'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$AuthenticationWithGoogleDataModelResponseToJson(
  _AuthenticationWithGoogleDataModelResponse instance,
) => <String, dynamic>{
  'user': instance.doctorModel,
  'token': instance.token,
  'provider': instance.provider,
  'permissions': instance.permissions,
};
