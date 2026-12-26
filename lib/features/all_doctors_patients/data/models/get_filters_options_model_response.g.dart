// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_filters_options_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GetFiltersOptionsModelResponse _$GetFiltersOptionsModelResponseFromJson(
  Map<String, dynamic> json,
) => _GetFiltersOptionsModelResponse(
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) => GetFiltersOptionsDataModelResponse.fromJson(
          e as Map<String, dynamic>,
        ),
      )
      .toList(),
);

Map<String, dynamic> _$GetFiltersOptionsModelResponseToJson(
  _GetFiltersOptionsModelResponse instance,
) => <String, dynamic>{'data': instance.data};

_GetFiltersOptionsDataModelResponse
_$GetFiltersOptionsDataModelResponseFromJson(Map<String, dynamic> json) =>
    _GetFiltersOptionsDataModelResponse(
      id: (json['id'] as num?)?.toInt(),
      condition: json['condition'] as String?,
      values: json['values'] as List<dynamic>?,
      type: json['type'] as String?,
      keyboardType: json['keyboard_type'] as String?,
      options: (json['options'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList(),
      group: json['group'] as String?,
      groupName: json['group_name'] as String?,
    );

Map<String, dynamic> _$GetFiltersOptionsDataModelResponseToJson(
  _GetFiltersOptionsDataModelResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'condition': instance.condition,
  'values': instance.values,
  'type': instance.type,
  'keyboard_type': instance.keyboardType,
  'options': instance.options,
  'group': instance.group,
  'group_name': instance.groupName,
};
