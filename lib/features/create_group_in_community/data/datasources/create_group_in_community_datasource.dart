import 'dart:io';

import '../../../../exports.dart';

abstract class CreateGroupInCommunityDatasource {
  Future<CreateGroupInCommunityModelResponse> createGroupInCommunity(
    File? headerImage,
    File? groupImage,
    String name,
    String? description,
    String privacy,
  );
  Future<UpdateGroupInCommunityModelResponse> updateGroupTextsInCommunity(
    String groupId,
    String name,
    String? description,
    String privacy,
  );
  Future<UpdateGroupInCommunityModelResponse> updateGroupHeaderImageInCommunity(
    String groupId,
    File? headerImage,
    String name,
    String? description,
    String privacy,
  );
  Future<UpdateGroupInCommunityModelResponse> updateGroupImageInCommunity(
    String groupId,
    File? groupImage,
    String name,
    String? description,
    String privacy,
  );
  Future<UpdateGroupInCommunityModelResponse>
      updateGroupWithHeaderAndGroupImageInCommunity(
    String groupId,
    File groupImage,
    File headerImage,
    String name,
    String? description,
    String privacy,
  );
}

class CreateGroupInCommunityDatasourceImpl
    implements CreateGroupInCommunityDatasource {
  final ApiServices _apiServices;

  CreateGroupInCommunityDatasourceImpl(this._apiServices);

  @override
  Future<CreateGroupInCommunityModelResponse> createGroupInCommunity(
      File? headerImage,
      File? groupImage,
      String name,
      String? description,
      String privacy) async {
    return await _apiServices.createGroupInCommunity(
      name,
      headerImage == null ? null : await LocalFiles.toMultipart(headerImage),
      groupImage == null ? null : await LocalFiles.toMultipart(groupImage),
      description!,
      privacy,
    );
  }

  @override
  Future<UpdateGroupInCommunityModelResponse> updateGroupHeaderImageInCommunity(
      String groupId,
      File? headerImage,
      String name,
      String? description,
      String privacy) async {
    return await _apiServices.updateGroupHeaderImageInCommunity(groupId, name,
        await LocalFiles.toMultipart(headerImage!), description!, privacy);
  }

  @override
  Future<UpdateGroupInCommunityModelResponse> updateGroupImageInCommunity(
      String groupId,
      File? groupImage,
      String name,
      String? description,
      String privacy) async {
    return await _apiServices.updateGroupImageInCommunity(groupId, name,
        await LocalFiles.toMultipart(groupImage!), description!, privacy);
  }

  @override
  Future<UpdateGroupInCommunityModelResponse> updateGroupTextsInCommunity(
      String groupId, String name, String? description, String privacy) async {
    return await _apiServices.updateGroupTextsInCommunity(
        groupId, name, description!, privacy);
  }

  @override
  Future<UpdateGroupInCommunityModelResponse>
      updateGroupWithHeaderAndGroupImageInCommunity(
          String groupId,
          File groupImage,
          File headerImage,
          String name,
          String? description,
          String privacy) async {
    return await _apiServices.updateGroupWithHeaderAndGroupImageInCommunity(
        groupId,
        name,
        await LocalFiles.toMultipart(groupImage),
        await LocalFiles.toMultipart(headerImage),
        description!,
        privacy);
  }
}
