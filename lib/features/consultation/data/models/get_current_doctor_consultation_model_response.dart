// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

import 'asked_doctor.dart';
part 'get_current_doctor_consultation_model_response.freezed.dart';
part 'get_current_doctor_consultation_model_response.g.dart';

@freezed
abstract class GetCurrentDoctorConsultationModelResponse
    with _$GetCurrentDoctorConsultationModelResponse {
  const factory GetCurrentDoctorConsultationModelResponse({
    String? id,
    @JsonKey(name: 'doctor_id') String? doctorId,
    @JsonKey(name: 'patient_id') String? patientId,
    @JsonKey(name: 'doctor_fname') String? doctorFirstName,
    @JsonKey(name: 'doctor_lname') String? doctorLastName,
    String? image,
    String? workingplace,
    @JsonKey(name: 'isSyndicateCard') String? isSyndicateCard,
    @JsonKey(name: 'patient_name') String? patientName,
    String? status,
    @JsonKey(name: 'created_at') String? createdAt,
    @JsonKey(name: 'updated_at') String? updatedAt,
    @JsonKey(name: 'consult_message') String? consultMessage,
    @JsonKey(name: 'is_open') bool? isOpen,

    /// v4: every asked doctor once; null from an older server.
    @JsonKey(fromJson: AskedDoctor.listFromJson) List<AskedDoctor>? asked,
    @JsonKey(name: 'answered_count') int? answeredCount,

    /// Answers this doctor has not read yet.
    @JsonKey(name: 'new_answers') int? newAnswers,
  }) = _GetCurrentDoctorConsultationModelResponse;
  factory GetCurrentDoctorConsultationModelResponse.fromJson(
          Map<String, dynamic> json) =>
      _$GetCurrentDoctorConsultationModelResponseFromJson(json);
}
