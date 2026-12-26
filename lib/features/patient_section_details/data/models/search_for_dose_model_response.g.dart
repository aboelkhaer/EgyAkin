// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_for_dose_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SearchForDoseInMedicationSectionModelResponse
_$SearchForDoseInMedicationSectionModelResponseFromJson(
  Map<String, dynamic> json,
) => _SearchForDoseInMedicationSectionModelResponse(
  data: json['data'] == null
      ? null
      : SearchForDoseInMedicationSectionDataModelResponse.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$SearchForDoseInMedicationSectionModelResponseToJson(
  _SearchForDoseInMedicationSectionModelResponse instance,
) => <String, dynamic>{'data': instance.data};

_SearchForDoseInMedicationSectionDataModelResponse
_$SearchForDoseInMedicationSectionDataModelResponseFromJson(
  Map<String, dynamic> json,
) => _SearchForDoseInMedicationSectionDataModelResponse(
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => DoseModelInSearch.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$SearchForDoseInMedicationSectionDataModelResponseToJson(
  _SearchForDoseInMedicationSectionDataModelResponse instance,
) => <String, dynamic>{'data': instance.data};

_DoseModelInSearch _$DoseModelInSearchFromJson(Map<String, dynamic> json) =>
    _DoseModelInSearch(
      id: (json['id'] as num?)?.toInt(),
      title: json['title'] as String?,
      description: json['description'] as String?,
      dose: json['dose'] as String?,
    );

Map<String, dynamic> _$DoseModelInSearchToJson(_DoseModelInSearch instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'dose': instance.dose,
    };
