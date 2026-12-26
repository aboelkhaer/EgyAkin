// ignore_for_file: invalid_annotation_target
import 'package:egy_akin/exports.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
part 'home_model_response.freezed.dart';
part 'home_model_response.g.dart';

num? _flexibleNumFromJson(Object? value) {
  if (value == null) return null;
  if (value is num) return value;
  if (value is String) return num.tryParse(value.trim());
  return null;
}

String? _flexibleStringFromJson(Object? value) {
  if (value == null) return null;
  if (value is String) return value;
  if (value is num) return value.toString();
  return value.toString();
}

int? _flexibleIntFromJson(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

bool? _flexibleBoolFromJson(Object? value) {
  if (value == null) return null;
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'true' || normalized == '1' || normalized == 'yes') {
      return true;
    }
    if (normalized == 'false' || normalized == '0' || normalized == 'no') {
      return false;
    }
  }
  return null;
}

Object? _readPointsEarned(Map json, String key) =>
    json['points_earned'] ?? json['point_earned'];

@freezed
abstract class HomeModelResponse with _$HomeModelResponse {
  const factory HomeModelResponse({
    bool? value,
    bool? verified,
    @JsonKey(fromJson: _flexibleStringFromJson) String? unreadCount,
    @JsonKey(fromJson: _flexibleStringFromJson) String? isSyndicateCardRequired,
    @JsonKey(name: 'app_update_message') dynamic appUpdateMessage,
    @JsonKey(name: 'doctor_patient_count', fromJson: _flexibleStringFromJson)
    String? doctorPatientCount,
    @JsonKey(name: 'all_patient_count', fromJson: _flexibleStringFromJson)
    String? allPatientCount,
    @JsonKey(name: 'score_value', fromJson: _flexibleStringFromJson)
    String? scoreValue,
    @JsonKey(name: 'role') String? role,
    @JsonKey(name: 'user_type') String? userType,
    @JsonKey(name: 'permissions_changed') bool? permissionsChanged,
    @JsonKey(name: 'isUserBlocked') bool? isUserBlocked,
    @JsonKey(name: 'posts_count', fromJson: _flexibleStringFromJson)
    String? postsCount,
    @JsonKey(name: 'saved_posts_count', fromJson: _flexibleStringFromJson)
    String? savedPosts,
    @JsonKey(name: 'marked_patient_count', fromJson: _flexibleStringFromJson)
    String? markedPatientsCount,
    @JsonKey(name: 'pending_outcome_count', fromJson: _flexibleStringFromJson)
    String? pendingOutcomeCount,
    @JsonKey(name: 'draft_count', fromJson: _flexibleStringFromJson)
    String? draftCount,
    @JsonKey(name: 'research_insights') ResearchInsightsModel? researchInsights,

    /// v4: the team limited the account to reading its patients.
    @JsonKey(fromJson: _flexibleBoolFromJson) bool? limited,

    /// v4: enters cases for a supervising doctor.
    @JsonKey(name: 'data_assistant', fromJson: _flexibleBoolFromJson)
    bool? dataAssistant,

    /// v4: why the team did not accept the last syndicate card.
    @JsonKey(name: 'syndicate_card_rejection_reason')
    String? syndicateCardRejectionReason,

    /// v4: the day the account was made (yyyy-mm-dd).
    @JsonKey(name: 'member_since') String? memberSince,

    /// v4: my cases with a critical alert, one row for each case.
    @JsonKey(name: 'critical_cases') List<CriticalCaseModel>? criticalCases,

    /// v4: every case behind the short lists of [data].
    @JsonKey(name: 'follow_up_due_count', fromJson: _flexibleIntFromJson)
    int? followUpDueCount,
    @JsonKey(name: 'pending_consultation_count', fromJson: _flexibleIntFromJson)
    int? pendingConsultationCount,
    HomeDataModelResponse? data,
  }) = _HomeModelResponse;
  factory HomeModelResponse.fromJson(Map<String, dynamic> json) =>
      _$HomeModelResponseFromJson(json);
}

/// A case with a critical alert; [title] is ready to show.
@freezed
abstract class CriticalCaseModel with _$CriticalCaseModel {
  const factory CriticalCaseModel({
    @JsonKey(name: 'patient_id', fromJson: _flexibleIntFromJson) int? patientId,
    String? name,
    String? title,
    String? message,

    /// How many more critical alerts the case has.
    @JsonKey(fromJson: _flexibleIntFromJson) int? more,
  }) = _CriticalCaseModel;
  factory CriticalCaseModel.fromJson(Map<String, dynamic> json) =>
      _$CriticalCaseModelFromJson(json);
}

@freezed
abstract class HomeDataModelResponse with _$HomeDataModelResponse {
  const factory HomeDataModelResponse({
    @JsonKey(name: 'all_patients') List<PatientHomeDataModel>? allPatients,
    @JsonKey(name: 'current_patient')
    List<PatientHomeDataModel>? currentPatients,
    List<DoctorModel>? topDoctors,
    List<DoctorModel>? pendingSyndicateCard,
    List<PostModel>? posts,
    @JsonKey(name: 'feed_posts') List<PostCommunityModel>? feeds,
    @JsonKey(name: 'trending_hashtags') List<TrendModel>? trendsHashtags,
    @JsonKey(name: 'latest_groups') List<GroupModel>? latestGroups,
    @JsonKey(name: 'pending_outcomes')
    List<PatientHomeDataModel>? pendingOutcomes,

    /// Dedicated draft patients when the API provides them; otherwise derive
    /// from [currentPatients] where submit_status is not true.
    @JsonKey(name: 'drafts') List<PatientHomeDataModel>? drafts,
    @JsonKey(name: 'pending_consultations')
    List<GetCurrentDoctorConsultationModelResponse>? pendingConsultations,
    List<HomeActivityModel>? activity,
    @JsonKey(name: 'week_recap') WeekRecapModel? weekRecap,
    @JsonKey(name: 'research_insights') ResearchInsightsModel? researchInsights,

    /// v4: cases whose 3-month follow-up is due (absent on v3).
    @JsonKey(name: 'follow_up_due') List<PatientHomeDataModel>? followUpDue,
    @JsonKey(name: 'follow_up_due_count', fromJson: _flexibleIntFromJson)
    int? followUpDueCount,
  }) = _HomeDataModelResponse;
  factory HomeDataModelResponse.fromJson(Map<String, dynamic> json) =>
      _$HomeDataModelResponseFromJson(json);
}

@freezed
abstract class ResearchInsightsModel with _$ResearchInsightsModel {
  const factory ResearchInsightsModel({
    ResearchPopulationModel? population,
    @JsonKey(name: 'aki_incidence_pct', fromJson: _flexibleNumFromJson)
    num? akiIncidencePct,
    @JsonKey(name: 'aki_incidence_delta_pct', fromJson: _flexibleNumFromJson)
    num? akiIncidenceDeltaPct,
    @JsonKey(name: 'most_common_cause') String? mostCommonCause,
    @JsonKey(name: 'most_common_cause_pct', fromJson: _flexibleNumFromJson)
    num? mostCommonCausePct,
    @JsonKey(name: 'avg_egfr_at_admission', fromJson: _flexibleNumFromJson)
    num? avgEgfrAtAdmission,
    @JsonKey(
        name: 'avg_egfr_at_admission_delta', fromJson: _flexibleNumFromJson)
    num? avgEgfrAtAdmissionDelta,
    @JsonKey(name: 'computed_at') String? computedAt,
  }) = _ResearchInsightsModel;

  factory ResearchInsightsModel.fromJson(Map<String, dynamic> json) =>
      _$ResearchInsightsModelFromJson(json);
}

@freezed
abstract class ResearchPopulationModel with _$ResearchPopulationModel {
  const factory ResearchPopulationModel({
    @JsonKey(name: 'patient_count', fromJson: _flexibleNumFromJson)
    num? patientCount,
    @JsonKey(name: 'hospital_count', fromJson: _flexibleNumFromJson)
    num? hospitalCount,
  }) = _ResearchPopulationModel;

  factory ResearchPopulationModel.fromJson(Map<String, dynamic> json) =>
      _$ResearchPopulationModelFromJson(json);
}

@freezed
abstract class WeekRecapModel with _$WeekRecapModel {
  const factory WeekRecapModel({
    String? from,
    String? to,
    @JsonKey(name: 'patients_added', fromJson: _flexibleIntFromJson)
    int? patientsAdded,
    @JsonKey(name: 'all_patients_added', fromJson: _flexibleIntFromJson)
    int? allPatientsAdded,
    @JsonKey(name: 'outcomes_submitted', fromJson: _flexibleIntFromJson)
    int? outcomesSubmitted,
    @JsonKey(
      name: 'points_earned',
      readValue: _readPointsEarned,
      fromJson: _flexibleIntFromJson,
    )
    int? pointsEarned,
  }) = _WeekRecapModel;

  factory WeekRecapModel.fromJson(Map<String, dynamic> json) =>
      _$WeekRecapModelFromJson(json);
}

@freezed
abstract class PatientHomeDataModel with _$PatientHomeDataModel {
  const factory PatientHomeDataModel({
    int? id,
    String? name,
    String? hospital,
    @JsonKey(fromJson: _flexibleNumFromJson) num? age,
    @JsonKey(fromJson: _flexibleNumFromJson) num? egfr,
    @JsonKey(name: 'egfr_previous', fromJson: _flexibleNumFromJson)
    num? egfrPrevious,
    @JsonKey(name: 'egfr_delta', fromJson: _flexibleNumFromJson) num? egfrDelta,

    /// v4: the day of the last eGFR, and its creatinine (mg/dL).
    @JsonKey(name: 'egfr_date') String? egfrDate,
    @JsonKey(fromJson: _flexibleNumFromJson) num? creatinine,

    /// v4 consultations: `male` / `female`, and the registries with their
    /// recorded stage ("CKD · G4").
    String? gender,
    List<String>? registries,
    @JsonKey(fromJson: _flexibleNumFromJson) num? bmi,
    @JsonKey(name: 'updated_at') String? updatedAt,
    DoctorModel? doctor,
    SectionHomeDataModel? sections,
    @JsonKey(name: 'sections_completed') int? sectionsCompleted,
    @JsonKey(name: 'sections_total') int? sectionsTotal,
    @JsonKey(name: 'sections_last_updated_at') String? sectionsLastUpdatedAt,
    @JsonKey(name: 'next_section') NextSectionModel? nextSection,

    /// v4 completeness (absent on v3, so nothing new shows there).
    @JsonKey(name: 'missing_count', fromJson: _flexibleIntFromJson)
    int? missingCount,
    @JsonKey(name: 'minimum_complete', fromJson: _flexibleBoolFromJson)
    bool? minimumComplete,
    @JsonKey(name: 'percent', fromJson: _flexibleNumFromJson)
    num? completenessPercent,
    @JsonKey(name: 'follow_up_date') String? followUpDate,
    @JsonKey(name: 'follow_up_due', fromJson: _flexibleBoolFromJson)
    bool? followUpDue,
  }) = _PatientHomeDataModel;
  factory PatientHomeDataModel.fromJson(Map<String, dynamic> json) =>
      _$PatientHomeDataModelFromJson(json);
}

@freezed
abstract class NextSectionModel with _$NextSectionModel {
  const factory NextSectionModel({
    int? id,
    String? name,
  }) = _NextSectionModel;

  factory NextSectionModel.fromJson(Map<String, dynamic> json) =>
      _$NextSectionModelFromJson(json);
}

@freezed
abstract class SectionHomeDataModel with _$SectionHomeDataModel {
  const factory SectionHomeDataModel({
    @JsonKey(name: 'patient_id') int? patientId,
    @JsonKey(name: 'submit_status', fromJson: _flexibleBoolFromJson)
    bool? submitStatus,
    @JsonKey(name: 'outcome_status', fromJson: _flexibleBoolFromJson)
    bool? outcomeStatus,

    /// v4: `draft`, `submitted` or `follow_up_due`; null from an older server.
    @JsonKey(name: 'case_status') String? caseStatus,

    /// v4: submitted without its outcome.
    @JsonKey(name: 'outcome_missing', fromJson: _flexibleBoolFromJson)
    bool? outcomeMissing,
  }) = _SectionHomeDataModel;
  factory SectionHomeDataModel.fromJson(Map<String, dynamic> json) =>
      _$SectionHomeDataModelFromJson(json);
}

@freezed
abstract class HomeActivityModel with _$HomeActivityModel {
  const factory HomeActivityModel({
    int? id,
    HomeActivityActorModel? actor,
    String? verb,
    HomeActivityTargetModel? target,
    String? at,
    bool? read,
  }) = _HomeActivityModel;

  factory HomeActivityModel.fromJson(Map<String, dynamic> json) =>
      _$HomeActivityModelFromJson(json);
}

@freezed
abstract class HomeActivityActorModel with _$HomeActivityActorModel {
  const factory HomeActivityActorModel({
    int? id,
    @JsonKey(name: 'name') String? firstName,
    @JsonKey(name: 'lname') String? lastName,
    String? image,
    String? avatar,
    String? isSyndicateCardRequired,
  }) = _HomeActivityActorModel;

  factory HomeActivityActorModel.fromJson(Map<String, dynamic> json) =>
      _$HomeActivityActorModelFromJson(json);
}

@freezed
abstract class HomeActivityTargetModel with _$HomeActivityTargetModel {
  const factory HomeActivityTargetModel({
    @JsonKey(name: 'patient_id') int? patientId,
    @JsonKey(name: 'type_id') int? typeId,
    String? content,
    @JsonKey(name: 'localization_key') String? localizationKey,
    @JsonKey(name: 'localization_params')
    Map<String, dynamic>? localizationParams,
  }) = _HomeActivityTargetModel;

  factory HomeActivityTargetModel.fromJson(Map<String, dynamic> json) =>
      _$HomeActivityTargetModelFromJson(json);
}
