import 'package:dartz/dartz.dart' show Either, Right;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat/data/services/chat_block_service.dart';
import 'package:egy_akin/features/community_moderation/presentation/community_moderation.dart';
import 'package:egy_akin/features/show_single_feed/domain/usecases/get_post_by_id_usecase.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/reply_widget_in_community.dart';
import 'package:flutter_test/flutter_test.dart';

import 'moderation_harness.dart';

const _me = DoctorModel(id: 7, firstName: 'Me', lastName: 'Myself');
const _sara = DoctorModel(id: 8, firstName: 'Sara', lastName: 'Adel');
const _omar = DoctorModel(id: 9, firstName: 'Omar', lastName: 'Fathy');
const _home = HomeModelResponse(verified: true);
const _admin = HomeModelResponse(verified: true, role: AppStrings.roleAdmin);

PostCommunityModel _post(int id, DoctorModel by, {int? comments}) =>
    PostCommunityModel(
      id: id,
      content: 'Post $id',
      isLiked: false,
      isSaved: false,
      commentsCount: comments,
      doctor: by,
    );

/// Page 1 is whatever [pages] says for that call.
class _Feeds extends Fake implements GetAllFeedsUsecase {
  _Feeds(this.pages, {this.lastPage = 1});

  final List<List<PostCommunityModel>> pages;
  final int lastPage;
  int calls = 0;

  @override
  Future<Either<Failure, GetPostsCommunityModelResponse>> execute(
    int input,
  ) async => Right(
    GetPostsCommunityModelResponse(
      data: GetPostsCommunityDataModelResponse(
        data: pages[calls++],
        lastPage: lastPage,
      ),
    ),
  );
}

class _Saved extends Fake implements GetSavedPostsUsecase {
  _Saved(this.posts);

  final List<PostCommunityModel> posts;

  @override
  Future<Either<Failure, GetSavedPostsModelResponse>> execute(
    GetSavedPostsUsecaseInput input,
  ) async => Right(
    GetSavedPostsModelResponse(
      data: GetPostsCommunityDataModelResponse(data: posts),
    ),
  );
}

class _Comments extends Fake implements GetCommentsInCommunityUsecase {
  _Comments(this.comments);

  final List<CommentModelInCommunity> comments;

  @override
  Future<Either<Failure, GetCommentsInCommunityModelResponse>> execute(
    GetCommentsInCommunityUsecaseInput input,
  ) async => Right(
    GetCommentsInCommunityModelResponse(
      data: PostCommentsData(currentPage: 1, lastPage: 1, data: comments),
    ),
  );
}

class _Like extends Fake implements AddLikeOnPostUsecase {}

class _Save extends Fake implements SaveOrUnsavePostUsecase {}

class _Delete extends Fake implements DeletePostInFeedsUsecase {}

class _Vote extends Fake implements AddVoteAndUnvoteUsecase {}

class _Option extends Fake implements AddOptionOnPollUsecase {}

class _LikeComment extends Fake
    implements AddLikeOrUnlikeOnCommentInCommunityUsecase {}

class _CreateComment extends Fake
    implements CreateCommentOnPostInCommunityUsecase {}

class _DeleteComment extends Fake
    implements DeleteCommentOnPostInCommunityUsecase {}

class _Reply extends Fake implements CreateReplyOnCommentInCommunityUsecase {}

class _PostById extends Fake implements GetPostByIdUsecase {}

CommunityCubit _community(_Feeds feeds) =>
    CommunityCubit(feeds, _Like(), _Save(), _Delete(), _Vote(), _Option());

SavedPostsCubit _saved(List<PostCommunityModel> posts) => SavedPostsCubit(
  _Saved(posts),
  _Like(),
  _Save(),
  _Delete(),
  _Vote(),
  _Option(),
);

ShowSingleFeedCubit _single(List<CommentModelInCommunity> comments) =>
    ShowSingleFeedCubit(
      _Comments(comments),
      _LikeComment(),
      _CreateComment(),
      _DeleteComment(),
      _Reply(),
      _Vote(),
      _Option(),
      _PostById(),
    );

List<int?> _ids(CommunityCubit cubit) => cubit.state.maybeWhen(
  loaded: (response, _, __, ___, ____, _____) => [
    for (final post in response.data!.data!) post.id,
  ],
  orElse: () => const [],
);

/// A feed screen: the cards of whatever [cubit] holds.
Widget _feedPage(HomeModelResponse home) => Scaffold(
  body: BlocBuilder<CommunityCubit, CommunityState>(
    builder: (context, state) => ListView(
      children: state.maybeWhen(
        loaded: (response, _, __, ___, ____, _____) => [
          for (final post in response.data!.data!)
            PostCard(
              key: ValueKey('post-${post.id}'),
              feed: post,
              homeDataModel: home,
              currentDoctorModel: _me,
              showPostFrom: 'feedsTab',
            ),
        ],
        orElse: () => const [],
      ),
    ),
  ),
);

Finder _menuOf(int postId) => find.descendant(
  of: find.byKey(ValueKey('post-$postId')),
  matching: find.byIcon(Icons.more_vert),
);

void main() {
  late FakeReportApi reports;
  late FakeBlockApi blocks;

  setUp(() => (reports, blocks) = registerModerationFakes());
  tearDown(() => sl.reset());

  Future<CommunityCubit> pumpFeed(
    WidgetTester tester, {
    HomeModelResponse home = _home,
  }) async {
    final cubit = _community(
      _Feeds([
        [_post(1, _sara), _post(2, _me), _post(3, _omar)],
      ]),
    );
    addTearDown(cubit.close);
    await cubit.getAllFeeds();
    await pumpPhone(
      tester,
      _feedPage(home),
      providers: [BlocProvider<CommunityCubit>.value(value: cubit)],
    );
    return cubit;
  }

  group('post menu', () {
    testWidgets("someone else's post: Report and Block only", (tester) async {
      await pumpFeed(tester);
      await tester.tap(_menuOf(1));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.reportPost), findsOneWidget);
      expect(find.text(AppStrings.blockThisDoctor), findsOneWidget);
      expect(find.text(AppStrings.edit), findsNothing);
      expect(find.text(AppStrings.delete), findsNothing);
    });

    testWidgets('own post: Edit and Delete only, as before', (tester) async {
      await pumpFeed(tester);
      await tester.tap(_menuOf(2));
      // The admin badge of Edit and Delete never stops moving.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(AppStrings.edit), findsOneWidget);
      expect(find.text(AppStrings.delete), findsOneWidget);
      expect(find.text(AppStrings.reportPost), findsNothing);
      expect(find.text(AppStrings.blockThisDoctor), findsNothing);
    });

    testWidgets("admin on someone else's post: all four", (tester) async {
      await pumpFeed(tester, home: _admin);
      await tester.tap(_menuOf(1));
      // The admin badge of Edit and Delete never stops moving.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      for (final label in [
        AppStrings.edit,
        AppStrings.delete,
        AppStrings.reportPost,
        AppStrings.blockThisDoctor,
      ]) {
        expect(find.text(label), findsOneWidget);
      }
    });

    testWidgets('the menu is there before the main feed has loaded', (
      tester,
    ) async {
      final cubit = _community(_Feeds(const []));
      addTearDown(cubit.close);
      await pumpPhone(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: PostCard(
              key: const ValueKey('post-1'),
              feed: _post(1, _sara),
              homeDataModel: _home,
              currentDoctorModel: _me,
              isGroupPosts: true,
              showPostFrom: 'groupDetails',
            ),
          ),
        ),
        providers: [BlocProvider<CommunityCubit>.value(value: cubit)],
      );
      await tester.tap(_menuOf(1));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.reportPost), findsOneWidget);
    });

    testWidgets('Report opens the sheet for that post', (tester) async {
      await pumpFeed(tester);
      await tester.tap(_menuOf(3));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.reportPost));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Spam or advertising'));
      await tester.pump();
      final send = find.byKey(const ValueKey('report-send'));
      await tester.ensureVisible(send);
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(reports.sent.single.$2, 3);
    });

    testWidgets('Block removes that doctor from the open feed', (tester) async {
      final cubit = await pumpFeed(tester);
      await tester.tap(_menuOf(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.blockThisDoctor));
      await tester.pumpAndSettle();
      await confirmBlock(tester);
      expect(blocks.blocked, [8]);
      expect(_ids(cubit), [2, 3]);
      expect(find.byKey(const ValueKey('post-1')), findsNothing);
      expect(find.text(AppStrings.doctorBlocked), findsOneWidget);
    });
  });

  group('open lists after a block', () {
    test('a block from a chat also cleans the feed and saved posts', () async {
      final feed = _community(
        _Feeds([
          [_post(1, _sara), _post(3, _omar)],
        ]),
      );
      final saved = _saved([_post(1, _sara), _post(4, _omar)]);
      addTearDown(feed.close);
      addTearDown(saved.close);
      await feed.getAllFeeds();
      await saved.getSavedPosts('7');
      await sl<ChatBlockService>().blockUser(8);
      await pumpEventQueue();
      expect(_ids(feed), [3]);
      expect(
        saved.state.maybeWhen(
          loaded: (r, _, __, ___, ____, _____, ______) => [
            for (final post in r.data!.data!) post.id,
          ],
          orElse: () => null,
        ),
        [4],
      );
    });

    test('a list left almost empty loads again when it has more', () async {
      final feeds = _Feeds([
        [_post(1, _sara), _post(2, _sara)],
        [_post(5, _omar)],
      ], lastPage: 3);
      final cubit = _community(feeds);
      addTearDown(cubit.close);
      await cubit.getAllFeeds();
      cubit.removeItemsOfDoctor(8);
      await pumpEventQueue();
      expect(feeds.calls, 2);
      expect(_ids(cubit), [5]);
    });

    test('a closed list ignores a later block', () async {
      final cubit = _community(
        _Feeds([
          [_post(1, _sara)],
        ]),
      );
      await cubit.getAllFeeds();
      await cubit.close();
      await sl<ChatBlockService>().blockUser(8);
      await pumpEventQueue();
      expect(_ids(cubit), [1]);
    });

    test('a failed block changes nothing', () async {
      blocks.fails = true;
      final cubit = _community(
        _Feeds([
          [_post(1, _sara)],
        ]),
      );
      addTearDown(cubit.close);
      await cubit.getAllFeeds();
      await sl<ChatBlockService>().blockUser(8);
      await pumpEventQueue();
      expect(_ids(cubit), [1]);
    });
  });

  group('post page', () {
    const saraReply = CommentModelInCommunity(
      id: 21,
      comment: 'Reply by Sara',
      parentId: 20,
      doctor: _sara,
    );
    const comments = [
      CommentModelInCommunity(id: 10, comment: 'By Sara', doctor: _sara),
      CommentModelInCommunity(
        id: 20,
        comment: 'By Omar',
        doctor: _omar,
        repliesCount: 1,
        replies: [saraReply],
      ),
      CommentModelInCommunity(id: 30, comment: 'By me', doctor: _me),
    ];

    test('a block drops comments and replies and lowers the count', () async {
      final cubit = _single(comments);
      addTearDown(cubit.close);
      await cubit.getCommentsInCommunity(
        '5',
        _post(5, _me, comments: 4),
        false,
      );
      await sl<ChatBlockService>().blockUser(8);
      await pumpEventQueue();
      cubit.state.maybeWhen(
        orElse: () => fail('not loaded'),
        loaded: (r, _, feed, __, ___, ____, _____, a, b, c, d, e) {
          expect(r.data!.data!.map((c) => c.id), [20, 30]);
          expect(r.data!.data!.first.replies, isEmpty);
          expect(r.data!.data!.first.repliesCount, 0);
          expect(feed.commentsCount, 2);
        },
      );
    });

    test('own comment has no target; a reply is reported as a comment', () {
      expect(ModerationTarget.ofComment(comments[2], _me), isNull);
      final target = ModerationTarget.ofComment(saraReply, _me)!;
      expect(target.type.wire, 'comment');
      expect(
        (target.id, target.authorId, target.authorName),
        (21, 8, 'Sara Adel'),
      );
    });

    /// Opens the page of [post] over a home page.
    Future<void> openPost(
      WidgetTester tester,
      PostCommunityModel post,
      ShowSingleFeedCubit cubit,
    ) async {
      addTearDown(cubit.close);
      await pumpPhone(tester, const Scaffold(body: Text('home')));
      navigatorKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => BlocProvider<ShowSingleFeedCubit>.value(
            value: cubit,
            child: ShowSingleFeedScreen(
              homeDataModel: _home,
              currentDoctorModel: _me,
              feed: post,
              showPostFrom: 'community',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('blocking the author leaves the page', (tester) async {
      await openPost(tester, _post(5, _sara), _single(const []));
      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.blockThisDoctor));
      await tester.pumpAndSettle();
      await confirmBlock(tester);
      expect(blocks.blocked, [8]);
      expect(find.byType(ShowSingleFeedScreen), findsNothing);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('a block made on a page above also removes the post page', (
      tester,
    ) async {
      await openPost(tester, _post(5, _sara), _single(const []));
      navigatorKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('chat')),
        ),
      );
      await tester.pumpAndSettle();
      await sl<ChatBlockService>().blockUser(8);
      await tester.pumpAndSettle();
      expect(find.text('chat'), findsOneWidget);
      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('blocking another doctor keeps the page', (tester) async {
      await openPost(tester, _post(5, _sara), _single(const []));
      await sl<ChatBlockService>().blockUser(9);
      await tester.pumpAndSettle();
      expect(find.byType(ShowSingleFeedScreen), findsOneWidget);
    });
  });

  group('comment menu', () {
    Future<void> pumpComment(
      WidgetTester tester,
      DoctorModel by, {
      HomeModelResponse home = _home,
      bool reply = false,
      DoctorModel postBy = _omar,
    }) async {
      final comment = CommentModelInCommunity(
        id: 10,
        comment: 'Text',
        doctor: by,
        replies: const [],
      );
      final cubit = _single([comment]);
      addTearDown(cubit.close);
      final post = _post(5, postBy);
      await cubit.getCommentsInCommunity('5', post, false);
      await pumpPhone(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: reply
                ? ReplyWidgetInCommunity(
                    replyModel: comment,
                    homeDataModel: home,
                    currentDoctorModel: _me,
                    commentModel: comment.copyWith(id: 11),
                    replyIndex: 0,
                    updatedFeed: post,
                  )
                : CommentWidgetInCommunity(
                    commentModel: comment,
                    homeDataModel: home,
                    currentDoctorModel: _me,
                    commentsResponse:
                        const GetCommentsInCommunityModelResponse(),
                    index: 0,
                    updatedFeed: post,
                  ),
          ),
        ),
        providers: [BlocProvider<ShowSingleFeedCubit>.value(value: cubit)],
      );
      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pumpAndSettle();
    }

    for (final reply in [false, true]) {
      final what = reply ? 'reply' : 'comment';

      testWidgets("someone else's $what: Report and Block", (tester) async {
        await pumpComment(tester, _sara, reply: reply);
        expect(find.text(AppStrings.reportComment), findsOneWidget);
        expect(find.text(AppStrings.blockThisDoctor), findsOneWidget);
        expect(find.text(AppStrings.delete), findsNothing);
      });

      testWidgets('own $what: Delete only', (tester) async {
        await pumpComment(tester, _me, reply: reply);
        expect(find.text(AppStrings.delete), findsOneWidget);
        expect(find.text(AppStrings.reportComment), findsNothing);
        expect(find.text(AppStrings.blockThisDoctor), findsNothing);
      });

      testWidgets("someone else's $what on my post: Delete too", (
        tester,
      ) async {
        await pumpComment(tester, _sara, postBy: _me, reply: reply);
        expect(find.text(AppStrings.delete), findsOneWidget);
        expect(find.text(AppStrings.reportComment), findsOneWidget);
      });

      testWidgets("admin on someone else's $what: all", (tester) async {
        await pumpComment(tester, _sara, home: _admin, reply: reply);
        expect(find.text(AppStrings.delete), findsOneWidget);
        expect(find.text(AppStrings.reportComment), findsOneWidget);
        expect(find.text(AppStrings.blockThisDoctor), findsOneWidget);
      });
    }
  });
}
