// ignore_for_file: invalid_annotation_target
import 'package:egy_akin/exports.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
part 'get_group_members_model_response.freezed.dart';
part 'get_group_members_model_response.g.dart';

@freezed
abstract class GetGroupMembersModelResponse with _$GetGroupMembersModelResponse {
  const factory GetGroupMembersModelResponse({
    GetGroupMembersDataModelResponse? data,
  }) = _GetGroupMembersModelResponse;
  factory GetGroupMembersModelResponse.fromJson(Map<String, dynamic> json) =>
      _$GetGroupMembersModelResponseFromJson(json);
}

@freezed
abstract class GetGroupMembersDataModelResponse with _$GetGroupMembersDataModelResponse {
  const factory GetGroupMembersDataModelResponse({
    MembersDataModelResponse? members,
    @JsonKey(name: 'pending_invitations') List<DoctorModel>? pendingInvitations,
  }) = _GetGroupMembersDataModelResponse;
  factory GetGroupMembersDataModelResponse.fromJson(
          Map<String, dynamic> json) =>
      _$GetGroupMembersDataModelResponseFromJson(json);
}

@freezed
abstract class MembersDataModelResponse with _$MembersDataModelResponse {
  const factory MembersDataModelResponse({
    @JsonKey(name: 'current_page') int? currentPage,
    List<DoctorModel>? data,
    @JsonKey(name: 'first_page_url') String? firstPageUrl,
    int? from,
    @JsonKey(name: 'last_page') int? lastPage,
    @JsonKey(name: 'last_page_url') String? lastPageUrl,
    List<Link>? links,
    @JsonKey(name: 'next_page_url') String? nextPageUrl,
    String? path,
    int? perPage,
    @JsonKey(name: 'prev_page_url') String? prevPageUrl,
    int? to,
    int? total,
  }) = _MembersDataModelResponse;
  factory MembersDataModelResponse.fromJson(Map<String, dynamic> json) =>
      _$MembersDataModelResponseFromJson(json);
}
