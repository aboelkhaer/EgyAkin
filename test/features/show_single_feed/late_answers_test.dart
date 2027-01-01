import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/show_single_feed/domain/usecases/get_post_by_id_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../community_voice/voice_harness.dart' show CommentStub;

typedef _Comment = CommentModelInCommunity;

class _Comments extends Fake implements GetCommentsInCommunityUsecase {
  final pages = <int, List<_Comment>>{};
  Completer<void>? hold;

  @override
  Future<Either<Failure, GetCommentsInCommunityModelResponse>> execute(
    GetCommentsInCommunityUsecaseInput input,
  ) async {
    await hold?.future;
    return Right(
      GetCommentsInCommunityModelResponse(
        data: PostCommentsData(
          currentPage: input.page,
          lastPage: pages.length,
          nextPageUrl: pages.containsKey(input.page + 1) ? 'more' : null,
          perPage: 2,
          data: pages[input.page],
        ),
      ),
    );
  }
}

class _Likes extends Fake implements AddLikeOrUnlikeOnCommentInCommunityUsecase {
  @override
  Future<Either<Failure, AddLikeOrUnlikeOnCommentInCommunityModelResponse>>
  execute(AddLikeOrUnlikeOnCommentInCommunityUsecaseInput input) async =>
      Left(Failure(403, 'No'));
}

class _Deletes extends Fake implements DeleteCommentOnPostInCommunityUsecase {
  @override
  Future<Either<Failure, DeleteCommentOnPostInCommunityModelResponse>> execute(
    String input,
  ) async => const Right(DeleteCommentOnPostInCommunityModelResponse());
}

class _Replies extends Fake implements CreateReplyOnCommentInCommunityUsecase {}

class _Post extends Fake implements GetPostByIdUsecase {}

class _PostLikes extends Fake implements AddLikeOnPostUsecase {
  Completer<Either<Failure, AddLikeOnPostModelResponse>> answer = Completer();
  int asked = 0;

  @override
  Future<Either<Failure, AddLikeOnPostModelResponse>> execute(
    AddLikeOnPostUsecaseInput input,
  ) {
    asked++;
    return answer.future;
  }
}

class _Saved extends Fake implements GetSavedPostsUsecase {}

class _Saves extends Fake implements SaveOrUnsavePostUsecase {
  Completer<Either<Failure, SaveOrUnsavePostModelResponse>> answer =
      Completer();
  int asked = 0;

  @override
  Future<Either<Failure, SaveOrUnsavePostModelResponse>> execute(
    SaveOrUnsavePostUsecaseInput input,
  ) {
    asked++;
    return answer.future;
  }
}

class _DeletePost extends Fake implements DeletePostInFeedsUsecase {}

const _post = PostCommunityModel(
  id: 5,
  content: 'Potassium 6.1',
  commentsCount: 9,
  likesCount: 3,
  isLiked: false,
  doctor: DoctorModel(id: 71),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Comments comments;
  late CommentStub sending;
  late ShowSingleFeedCubit cubit;

  ShowSingleFeedCubit open() => ShowSingleFeedCubit(
    comments,
    _Likes(),
    sending,
    _Deletes(),
    _Replies(),
    _Post(),
  );

  List<_Comment> shown(ShowSingleFeedCubit cubit) => cubit.state.maybeMap(
    loaded: (s) => s.commentsResponse.data?.data ?? const [],
    orElse: () => const [],
  );
  PostCommunityModel feed() =>
      cubit.state.maybeMap(loaded: (s) => s.feed, orElse: () => _post);
  Future<void> settle([int ms = 30]) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  setUp(() {
    comments = _Comments();
    sending = CommentStub();
    cubit = open();
  });
  tearDown(() async {
    await cubit.close();
    await GetIt.I.reset();
  });

  test('a comment sent while the next page loads loses neither', () async {
    comments.pages.addAll({
      1: const [_Comment(id: 1), _Comment(id: 2)],
      2: const [_Comment(id: 3)],
    });
    await cubit.getCommentsInCommunity('5', _post, false);
    sending.hold = Completer<void>();
    final sent = cubit.createCommentOnPostInCommunity(
      '5',
      'Dialysis?',
      _post,
      shown(cubit),
      const DoctorModel(id: 7),
    );
    await settle();
    await cubit.loadMoreComments('5');
    sending.hold!.complete();
    expect(await sent, isTrue);
    expect({for (final c in shown(cubit)) c.id}, {900, 1, 2, 3});
  });

  test('a reply like the server refuses is taken back', () async {
    comments.pages[1] = const [
      _Comment(
        id: 1,
        likesCount: 2,
        replies: [_Comment(id: 11, parentId: 1, isLiked: true, likesCount: 4)],
      ),
    ];
    await cubit.getCommentsInCommunity('5', _post, false);
    await cubit.addLikeOrUnlikeOnReplyInCommunity(commentId: '11');
    final reply = shown(cubit).single.replies!.single;
    expect((reply.isLiked, reply.likesCount), (true, 4));
    expect(shown(cubit).single.likesCount, 2);
  });

  test('a comment deleted takes the replies not loaded off the count too', () async {
    comments.pages[1] = const [
      _Comment(id: 1, repliesCount: 3, replies: [_Comment(id: 11, parentId: 1)]),
    ];
    await cubit.getCommentsInCommunity('5', _post, false);
    await cubit.deleteCommentOnPostInCommunity(
      '1',
      _post,
      0,
      const HomeModelResponse(),
      const DoctorModel(id: 7),
    );
    await settle(600);
    expect(feed().commentsCount, 5);
  });

  test('two open posts keep their own comments', () async {
    comments.pages[1] = const [_Comment(id: 1)];
    await cubit.getCommentsInCommunity('5', _post, false);
    final second = open();
    addTearDown(second.close);
    comments.pages[1] = const [_Comment(id: 2)];
    await second.getCommentsInCommunity('6', _post.copyWith(id: 6), false);
    expect(shown(cubit).single.id, 1);
    expect(shown(second).single.id, 2);
  });

  group('on the post', () {
    late _PostLikes likes;
    late _Saves saves;
    setUp(() async {
      likes = _PostLikes();
      saves = _Saves();
      GetIt.I.registerSingleton<SavedPostsCubit>(
        SavedPostsCubit(_Saved(), likes, saves, _DeletePost()),
      );
      comments.pages[1] = const [];
      await cubit.getCommentsInCommunity('5', _post, false);
      cubit.showPostFrom = ShowPostFromEnum.savedPosts.name;
    });

    test('a refused like is taken back, and a second tap waits', () async {
      final first = cubit.addOrRemoveLike();
      await cubit.addOrRemoveLike();
      expect((feed().isLiked, feed().likesCount), (true, 4));
      expect(likes.asked, 1);
      likes.answer.complete(Left(Failure(403, 'No')));
      await first;
      expect((feed().isLiked, feed().likesCount), (false, 3));

      likes.answer = Completer()
        ..complete(const Right(AddLikeOnPostModelResponse()));
      await cubit.addOrRemoveLike();
      expect((feed().isLiked, feed().likesCount), (true, 4));
    });

    test('a refused save is taken back, and a second tap waits', () async {
      final first = cubit.addOrRemoveSave();
      await cubit.addOrRemoveSave();
      expect(feed().isSaved, isTrue);
      expect(saves.asked, 1);
      saves.answer.complete(Left(Failure(403, 'No')));
      await first;
      expect(feed().isSaved, isFalse);

      saves.answer = Completer()
        ..complete(const Right(SaveOrUnsavePostModelResponse()));
      await cubit.addOrRemoveSave();
      expect(feed().isSaved, isTrue);
    });
  });
}
