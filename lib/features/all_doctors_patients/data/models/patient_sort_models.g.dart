// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'patient_sort_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SortOptionModelResponse _$SortOptionModelResponseFromJson(
  Map<String, dynamic> json,
) => _SortOptionModelResponse(
  key: json['key'] as String?,
  label: json['label'] as String?,
  defaultDirection: json['default_direction'] as String?,
);

Map<String, dynamic> _$SortOptionModelResponseToJson(
  _SortOptionModelResponse instance,
) => <String, dynamic>{
  'key': instance.key,
  'label': instance.label,
  'default_direction': instance.defaultDirection,
};

_AppliedSortModelResponse _$AppliedSortModelResponseFromJson(
  Map<String, dynamic> json,
) => _AppliedSortModelResponse(
  key: json['key'] as String?,
  direction: json['direction'] as String?,
);

Map<String, dynamic> _$AppliedSortModelResponseToJson(
  _AppliedSortModelResponse instance,
) => <String, dynamic>{'key': instance.key, 'direction': instance.direction};
