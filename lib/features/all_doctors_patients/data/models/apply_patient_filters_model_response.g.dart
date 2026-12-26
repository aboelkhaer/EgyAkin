// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'apply_patient_filters_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ApplyPatientFiltersModelResponse _$ApplyPatientFiltersModelResponseFromJson(
  Map<String, dynamic> json,
) => _ApplyPatientFiltersModelResponse(
  value: json['value'] as bool?,
  sortOptions: (json['sort_options'] as List<dynamic>?)
      ?.map((e) => SortOptionModelResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
  sort: json['sort'] == null
      ? null
      : AppliedSortModelResponse.fromJson(json['sort'] as Map<String, dynamic>),
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => PatientHomeDataModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: json['pagination'] == null
      ? null
      : PaginationFiltersModelResponse.fromJson(
          json['pagination'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$ApplyPatientFiltersModelResponseToJson(
  _ApplyPatientFiltersModelResponse instance,
) => <String, dynamic>{
  'value': instance.value,
  'sort_options': instance.sortOptions,
  'sort': instance.sort,
  'data': instance.data,
  'pagination': instance.pagination,
};

_PaginationFiltersModelResponse _$PaginationFiltersModelResponseFromJson(
  Map<String, dynamic> json,
) => _PaginationFiltersModelResponse(
  total: (json['total'] as num?)?.toInt(),
  lastPage: (json['last_page'] as num?)?.toInt(),
);

Map<String, dynamic> _$PaginationFiltersModelResponseToJson(
  _PaginationFiltersModelResponse instance,
) => <String, dynamic>{'total': instance.total, 'last_page': instance.lastPage};
