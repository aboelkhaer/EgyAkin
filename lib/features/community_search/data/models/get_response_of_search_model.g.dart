// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_response_of_search_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GetResponseOfSearchModel _$GetResponseOfSearchModelFromJson(
  Map<String, dynamic> json,
) => _GetResponseOfSearchModel(
  data: json['data'] == null
      ? null
      : GetPostsCommunityDataModelResponse.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$GetResponseOfSearchModelToJson(
  _GetResponseOfSearchModel instance,
) => <String, dynamic>{'data': instance.data};
