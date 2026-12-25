// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_consultation_details_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$GetConsultationDetailsModelResponseImpl
    _$$GetConsultationDetailsModelResponseImplFromJson(
            Map<String, dynamic> json) =>
        _$GetConsultationDetailsModelResponseImpl(
          id: json['id'] as String?,
          doctorId: json['doctor_id'] as String?,
          patientId: json['patient_id'] as String?,
          consultMessage: json['consult_message'] as String?,
          status: json['status'] as String?,
          createdAt: json['created_at'] as String?,
          updatedAt: json['updated_at'] as String?,
          patientName: json['patient_name'] as String?,
          doctorFirstName: json['doctor_fname'] as String?,
          doctorLastName: json['doctor_lname'] as String?,
          patientModel: json['patient_info'] == null
              ? null
              : PatientHomeDataModel.fromJson(
                  json['patient_info'] as Map<String, dynamic>),
          consultationDoctors: (json['consultationDoctors'] as List<dynamic>?)
              ?.map((e) => DoctorsConsultationDetailsModelResponse.fromJson(
                  e as Map<String, dynamic>))
              .toList(),
          isOpen: json['is_open'] as bool?,
          canReply: json['can_reply'] as bool?,
          fileOpen: json['file_open'] as bool?,
          fileOpenUntil: json['file_open_until'] as String?,
          asked: AskedDoctor.listFromJson(json['asked']),
          patientNumbers: ConsultationNumbers.fromJson(json['patient_numbers']),
          hasOutcome: json['has_outcome'] as bool?,
        );

Map<String, dynamic> _$$GetConsultationDetailsModelResponseImplToJson(
        _$GetConsultationDetailsModelResponseImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'doctor_id': instance.doctorId,
      'patient_id': instance.patientId,
      'consult_message': instance.consultMessage,
      'status': instance.status,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
      'patient_name': instance.patientName,
      'doctor_fname': instance.doctorFirstName,
      'doctor_lname': instance.doctorLastName,
      'patient_info': instance.patientModel,
      'consultationDoctors': instance.consultationDoctors,
      'is_open': instance.isOpen,
      'can_reply': instance.canReply,
      'file_open': instance.fileOpen,
      'file_open_until': instance.fileOpenUntil,
      'asked': instance.asked,
      'patient_numbers':
          ConsultationNumbers.toJsonOrNull(instance.patientNumbers),
      'has_outcome': instance.hasOutcome,
    };

_$DoctorsConsultationDetailsModelResponseImpl
    _$$DoctorsConsultationDetailsModelResponseImplFromJson(
            Map<String, dynamic> json) =>
        _$DoctorsConsultationDetailsModelResponseImpl(
          id: json['id'] as String?,
          consultationId: json['consultation_id'] as String?,
          doctorId: json['consult_doctor_id'] as String?,
          doctorFirstName: json['consult_doctor_fname'] as String?,
          doctorLastName: json['consult_doctor_lname'] as String?,
          doctorImage: json['consult_doctor_image'] as String?,
          workingplace: json['workingplace'] as String?,
          isVerified: json['isVerified'] as bool?,
          reply: json['reply'] as String?,
          isRemoved: json['is_removed'] as bool?,
          isInvited: json['is_invited'] as bool?,
          status: json['status'] as String?,
          createdAt: json['created_at'] as String?,
          updatedAt: json['updated_at'] as String?,
        );

Map<String, dynamic> _$$DoctorsConsultationDetailsModelResponseImplToJson(
        _$DoctorsConsultationDetailsModelResponseImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'consultation_id': instance.consultationId,
      'consult_doctor_id': instance.doctorId,
      'consult_doctor_fname': instance.doctorFirstName,
      'consult_doctor_lname': instance.doctorLastName,
      'consult_doctor_image': instance.doctorImage,
      'workingplace': instance.workingplace,
      'isVerified': instance.isVerified,
      'reply': instance.reply,
      'is_removed': instance.isRemoved,
      'is_invited': instance.isInvited,
      'status': instance.status,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };
