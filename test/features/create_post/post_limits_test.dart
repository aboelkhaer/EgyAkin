import 'dart:io';

import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/create_post_in_community/presentation/cubit/create_post_in_community_state.dart';
import 'package:egy_akin/features/create_post_in_community/presentation/post_limits.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

class _TextPost extends Fake implements CreatePostWithTextInCommunityUsecase {
  _TextPost(this.failure);
  final Failure failure;

  @override
  Future<Either<Failure, CreatePostInCommunityModelResponse>> execute(
    CreatePostWithTextInCommunityUsecaseInput input,
  ) async => Left(failure);
}

class _ImagePost extends Fake implements CreatePostWithImageInCommunityUsecase {
  int sent = 0;

  @override
  Future<Either<Failure, CreatePostInCommunityModelResponse>> execute(
    CreatePostWithImageInCommunityUsecaseInput input,
  ) async {
    sent++;
    return Left(Failure(500, 'Failed to create post'));
  }
}

class _EditImage extends Fake implements EditPostWithImageInCommunityUsecase {}

class _EditText extends Fake implements EditPostWithTextInCommunityUsecase {}

void main() {
  late Directory folder;
  late _ImagePost images;

  CreatePostInCommunityCubit cubitFor(Failure failure) =>
      CreatePostInCommunityCubit(
        images,
        _TextPost(failure),
        _EditImage(),
        _EditText(),
      );

  String messageOf(CreatePostInCommunityCubit cubit) => cubit.state.maybeWhen(
    orElse: () => '',
    loaded: (_, __, ___, ____, _____, message) => message,
  );

  File picture(String name, int bytes) =>
      File('${folder.path}/$name')
        ..createSync()
        ..openSync(mode: FileMode.write).truncateSync(bytes);

  setUp(() {
    folder = Directory.systemTemp.createTempSync('post_limits');
    images = _ImagePost();
    addTearDown(() => folder.deleteSync(recursive: true));
  });

  test('a fault of the server says one line and keeps the text', () async {
    for (final failure in [
      Failure(500, 'Failed to create post'),
      Failure(500, AppStrings.defaultError),
      Failure(ResponseCode.defaultError, AppStrings.defaultError),
    ]) {
      final cubit = cubitFor(failure)..postContent = 'AKI after contrast';
      addTearDown(cubit.close);
      await cubit.createPostWithTextInCommunity(null, null);
      expect(messageOf(cubit), AppStrings.postNotSaved);
      expect(cubit.postContent, 'AKI after contrast');
    }
  });

  test('a reason the doctor can act on is said as it is', () {
    expect(
      PostLimits.notSaved(Failure(422, 'The text is too long.')),
      'The text is too long.',
    );
    expect(
      PostLimits.notSaved(DataSource.noInternetConnection.getFailure()),
      AppStrings.noInternetError,
    );
    expect(
      PostLimits.notSaved(Failure(413, AppStrings.defaultError)),
      AppStrings.picturesTooLargeTogether,
    );
  });

  test('a picture over the limit is named before anything is sent', () async {
    final cubit = cubitFor(Failure(500, ''))
      ..uploadMode = PostImageUploadMode.fullQuality
      ..postContent = 'Scan'
      ..imagesPicked = [picture('scan.jpg', 21 * 1024 * 1024)];
    addTearDown(cubit.close);
    await cubit.createPostWithImageInCommunity(null);
    expect(images.sent, 0);
    expect(messageOf(cubit), contains('scan.jpg'));
    expect(cubit.imagesPicked, hasLength(1));
    expect(cubit.postContent, 'Scan');

    cubit.imagesPicked = [picture('small.jpg', 1024)];
    await cubit.createPostWithImageInCommunity(null);
    expect(images.sent, 1);
    expect(messageOf(cubit), AppStrings.postNotSaved);
    expect(cubit.imagesPicked, hasLength(1));
  });

  test('pictures over ten are left out and it is said', () {
    List<XFile> picked(int count) =>
        List.generate(count, (i) => XFile('${folder.path}/$i.jpg'));
    final cubit = cubitFor(Failure(500, ''));
    addTearDown(cubit.close);

    cubit.addPictures(picked(8));
    expect(cubit.imagesPicked, hasLength(8));
    expect(messageOf(cubit), '');

    cubit.addPictures(picked(3));
    expect(cubit.imagesPicked, hasLength(PostLimits.pictures));
    expect(messageOf(cubit), isNotEmpty);
  });

  test('the pictures already in an edited post count', () {
    final cubit = cubitFor(Failure(500, ''))
      ..emitLoadedStateForEditPost(
        PostCommunityModel(mediaPath: List.filled(9, 'https://x/p.jpg')),
      )
      ..addPictures([XFile('a.jpg'), XFile('b.jpg')]);
    addTearDown(cubit.close);
    expect(cubit.imagesPicked, hasLength(1));
    expect(messageOf(cubit), isNotEmpty);
  });
}
