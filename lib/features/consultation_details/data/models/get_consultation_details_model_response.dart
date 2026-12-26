// ignore_for_file: invalid_annotation_target
import 'package:egy_akin/features/consultation/data/models/asked_doctor.dart';
import 'package:egy_akin/features/home/data/models/home_model_response.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
part 'get_consultation_details_model_response.freezed.dart';
part 'get_consultation_details_model_response.g.dart';

@freezed
abstract class GetConsultationDetailsModelResponse
    with _$GetConsultationDetailsModelResponse {
  const factory GetConsultationDetailsModelResponse({
    String? id,
    @JsonKey(name: 'doctor_id') String? doctorId,
    @JsonKey(name: 'patient_id') String? patientId,
    @JsonKey(name: 'consult_message') String? consultMessage,
    String? status,
    @JsonKey(name: 'created_at') String? createdAt,
    @JsonKey(name: 'updated_at') String? updatedAt,
    @JsonKey(name: 'patient_name') String? patientName,
    @JsonKey(name: 'doctor_fname') String? doctorFirstName,
    @JsonKey(name: 'doctor_lname') String? doctorLastName,
    @JsonKey(name: 'patient_info') PatientHomeDataModel? patientModel,
    List<DoctorsConsultationDetailsModelResponse>? consultationDoctors,
    @JsonKey(name: 'is_open') bool? isOpen,

    /// Whether the server takes a reply from this doctor.
    @JsonKey(name: 'can_reply') bool? canReply,

    /// Whether the patient's file still opens for this doctor.
    @JsonKey(name: 'file_open') bool? fileOpen,

    /// The last day it does, after the consultation closed (yyyy-mm-dd).
    @JsonKey(name: 'file_open_until') String? fileOpenUntil,
    /// v4: every asked doctor once; null from an older server.
    @JsonKey(fromJson: AskedDoctor.listFromJson) List<AskedDoctor>? asked,

    /// The patient's last numbers and medicines, beside the question.
    @JsonKey(
      name: 'patient_numbers',
      fromJson: ConsultationNumbers.fromJson,
      toJson: ConsultationNumbers.toJsonOrNull,
    )
    ConsultationNumbers? patientNumbers,

    /// Whether an outcome is recorded: its tab is shown only then.
    @JsonKey(name: 'has_outcome') bool? hasOutcome,
  }) = _GetConsultationDetailsModelResponse;
  factory GetConsultationDetailsModelResponse.fromJson(
          Map<String, dynamic> json) =>
      _$GetConsultationDetailsModelResponseFromJson(json);
}

@freezed
abstract class DoctorsConsultationDetailsModelResponse
    with _$DoctorsConsultationDetailsModelResponse {
  const factory DoctorsConsultationDetailsModelResponse({
    String? id,
    @JsonKey(name: 'consultation_id') String? consultationId,
    @JsonKey(name: 'consult_doctor_id') String? doctorId,
    @JsonKey(name: 'consult_doctor_fname') String? doctorFirstName,
    @JsonKey(name: 'consult_doctor_lname') String? doctorLastName,
    @JsonKey(name: 'consult_doctor_image') String? doctorImage,
    String? workingplace,
    bool? isVerified,
    String? reply,

    /// Taken off the consultation; what they wrote stays.
    @JsonKey(name: 'is_removed') bool? isRemoved,

    /// Joined from an e-mail invitation; their card is not checked yet.
    @JsonKey(name: 'is_invited') bool? isInvited,
    String? status,
    @JsonKey(name: 'created_at') String? createdAt,
    @JsonKey(name: 'updated_at') String? updatedAt,
  }) = _DoctorsConsultationDetailsModelResponse;
  factory DoctorsConsultationDetailsModelResponse.fromJson(
          Map<String, dynamic> json) =>
      _$DoctorsConsultationDetailsModelResponseFromJson(json);
}
