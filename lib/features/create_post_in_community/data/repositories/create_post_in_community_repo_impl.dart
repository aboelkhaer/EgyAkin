
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../exports.dart';
import '../../../community/data/community_media_files.dart';

class CreatePostInCommunityRepositoryImpl
    extends CreatePostInCommunityRepository {
  final CreatePostInCommunityDatasource createPostInCommunityDatasource;
  final NetworkInfo networkInfo;

  CreatePostInCommunityRepositoryImpl(
      this.createPostInCommunityDatasource, this.networkInfo);

  @override
  Future<Either<Failure, CreatePostInCommunityModelResponse>>
      createPostWithImageInCommunity(
          {required List<MultipartFile> images,
          required String? postContent,
          required String mediaType,
          required String visibility,
          required String? groupId,
          CommunityUpload upload = CommunityUpload.none}) async {
    if (await networkInfo.isConnected) {
      try {
        await Future.delayed(const Duration(
            milliseconds: AppStrings.delayForAPIRequestInMilliseconds));
        final response = await createPostInCommunityDatasource
            .createPostWithImageInCommunity(
          images: images,
          postContent: postContent,
          mediaType: mediaType,
          visibility: visibility,
          groupId: groupId,
          upload: upload,
        );
        return Right(response);
      } catch (error) {
        debugPrint(error.toString());
        return Left(ErrorHandler.handle(error).failure);
      }
    }
    return Left(DataSource.noInternetConnection.getFailure());
  }

  @override
  Future<Either<Failure, CreatePostInCommunityModelResponse>>
      createPostWithTextInCommunity({
    required String postContent,
    required String? mediaType,
    required String visibility,
    required String? groupId,
    required PollModel? pollModel,
    CommunityUpload upload = CommunityUpload.none,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        await Future.delayed(const Duration(
            milliseconds: AppStrings.delayForAPIRequestInMilliseconds));
        final response =
            await createPostInCommunityDatasource.createPostWithTextInCommunity(
          postContent: postContent,
          mediaType: mediaType,
          visibility: visibility,
          groupId: groupId,
          pollModel: pollModel,
          upload: upload,
        );
        return Right(response);
      } catch (error) {
        debugPrint(error.toString());
        return Left(ErrorHandler.handle(error).failure);
      }
    }
    return Left(DataSource.noInternetConnection.getFailure());
  }

  @override
  Future<Either<Failure, EditPostInCommunityModelResponse>>
      editPostWithImageInCommunity({
    required List<MultipartFile> images,
    required String? postContent,
    required String mediaType,
    required String visibility,
    required String? groupId,
    required String postId,
    required List<String> existingMediaPath,
    CommunityUpload upload = CommunityUpload.none,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        await Future.delayed(const Duration(
            milliseconds: AppStrings.delayForAPIRequestInMilliseconds));

        final response =
            await createPostInCommunityDatasource.editPostWithImageInCommunity(
          images: images,
          postContent: postContent,
          mediaType: mediaType,
          visibility: visibility,
          groupId: groupId,
          postId: postId,
          existingMediaPath:
              existingMediaPath, // Let the datasource handle encoding
          upload: upload,
        );
        return Right(response);
      } catch (error) {
        debugPrint(error.toString());
        return Left(ErrorHandler.handle(error).failure);
      }
    }
    return Left(DataSource.noInternetConnection.getFailure());
  }

  MultipartFile stringToMultipart(String value) {
    return MultipartFile.fromString(value);
  }

  @override
  Future<Either<Failure, EditPostInCommunityModelResponse>>
      editPostWithTextInCommunity({
    required String postContent,
    required String? mediaType,
    required String visibility,
    required String? groupId,
    required String postId,
    required PollModel? pollModel,
    CommunityUpload upload = CommunityUpload.none,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        await Future.delayed(const Duration(
            milliseconds: AppStrings.delayForAPIRequestInMilliseconds));
        final response =
            await createPostInCommunityDatasource.editPostWithTextInCommunity(
          postContent: postContent,
          mediaType: mediaType,
          visibility: visibility,
          groupId: groupId,
          postId: postId,
          pollModel: pollModel,
          upload: upload,
        );
        return Right(response);
      } catch (error) {
        debugPrint(error.toString());
        return Left(ErrorHandler.handle(error).failure);
      }
    }
    return Left(DataSource.noInternetConnection.getFailure());
  }
}
