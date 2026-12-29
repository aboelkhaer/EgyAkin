import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/show_single_feed/domain/usecases/get_post_by_id_usecase.dart';
import 'package:egy_akin/features/v4_cases/data/cases_api.dart';
import 'package:flutter_test/flutter_test.dart';

import '../v4_cases/cases_harness.dart';

const _reason =
    'This text has a word that is not allowed in the community: "example". '
    'Please change it and send again.';

class _Comments extends Fake implements GetCommentsInCommunityUsecase {
  @override
  Future<Either<Failure, GetCommentsInCommunityModelResponse>> execute(
    GetCommentsInCommunityUsecaseInput input,
  ) async => const Right(
    GetCommentsInCommunityModelResponse(
      data: PostCommentsData(currentPage: 1, lastPage: 1, data: []),
    ),
  );
}

class _RefusedComment extends Fake
    implements CreateCommentOnPostInCommunityUsecase {
  @override
  Future<Either<Failure, CreateCommentOnPostInCommunityModelResponse>> execute(
    CreateCommentOnPostInCommunityUsecaseInput input,
  ) async => Left(Failure(422, _reason));
}

class _RefusedReply extends Fake
    implements CreateReplyOnCommentInCommunityUsecase {
  final parents = <int?>[];

  @override
  Future<Either<Failure, CreateReplyOnCommentInCommunityModelResponse>> execute(
    CreateReplyOnCommentInCommunityUsecaseInput input,
  ) async {
    parents.add(input.parentId);
    return Left(Failure(422, _reason));
  }
}

class _RefusedPost extends Fake
    implements CreatePostWithTextInCommunityUsecase {
  @override
  Future<Either<Failure, CreatePostInCommunityModelResponse>> execute(
    CreatePostWithTextInCommunityUsecaseInput input,
  ) async => Left(Failure(422, _reason));
}

class _Like extends Fake
    implements AddLikeOrUnlikeOnCommentInCommunityUsecase {}

class _Delete extends Fake implements DeleteCommentOnPostInCommunityUsecase {}

class _Post extends Fake implements GetPostByIdUsecase {}

class _Image extends Fake implements CreatePostWithImageInCommunityUsecase {}

class _EditImage extends Fake implements EditPostWithImageInCommunityUsecase {}

class _EditText extends Fake implements EditPostWithTextInCommunityUsecase {}

const _post = PostCommunityModel(
  id: 512,
  content: 'A plain post, not a case.',
  mediaPath: [],
  likesCount: 0,
  commentsCount: 0,
  isLiked: false,
  isSaved: false,
  doctor: DoctorModel(id: 71),
);

void main() {
  setUp(() {
    sl.registerSingleton<CasesApi>(FakeCasesApi());
    PermissionHelper.setGrantedForTest(AppPermissions.values.toSet());
  });
  tearDown(() async {
    PermissionHelper.setGrantedForTest(const {});
    await sl.unregister<CasesApi>();
  });

  // The app drops a message that comes within a few real seconds of another,
  // so only the first test of this file can look at the message itself.
  testWidgets('a refused post keeps its words and says why', (tester) async {
    final cubit = CreatePostInCommunityCubit(
      _Image(),
      _RefusedPost(),
      _EditImage(),
      _EditText(),
    );
    addTearDown(cubit.close);
    await pumpCases(
      tester,
      const CreatePostInCommunityScreen(
        currentDoctorModel: doctor,
        homeDataModel: home,
      ),
      size: const Size(390, 844),
      settle: false,
      providers: [BlocProvider<CreatePostInCommunityCubit>.value(value: cubit)],
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(find.byType(TextField).first, 'An example text');
    await tester.pump();
    final context = tester.element(find.byType(CreatePostInCommunityScreen));
    await cubit.submitPost(context, null, null);
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text(_reason), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      'An example text',
    );
    await tester.pump(const Duration(seconds: 6));
  });

  for (final size in const [Size(390, 844), Size(1200, 900)]) {
    for (final reply in [false, true]) {
      testWidgets(
        '${size.width.toInt()}: a refused ${reply ? 'reply' : 'comment'} on '
        'a plain post comes back to be corrected',
        (tester) async {
          final replies = _RefusedReply();
          final cubit = ShowSingleFeedCubit(
            _Comments(),
            _Like(),
            _RefusedComment(),
            _Delete(),
            replies,
            _Post(),
          );
          addTearDown(cubit.close);
          await pumpCases(
            tester,
            const ShowSingleFeedScreen(
              homeDataModel: home,
              currentDoctorModel: doctor,
              feed: _post,
              showPostFrom: 'community',
            ),
            size: size,
            settle: false,
            providers: [BlocProvider<ShowSingleFeedCubit>.value(value: cubit)],
          );
          await tester.pump(const Duration(seconds: 1));
          await tester.pump(const Duration(seconds: 1));
          if (reply) {
            cubit.commentToReply = const CommentModelInCommunity(
              id: 9,
              feedPostId: 512,
              comment: 'First',
            );
          }

          final field = find.descendant(
            of: find.byType(WriteCommentInCommunity),
            matching: find.byType(TextField),
          );
          await tester.enterText(field, 'An example text');
          await tester.pump();
          await tester.tap(
            find.descendant(
              of: find.byType(WriteCommentInCommunity),
              matching: find.byIcon(Icons.send_rounded),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));

          expect(
            tester.widget<TextField>(field).controller!.text,
            'An example text',
          );
          expect(replies.parents, reply ? [9] : isEmpty);
          expect(cubit.commentToReply?.id, reply ? 9 : null);
          await tester.pump(const Duration(seconds: 6));
        },
      );
    }
  }

  testWidgets('the comment box rides the keyboard down to its place', (
    tester,
  ) async {
    final cubit = ShowSingleFeedCubit(
      _Comments(),
      _Like(),
      _RefusedComment(),
      _Delete(),
      _RefusedReply(),
      _Post(),
    );
    addTearDown(cubit.close);
    await pumpCases(
      tester,
      const ShowSingleFeedScreen(
        homeDataModel: home,
        currentDoctorModel: doctor,
        feed: _post,
        showPostFrom: 'community',
      ),
      size: const Size(390, 844),
      settle: false,
      providers: [BlocProvider<ShowSingleFeedCubit>.value(value: cubit)],
    );
    tester.view.viewPadding = const FakeViewPadding(bottom: 34);
    Future<void> keyboard(double height) async {
      tester.view.viewInsets = FakeViewPadding(bottom: height);
      tester.view.padding = FakeViewPadding(
        bottom: (34 - height).clamp(0, 34).toDouble(),
      );
      await tester.pump();
    }

    await keyboard(0);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    final box = find.byType(WriteCommentInCommunity);
    final field = find.descendant(of: box, matching: find.byType(TextField));
    double bottom() => tester.getRect(field).bottom;
    double shown() => tester
        .widget<Opacity>(
          find.descendant(of: box, matching: find.byType(Opacity)).first,
        )
        .opacity;
    final rest = bottom();

    cubit.commentFocusNode.requestFocus();
    await tester.pump();
    await keyboard(300);
    expect(bottom(), rest - 266);

    cubit.commentFocusNode.unfocus();
    await tester.pump();
    var last = bottom();
    for (final height in [300.0, 150.0, 40.0, 20.0, 0.0]) {
      await keyboard(height);
      expect(shown(), 1);
      expect(bottom(), inInclusiveRange(last, rest));
      last = bottom();
    }
    expect(bottom(), rest);
  });
}
