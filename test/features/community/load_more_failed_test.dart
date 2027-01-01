import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/saved_posts/presentation/cubit/saved_posts_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _Saved extends Fake implements GetSavedPostsUsecase {
  final asked = <int>[];
  bool broken = false;

  @override
  Future<Either<Failure, GetSavedPostsModelResponse>> execute(
    GetSavedPostsUsecaseInput input,
  ) async {
    asked.add(input.page);
    if (broken) return Left(Failure(500, 'No connection'));
    return Right(
      GetSavedPostsModelResponse.fromJson({
        'value': true,
        'data': {
          'current_page': input.page,
          'last_page': 2,
          'data': [
            {'id': input.page * 10},
          ],
        },
      }),
    );
  }
}

class _Likes extends Fake implements AddLikeOnPostUsecase {}

class _Saves extends Fake implements SaveOrUnsavePostUsecase {}

class _Deletes extends Fake implements DeletePostInFeedsUsecase {}

void main() {
  test('a later page that fails keeps the posts, says why, and is asked for '
      'again', () async {
    final saved = _Saved();
    final cubit = SavedPostsCubit(saved, _Likes(), _Saves(), _Deletes());
    addTearDown(cubit.close);
    ({List<int?> ids, String message}) page() => cubit.state.maybeMap(
      loaded: (s) => (
        ids: [for (final post in s.response.data!.data!) post.id],
        message: s.snackBarMessage,
      ),
      orElse: () => (ids: const [], message: 'not loaded'),
    );
    Future<void> more() async {
      cubit.isLoadingMoreForScroll = true;
      cubit.loadMoreFeeds('7');
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }

    await cubit.getSavedPosts('7');
    saved.broken = true;
    await more();
    expect(page().ids, [10]);
    expect(page().message, 'No connection');
    expect(cubit.isLoadingMoreForScroll, isFalse);

    saved.broken = false;
    await more();
    expect(saved.asked, [1, 2, 2]);
    expect(page().ids, [10, 20]);
    expect(cubit.isLastPage, isTrue);
  });
}
