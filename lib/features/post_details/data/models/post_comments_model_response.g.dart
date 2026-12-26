// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_comments_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PostCommentsModelResponse _$PostCommentsModelResponseFromJson(
  Map<String, dynamic> json,
) => _PostCommentsModelResponse(
  value: json['value'] as bool?,
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => CommentModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$PostCommentsModelResponseToJson(
  _PostCommentsModelResponse instance,
) => <String, dynamic>{'value': instance.value, 'data': instance.data};

_CommentModel _$CommentModelFromJson(Map<String, dynamic> json) =>
    _CommentModel(
      id: (json['id'] as num?)?.toInt(),
      content: json['content'] as String?,
      updatedAt: json['updated_at'] as String?,
      doctor: json['doctor'] == null
          ? null
          : DoctorModel.fromJson(json['doctor'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CommentModelToJson(_CommentModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'content': instance.content,
      'updated_at': instance.updatedAt,
      'doctor': instance.doctor,
    };
