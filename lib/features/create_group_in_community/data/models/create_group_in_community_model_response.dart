// ignore_for_file: invalid_annotation_target
import 'package:egy_akin/features/community/data/models/get_groups_tab_model_response.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_group_in_community_model_response.freezed.dart';
part 'create_group_in_community_model_response.g.dart';

@freezed
abstract class CreateGroupInCommunityModelResponse
    with _$CreateGroupInCommunityModelResponse {
  const factory CreateGroupInCommunityModelResponse({
    String? message,

    /// The new group.
    GroupModel? data,
  }) = _CreateGroupInCommunityModelResponse;
  factory CreateGroupInCommunityModelResponse.fromJson(
          Map<String, dynamic> json) =>
      _$CreateGroupInCommunityModelResponseFromJson(json);
}
