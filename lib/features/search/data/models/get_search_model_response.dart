// ignore_for_file: invalid_annotation_target

import 'package:egy_akin/features/all_doctors_patients/data/models/patient_sort_models.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../exports.dart';
part 'get_search_model_response.freezed.dart';
part 'get_search_model_response.g.dart';

@freezed
abstract class GetSearchModelResponse with _$GetSearchModelResponse {
  const factory GetSearchModelResponse({
    bool? value,
    @JsonKey(name: 'sort_options') List<SortOptionModelResponse>? sortOptions,
    @JsonKey(name: 'sort') AppliedSortModelResponse? sort,
    GetSearchDataModelResponse? data,
  }) = _GetSearchModelResponse;
  factory GetSearchModelResponse.fromJson(Map<String, dynamic> json) =>
      _$GetSearchModelResponseFromJson(json);
}

@freezed
abstract class GetSearchDataModelResponse with _$GetSearchDataModelResponse {
  const factory GetSearchDataModelResponse({
    List<PatientHomeDataModel>? patients,
    List<SearchDataForDosesModelResponse>? doses,
    /// Colleagues whose name matches; only the v4 search sends them.
    List<DoctorModel>? doctors,
  }) = _GetSearchDataModelResponse;
  factory GetSearchDataModelResponse.fromJson(Map<String, dynamic> json) =>
      _$GetSearchDataModelResponseFromJson(json);
}

@freezed
abstract class SearchDataForDosesModelResponse with _$SearchDataForDosesModelResponse {
  const factory SearchDataForDosesModelResponse({
    int? id,
    String? title,
    String? description,
    String? dose,
    @JsonKey(name: 'created_at') String? createdAt,

    /// The doctor's own dose (v4): only they see it. The shared ones say
    /// nothing here.
    @Default(false) bool mine,

    /// Where the doctor's suggestion stands: own, suggested, added, sent_back.
    String? status,
    @JsonKey(name: 'review_note') String? reviewNote,
  }) = _SearchDataForDosesModelResponse;
  factory SearchDataForDosesModelResponse.fromJson(Map<String, dynamic> json) =>
      _$SearchDataForDosesModelResponseFromJson(json);
}
