// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_profile_patients_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GetProfilePatientsModelResponse _$GetProfilePatientsModelResponseFromJson(
  Map<String, dynamic> json,
) => _GetProfilePatientsModelResponse(
  value: json['value'] as bool?,
  sortOptions: (json['sort_options'] as List<dynamic>?)
      ?.map((e) => SortOptionModelResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
  sort: json['sort'] == null
      ? null
      : AppliedSortModelResponse.fromJson(json['sort'] as Map<String, dynamic>),
  data: json['data'] == null
      ? null
      : GetProfilePatientsDataModelResponse.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$GetProfilePatientsModelResponseToJson(
  _GetProfilePatientsModelResponse instance,
) => <String, dynamic>{
  'value': instance.value,
  'sort_options': instance.sortOptions,
  'sort': instance.sort,
  'data': instance.data,
};

_GetProfilePatientsDataModelResponse
_$GetProfilePatientsDataModelResponseFromJson(Map<String, dynamic> json) =>
    _GetProfilePatientsDataModelResponse(
      currentPage: (json['current_page'] as num?)?.toInt(),
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => PatientHomeDataModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      firstPageUrl: json['first_page_url'] as String?,
      from: (json['from'] as num?)?.toInt(),
      lastPage: (json['last_page'] as num?)?.toInt(),
      lastPageUrl: json['last_page_url'] as String?,
      links: (json['links'] as List<dynamic>?)
          ?.map((e) => Link.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextPageUrl: json['next_page_url'] as String?,
      path: json['path'] as String?,
      perPage: (json['perPage'] as num?)?.toInt(),
      prevPageUrl: json['prev_page_url'] as String?,
      to: (json['to'] as num?)?.toInt(),
      total: (json['total'] as num?)?.toInt(),
    );

Map<String, dynamic> _$GetProfilePatientsDataModelResponseToJson(
  _GetProfilePatientsDataModelResponse instance,
) => <String, dynamic>{
  'current_page': instance.currentPage,
  'data': instance.data,
  'first_page_url': instance.firstPageUrl,
  'from': instance.from,
  'last_page': instance.lastPage,
  'last_page_url': instance.lastPageUrl,
  'links': instance.links,
  'next_page_url': instance.nextPageUrl,
  'path': instance.path,
  'perPage': instance.perPage,
  'prev_page_url': instance.prevPageUrl,
  'to': instance.to,
  'total': instance.total,
};
