// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lock_or_unlock_consultation_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LockOrUnlockConsultationModelResponse
_$LockOrUnlockConsultationModelResponseFromJson(Map<String, dynamic> json) =>
    _LockOrUnlockConsultationModelResponse(
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : LockOrUnlockConsultationModelResponseData.fromJson(
              json['data'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$LockOrUnlockConsultationModelResponseToJson(
  _LockOrUnlockConsultationModelResponse instance,
) => <String, dynamic>{'message': instance.message, 'data': instance.data};

_LockOrUnlockConsultationModelResponseData
_$LockOrUnlockConsultationModelResponseDataFromJson(
  Map<String, dynamic> json,
) => _LockOrUnlockConsultationModelResponseData(
  consultationId: (json['consultation_id'] as num?)?.toInt(),
  isOpen: json['is_open'] as bool?,
);

Map<String, dynamic> _$LockOrUnlockConsultationModelResponseDataToJson(
  _LockOrUnlockConsultationModelResponseData instance,
) => <String, dynamic>{
  'consultation_id': instance.consultationId,
  'is_open': instance.isOpen,
};
