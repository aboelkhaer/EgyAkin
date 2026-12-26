// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_option_in_poll_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AddOptionInPollModelResponse _$AddOptionInPollModelResponseFromJson(
  Map<String, dynamic> json,
) => _AddOptionInPollModelResponse(
  data: json['data'] == null
      ? null
      : AddOptionInPollDataModelResponse.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
  message: json['message'] as String?,
);

Map<String, dynamic> _$AddOptionInPollModelResponseToJson(
  _AddOptionInPollModelResponse instance,
) => <String, dynamic>{'data': instance.data, 'message': instance.message};

_AddOptionInPollDataModelResponse _$AddOptionInPollDataModelResponseFromJson(
  Map<String, dynamic> json,
) => _AddOptionInPollDataModelResponse(
  id: (json['id'] as num?)?.toInt(),
  pollId: (json['poll_id'] as num?)?.toInt(),
  option: json['option_text'] as String?,
  createdAt: json['created_at'] as String?,
  updatedAt: json['updated_at'] as String?,
);

Map<String, dynamic> _$AddOptionInPollDataModelResponseToJson(
  _AddOptionInPollDataModelResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'poll_id': instance.pollId,
  'option_text': instance.option,
  'created_at': instance.createdAt,
  'updated_at': instance.updatedAt,
};
