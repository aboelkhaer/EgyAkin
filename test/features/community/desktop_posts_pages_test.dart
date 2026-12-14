import 'package:dartz/dartz.dart' show Either, Right;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/all_groups_in_community/presentation/cubit/my_groups_cubit/my_groups_in_community_state.dart';
import 'package:egy_akin/features/community/presentation/cubit/trending_cubit/trending_state.dart';
import 'package:egy_akin/features/community/presentation/widgets/desktop/desktop_community.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

const _posts = [
  PostCommunityModel(
    id: 1,
    content: 'Sepsis-associated AKI',
    isLiked: false,
    isSaved: true,
    doctor: DoctorModel(id: 8, firstName: 'Sara', lastName: 'Elhosary'),
  ),
];

class _Saved extends Fake implements GetSavedPostsUsecase {
  @override
  Future<Either<Failure, GetSavedPostsModelResponse>> execute(
    GetSavedPostsUsecaseInput input,
  ) async => const Right(
    GetSavedPostsModelResponse(
      data: GetPostsCommunityDataModelResponse(data: _posts),
    ),
  );
}

class _Doctor extends Fake implements GetAllDoctorPostsUsecase {
  @override
  Future<Either<Failure, GetAllDoctorPostsModelResponse>> execute(
    GetAllDoctorPostsUsecaseInput input,
  ) async => const Right(
    GetAllDoctorPostsModelResponse(
      data: GetPostsCommunityDataModelResponse(data: []),
    ),
  );
}

class _Like extends Fake implements AddLikeOnPostUsecase {}

class _Save extends Fake implements SaveOrUnsavePostUsecase {}

class _Delete extends Fake implements DeletePostInFeedsUsecase {}

class _Vote extends Fake implements AddVoteAndUnvoteUsecase {}

class _Option extends Fake implements AddOptionOnPollUsecase {}

class _Feeds extends Fake implements GetAllFeedsUsecase {}

class _Trending extends Fake implements TrendingCubit {
  @override
  int callTrendsTabTimes = 1;
  @override
  bool get isClosed => false;
  @override
  TrendingState get state => const TrendingState.loaded(
    '',
    '',
    GetTrendingTabInCommunityModelResponse(
      data: [TrendModel(id: 1, tag: 'AKI', usageCount: 12)],
    ),
    false,
  );
  @override
  Stream<TrendingState> get stream => const Stream.empty();
}

class _Groups extends Fake implements MyGroupsInCommunityCubit {
  @override
  int callMyGroups = 1;
  @override
  bool get isClosed => false;
  @override
  MyGroupsInCommunityState get state => const MyGroupsInCommunityState.loaded(
    GetAllGroupsInCommunityModelResponse(
      data: GetAllGroupsInCommunityDataModelResponse(data: []),
    ),
    '',
    '',
    false,
  );
  @override
  Stream<MyGroupsInCommunityState> get stream => const Stream.empty();
}

void main() {
  const me = DoctorModel(id: 7);
  const home = HomeModelResponse(verified: true);

  setUp(() {
    sl.registerSingleton<TrendingCubit>(_Trending());
    sl.registerSingleton<MyGroupsInCommunityCubit>(_Groups());
  });
  tearDown(() => sl.reset());

  void expectSide() {
    // Feed and right column together need more than 1000px.
    expect(
      find.byType(DesktopCommunitySideColumn),
      desktopWidths.currentValue! > 1100 ? findsOneWidget : findsNothing,
    );
  }

  testWidgets('saved posts: title, posts and the right column', (tester) async {
    final cubit = SavedPostsCubit(
      _Saved(),
      _Like(),
      _Save(),
      _Delete(),
      _Vote(),
      _Option(),
    );
    final community = CommunityCubit(
      _Feeds(),
      _Like(),
      _Save(),
      _Delete(),
      _Vote(),
      _Option(),
    );
    addTearDown(cubit.close);
    addTearDown(community.close);
    await pumpDesktop(
      tester,
      const SavedPostsScreen(
        homeDataModel: home,
        currentDoctorModel: me,
        doctorId: '7',
        doctorName: 'Me',
      ),
      providers: [
        BlocProvider<SavedPostsCubit>.value(value: cubit),
        BlocProvider<CommunityCubit>.value(value: community),
      ],
    );
    expect(find.byType(PostCard), findsOneWidget);
    expect(
      tester.getSize(find.byType(PostCard)).width,
      lessThanOrEqualTo(DesktopCommunityLayout.feedWidth),
    );
    expectSide();
  }, variant: desktopWidths);

  testWidgets('doctor posts: named title and the empty message', (
    tester,
  ) async {
    final cubit = AllDoctorPostsCubit(
      _Doctor(),
      _Like(),
      _Save(),
      _Delete(),
      _Vote(),
      _Option(),
    );
    addTearDown(cubit.close);
    await pumpDesktop(
      tester,
      const AllDoctorPostsScreen(
        homeDataModel: home,
        currentDoctorModel: me,
        doctorId: '8',
        doctorName: 'Dr. Sara',
      ),
      providers: [BlocProvider<AllDoctorPostsCubit>.value(value: cubit)],
    );
    expect(find.text('Dr. Sara ${AppStrings.posts}'), findsWidgets);
    expect(find.text(AppStrings.thisDoctorHasntPostedYet), findsOneWidget);
    expectSide();
  }, variant: desktopWidths);
}
