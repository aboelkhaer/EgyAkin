// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'get_consultation_search_model_response.freezed.dart';
part 'get_consultation_search_model_response.g.dart';

@freezed
abstract class GetConsultationSearchModelResponse
    with _$GetConsultationSearchModelResponse {
  const factory GetConsultationSearchModelResponse({
    bool? value,
    List<DoctorModelInConsultationModelResponse>? data,
  }) = _GetConsultationSearchModelResponse;
  factory GetConsultationSearchModelResponse.fromJson(
          Map<String, dynamic> json) =>
      _$GetConsultationSearchModelResponseFromJson(json);
}

@freezed
abstract class DoctorModelInConsultationModelResponse
    with _$DoctorModelInConsultationModelResponse {
  const factory DoctorModelInConsultationModelResponse({
    @JsonKey(fromJson: _parseId) int? id,
    @JsonKey(name: 'name') String? firstName,
    @JsonKey(name: 'lname') String? lastName,
    String? email,
    String? phone,
    String? specialty,
    String? workingplace,
    String? governorate,
    String? image,
    @JsonKey(name: 'syndicate_card') String? syndicateCard,
    String? isSyndicateCardRequired,
    @JsonKey(name: 'patients_count') String? patientsCount,
    String? score,
    String? role,
    String? status,
    String? isVerified,

    /// Joined from an e-mail invitation; their card is not checked yet.
    @JsonKey(name: 'is_invited') bool? isInvited,

    /// The open consultation this doctor already has about the patient.
    @JsonKey(name: 'open_consultation_id', fromJson: _parseId)
    int? openConsultationId,
    @JsonKey(name: 'asked_at') String? askedAt,

    /// One of us asked the other before (only in the list of colleagues).
    @JsonKey(name: 'consulted_before') bool? consultedBefore,
  }) = _DoctorModelInConsultationModelResponse;
  factory DoctorModelInConsultationModelResponse.fromJson(
          Map<String, dynamic> json) =>
      _$DoctorModelInConsultationModelResponseFromJson(json);
}

extension DoctorPickerLines on DoctorModelInConsultationModelResponse {
  /// The hospital and the governorate, which tell two doctors with one name
  /// apart. The governorate goes through [tr].
  String placeLine(String Function(String) tr) => [
    workingplace?.trim() ?? '',
    if ((governorate ?? '').trim().isNotEmpty) tr(governorate!.trim()),
  ].where((part) => part.isNotEmpty).join(' · ');
}

// Helper function to parse ID from string or int
int? _parseId(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is String) {
    return int.tryParse(value);
  }
  return null;
}
