import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/presentation/widgets/community_tabs/posts_tab.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/widgets/following_feed.dart';
import 'package:flutter_test/flutter_test.dart';

import 'profile_harness.dart';

class _EmptyFeeds extends Fake implements GetAllFeedsUsecase {
  @override
  Future<Either<Failure, GetPostsCommunityModelResponse>> execute(
    int page,
  ) async => Right(_empty);
}

final _empty = GetPostsCommunityModelResponse(
  data: GetPostsCommunityDataModelResponse(data: const [], lastPage: 1),
);

class _Like extends Fake implements AddLikeOnPostUsecase {}

class _Save extends Fake implements SaveOrUnsavePostUsecase {}

class _Delete extends Fake implements DeletePostInFeedsUsecase {}

class _Vote extends Fake implements AddVoteAndUnvoteUsecase {}

class _Option extends Fake implements AddOptionOnPollUsecase {}

void main() {
  late CommunityCubit cubit;
  late FakeDoctorProfileApi api;
  Object? followingError;

  setUp(() {
    api = FakeDoctorProfileApi();
    followingError = null;
    cubit = CommunityCubit(
      _EmptyFeeds(),
      _Like(),
      _Save(),
      _Delete(),
      _Vote(),
      _Option(),
      followingFeed: (_) async {
        if (followingError case final error?) throw error;
        return _empty;
      },
    );
  });
  tearDown(() => cubit.close());

  Future<void> pumpTab(WidgetTester tester, {required bool offered}) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await cubit.getAllFeeds();
    await pumpProfile(
      tester,
      Scaffold(
        body: BlocProvider<CommunityCubit>.value(
          value: cubit,
          child: PostsTab(
            currentDoctorModel: const DoctorModel(id: 7),
            homeDataModel: const HomeModelResponse(verified: true),
            feedsScrollController: scroll,
            listHeader: const Text('write a post'),
            feedScope: offered ? const FeedScopeSwitch() : null,
            emptyFollowing: offered
                ? FollowingFeedEmpty(
                    api: api,
                    onOpenDoctor: (_) {},
                    onRefresh: cubit.getAllFeeds,
                  )
                : null,
          ),
        ),
      ),
    );
  }

  testWidgets('without following the feed is as it was', (tester) async {
    await pumpTab(tester, offered: false);
    expect(byKey('feed-scope'), findsNothing);
    expect(find.text('write a post'), findsOneWidget);
    expect(find.byType(DashboardEmptyState), findsOneWidget);
  });

  testWidgets('the switch stays through an empty and a failed feed', (
    tester,
  ) async {
    await pumpTab(tester, offered: true);
    expect(byKey('feed-scope'), findsOneWidget);
    expect(find.byType(DashboardEmptyState), findsOneWidget);

    await tester.tap(find.text('Doctors I follow'));
    await tester.pumpAndSettle();
    expect(byKey('following-empty'), findsOneWidget);
    expect(find.byType(DashboardEmptyState), findsNothing);
    expect(find.text('write a post'), findsOneWidget);

    followingError = httpError(500);
    await tapKey(tester, 'following-refresh');
    expect(find.byType(LoadErrorView), findsOneWidget);
    await tester.tap(find.text('All doctors'));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardEmptyState), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
