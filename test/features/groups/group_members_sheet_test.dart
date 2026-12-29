import 'package:dartz/dartz.dart' show Either, Right;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/community_api.dart';
import 'package:egy_akin/features/group_members/data/models/get_post_likes_model_response.dart';
import 'package:egy_akin/features/group_members/presentation/pages/group_members_screen.dart';
import 'package:flutter_test/flutter_test.dart';

DoctorModel _doctor(int id, String name) => DoctorModel(
  id: id,
  firstName: name,
  lastName: 'Test',
  isSyndicateCardRequired: 'Verified',
);

class _Members extends Fake implements GetGroupMembersUsecase {
  @override
  Future<Either<Failure, GetGroupMembersModelResponse>> execute(
    GetGroupMembersUsecaseInput input,
  ) async => Right(
    GetGroupMembersModelResponse(
      data: GetGroupMembersDataModelResponse(
        members: MembersDataModelResponse(
          data: [_doctor(7, 'Owner'), _doctor(8, 'Sara')],
          currentPage: 1,
          lastPage: 1,
          total: 2,
        ),
        pendingInvitations: [_doctor(10, 'Youssef')],
      ),
    ),
  );
}

class _Likes extends Fake implements GetPostLikesUsecase {
  @override
  Future<Either<Failure, GetPostLikesModelResponse>> execute(
    GetPostLikesUsecaseInput input,
  ) async => Right(
    GetPostLikesModelResponse(
      data: MembersDataModelResponse(data: [_doctor(8, 'Sara')]),
    ),
  );
}

class _Community extends Fake implements CommunityApi {
  @override
  Future<List<DoctorModel>> invited(String groupId) async => [
    _doctor(11, 'Hoda'),
  ];
}

class _Remove extends Fake implements RemoveMemberFromGroupUsecase {}

class _Respond extends Fake implements AcceptOrDeclineMemberInGroupUsecase {}

void main() {
  Future<void> pump(
    WidgetTester tester, {
    int me = 7,
    bool likes = false,
    bool dark = false,
    bool rtl = false,
  }) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final theme = ThemeBloc();
    theme.emit(
      ThemeLoaded(
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        isDarkMode: dark,
      ),
    );
    final cubit = GroupMembersCubit(
      _Members(),
      _Likes(),
      _Remove(),
      _Respond(),
    );
    addTearDown(cubit.close);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => theme),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            builder: (context, child) => Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: child!,
            ),
            home: Scaffold(
              body: BlocProvider<GroupMembersCubit>.value(
                value: cubit,
                child: GroupMembersScreen(
                  groupId: '3',
                  postId: '4',
                  ownerId: '7',
                  isPostLikes: likes,
                  currentDoctorModel: DoctorModel(id: me),
                  homeDataModel: const HomeModelResponse(role: 'User'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final dark in [false, true]) {
    testWidgets('the owner sees requests, invitations and members'
        '${dark ? ' in dark RTL' : ''}', (tester) async {
      sl.registerSingleton<CommunityApi>(_Community());
      addTearDown(() => sl.unregister<CommunityApi>());
      await pump(tester, dark: dark, rtl: dark);
      expect(find.byKey(const ValueKey('members-list')), findsOneWidget);
      expect(find.text(AppStrings.acceptLabel), findsOneWidget);
      expect(find.text(AppStrings.decline), findsOneWidget);
      expect(
        find.byKey(const ValueKey('cancel-invitation-11')),
        findsOneWidget,
      );
      expect(find.text(AppStrings.remove), findsOneWidget);
    });
  }

  testWidgets('a member sees no Remove', (tester) async {
    await pump(tester, me: 8);
    expect(find.text(AppStrings.remove), findsNothing);
    expect(find.byKey(const ValueKey('close-doctors-list')), findsOneWidget);
  });

  testWidgets('post likes are listed', (tester) async {
    await pump(tester, likes: true);
    expect(find.byKey(const ValueKey('likes-list')), findsOneWidget);
    expect(find.text(AppStrings.likedThisPost), findsOneWidget);
  });
}
