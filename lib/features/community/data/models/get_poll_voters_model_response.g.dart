// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_poll_voters_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GetPollVotersModelResponse _$GetPollVotersModelResponseFromJson(
  Map<String, dynamic> json,
) => _GetPollVotersModelResponse(
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => DoctorModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  message: json['message'] as String?,
);

Map<String, dynamic> _$GetPollVotersModelResponseToJson(
  _GetPollVotersModelResponse instance,
) => <String, dynamic>{'data': instance.data, 'message': instance.message};
