import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/show_single_feed/domain/usecases/get_post_by_id_usecase.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/desktop/desktop_single_post.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

class _Comments extends Fake implements GetCommentsInCommunityUsecase {
  int calls = 0;

  @override
  Future<Either<Failure, GetCommentsInCommunityModelResponse>> execute(
    GetCommentsInCommunityUsecaseInput input,
  ) async {
    calls++;
    return const Right(
      GetCommentsInCommunityModelResponse(
        data: PostCommentsData(currentPage: 1, lastPage: 1, data: []),
      ),
    );
  }
}

class _Like extends Fake
    implements AddLikeOrUnlikeOnCommentInCommunityUsecase {}

class _Create extends Fake implements CreateCommentOnPostInCommunityUsecase {}

class _Delete extends Fake implements DeleteCommentOnPostInCommunityUsecase {}

class _Reply extends Fake implements CreateReplyOnCommentInCommunityUsecase {}

class _Vote extends Fake implements AddVoteAndUnvoteUsecase {}

class _Option extends Fake implements AddOptionOnPollUsecase {}

class _Post extends Fake implements GetPostByIdUsecase {}

const _feed = PostCommunityModel(
  id: 5,
  content: 'Would you stop the MRA?',
  doctor: DoctorModel(id: 9, firstName: 'Sara', lastName: 'Elhosary'),
);

Future<_Comments> _pump(WidgetTester tester, {bool darkRtl = false}) async {
  final comments = _Comments();
  final cubit = ShowSingleFeedCubit(
    comments,
    _Like(),
    _Create(),
    _Delete(),
    _Reply(),
    _Vote(),
    _Option(),
    _Post(),
  );
  addTearDown(cubit.close);
  await pumpDesktop(
    tester,
    const ShowSingleFeedScreen(
      homeDataModel: HomeModelResponse(verified: true),
      currentDoctorModel: DoctorModel(id: 7),
      feed: _feed,
      showPostFrom: 'community',
    ),
    providers: [BlocProvider<ShowSingleFeedCubit>.value(value: cubit)],
    dark: darkRtl,
    rtl: darkRtl,
  );
  return comments;
}

void main() {
  testWidgets('post page: comments beside the post on wide windows', (
    tester,
  ) async {
    final comments = await _pump(tester);
    expect(find.byType(DesktopSinglePost), findsOneWidget);
    expect(comments.calls, 1);
    expect(
      find.textContaining('Would you stop', findRichText: true),
      findsWidgets,
    );
    expect(find.byType(WriteCommentInCommunity), findsOneWidget);

    final post = tester.getRect(find.byType(FeedContentInCommunity));
    final list = tester.getRect(find.byType(CommentsInCommunity));
    if (desktopWidths.currentValue! >= 1100) {
      expect(list.left, greaterThan(post.right));
    } else {
      expect(list.top, greaterThanOrEqualTo(post.bottom));
    }
    // Someone else's post: Report and Block, no Edit or Delete.
    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.reportPost), findsOneWidget);
    expect(find.text(AppStrings.blockThisDoctor), findsOneWidget);
    expect(find.text(AppStrings.edit), findsNothing);
    expect(find.text(AppStrings.delete), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('post page: the breadcrumb goes back', (tester) async {
    await _pump(tester);
    expect(find.text(AppStrings.community), findsOneWidget);
    expect(find.byType(AppPageHeader), findsOneWidget);
  });

  testWidgets('dark RTL: the post page builds', (tester) async {
    await _pump(tester, darkRtl: true);
    await tester.pump();
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);
}
