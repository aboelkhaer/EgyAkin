// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_patient_sections_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GetPatientSectionsModelResponse _$GetPatientSectionsModelResponseFromJson(
  Map<String, dynamic> json,
) => _GetPatientSectionsModelResponse(
  value: json['value'] as bool?,
  submitStatus: flexibleBoolFromJson(json['submit_status']),
  patientName: json['patient_name'] as String?,
  doctorId: doctorIdFromJson(json['doctor_Id']),
  isMarked: flexibleBoolFromJson(json['is_marked']),
  bmi: json['bmi'] as num?,
  bmiCategory: json['bmi_category'] as String?,
  gfr: json['gfr'] == null
      ? null
      : GFRModel.fromJson(json['gfr'] as Map<String, dynamic>),
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => SectionModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$GetPatientSectionsModelResponseToJson(
  _GetPatientSectionsModelResponse instance,
) => <String, dynamic>{
  'value': instance.value,
  'submit_status': instance.submitStatus,
  'patient_name': instance.patientName,
  'doctor_Id': instance.doctorId,
  'is_marked': instance.isMarked,
  'bmi': instance.bmi,
  'bmi_category': instance.bmiCategory,
  'gfr': instance.gfr,
  'data': instance.data,
};

_SectionModel _$SectionModelFromJson(Map<String, dynamic> json) =>
    _SectionModel(
      sectionId: (json['section_id'] as num?)?.toInt(),
      sectionStatus: flexibleBoolFromJson(json['section_status']),
      updatedAt: json['updated_at'],
      sectionName: json['section_name'] as String?,
      alwaysOpen: alwaysOpenFromJson(json['always_open']),
    );

Map<String, dynamic> _$SectionModelToJson(_SectionModel instance) =>
    <String, dynamic>{
      'section_id': instance.sectionId,
      'section_status': instance.sectionStatus,
      'updated_at': instance.updatedAt,
      'section_name': instance.sectionName,
      'always_open': instance.alwaysOpen,
    };

_GFRModel _$GFRModelFromJson(Map<String, dynamic> json) => _GFRModel(
  ckd: json['ckd'] == null
      ? null
      : EquationModel.fromJson(json['ckd'] as Map<String, dynamic>),
  sobh: json['sobh'] == null
      ? null
      : EquationModel.fromJson(json['sobh'] as Map<String, dynamic>),
  mdrd: json['mdrd'] == null
      ? null
      : EquationModel.fromJson(json['mdrd'] as Map<String, dynamic>),
);

Map<String, dynamic> _$GFRModelToJson(_GFRModel instance) => <String, dynamic>{
  'ckd': instance.ckd,
  'sobh': instance.sobh,
  'mdrd': instance.mdrd,
};

_EquationModel _$EquationModelFromJson(Map<String, dynamic> json) =>
    _EquationModel(
      currentGFR: json['current_GFR'] == null
          ? null
          : EquationDataModel.fromJson(
              json['current_GFR'] as Map<String, dynamic>,
            ),
      basalCreatinine: json['basal_creatinine_GFR'] == null
          ? null
          : EquationDataModel.fromJson(
              json['basal_creatinine_GFR'] as Map<String, dynamic>,
            ),
      creatinineOnDischarge: json['creatinine_on_discharge_GFR'] == null
          ? null
          : EquationDataModel.fromJson(
              json['creatinine_on_discharge_GFR'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$EquationModelToJson(_EquationModel instance) =>
    <String, dynamic>{
      'current_GFR': instance.currentGFR,
      'basal_creatinine_GFR': instance.basalCreatinine,
      'creatinine_on_discharge_GFR': instance.creatinineOnDischarge,
    };

_EquationDataModel _$EquationDataModelFromJson(Map<String, dynamic> json) =>
    _EquationDataModel(
      localization: json['localization'] as String?,
      value: json['value'] as String?,
    );

Map<String, dynamic> _$EquationDataModelToJson(_EquationDataModel instance) =>
    <String, dynamic>{
      'localization': instance.localization,
      'value': instance.value,
    };
