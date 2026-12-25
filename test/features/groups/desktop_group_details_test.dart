import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/responsive/responsive_design_size.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

final _widths = ValueVariant<double>({652, 1000, 1440});

class _FakeDetails extends Fake implements GetGroupDetailsInCommunityUsecase {
  _FakeDetails({this.ownerId});

  final int? ownerId;

  @override
  Future<Either<Failure, GetGroupDetailsInCommunityModelResponse>> execute(
    GetGroupDetailsInCommunityUsecaseInput input,
  ) async =>
      Right(
        GetGroupDetailsInCommunityModelResponse(
          data: GetGroupDetailsInCommunityDataModelResponse(
            group: GroupModel(
              id: 5,
              ownerId: ownerId,
              name: 'Renal Club',
              description: 'Weekly nephrology cases',
              memberCount: 12,
              privacy: 'public',
              userStatus: 'joined',
              createdAt: '2026-01-10T10:00:00Z',
            ),
            posts: const GetPostsCommunityDataModelResponse(
              data: [],
              total: 34,
            ),
          ),
        ),
      );
}

class _F1 extends Fake implements LeaveGroupInCommunityUsecase {
  final left = <String>[];

  @override
  Future<Either<Failure, LeaveGroupModelResponse>> execute(
    String input,
  ) async {
    left.add(input);
    return Left(Failure(400, 'No'));
  }
}

class _F2 extends Fake implements JoinGroupInCommunityUsecase {}

class _F3 extends Fake implements AddLikeOnPostUsecase {}

class _F4 extends Fake implements SaveOrUnsavePostUsecase {}

class _F5 extends Fake implements DeleteGroupInCommunityUsecase {
  final deleted = <String>[];

  @override
  Future<Either<Failure, DeleteGroupInCommunityModelResponse>> execute(
    String input,
  ) async {
    deleted.add(input);
    return Left(Failure(400, 'No'));
  }
}

class _F6 extends Fake implements AddVoteAndUnvoteUsecase {}

class _F7 extends Fake implements AddOptionOnPollUsecase {}

class _F8 extends Fake implements AcceptOrDeclineMemberInGroupUsecase {}

Future<void> _pump(
  WidgetTester tester, {
  int? ownerId,
  _F1? leave,
  _F5? delete,
}) async {
  tester.view.physicalSize = Size(_widths.currentValue!, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final cubit = GroupDetailsInCommunityCubit(
    _FakeDetails(ownerId: ownerId),
    leave ?? _F1(),
    _F2(),
    _F3(),
    _F4(),
    delete ?? _F5(),
    _F6(),
    _F7(),
    _F8(),
  );
  addTearDown(cubit.close);

  await tester.pumpWidget(
    DesktopShellScope(
      active: true,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          BlocProvider<GroupDetailsInCommunityCubit>.value(value: cubit),
        ],
        child: ScreenUtilInit(
          // Same clamp as the app, so phone .sp sizes stay phone-sized.
          designSize: responsiveDesignSize(Size(_widths.currentValue!, 1000)),
          builder: (_, __) => MaterialApp(
            home: GroupDetailsInCommunityScreen(
              groupId: '5',
              currentDoctorModel: const DoctorModel(id: 7),
              homeDataModel: const HomeModelResponse(verified: true),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _wait(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('desktop group details: feed with About beside it', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('Renal Club'), findsWidgets);
    final feed = tester.getRect(find.byKey(const ValueKey('group-feed')));
    final about = tester.getRect(find.byKey(const ValueKey('group-about')));
    expect(about.left, greaterThan(feed.right));
    expect(find.text('Weekly nephrology cases'), findsWidgets);
    // About is the side card's title only: no Posts / About tabs.
    expect(find.text(AppStrings.about), findsOneWidget);
  }, variant: _widths);

  testWidgets('Delete asks with the name and counts; the owner has no Leave', (
    tester,
  ) async {
    final delete = _F5();
    await _pump(tester, ownerId: 7, delete: delete);
    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await _wait(tester);
    expect(find.text(AppStrings.leaveGroup), findsNothing);
    await tester.tap(find.text(AppStrings.deleteGroup));
    await _wait(tester);
    expect(find.text('Delete the group Renal Club?'), findsOneWidget);
    expect(find.textContaining('Members: 12. Posts: 34.'), findsOneWidget);
    expect(delete.deleted, isEmpty);
    await tester.tap(find.byKey(const ValueKey('nl-question-no')));
    await _wait(tester);
    expect(delete.deleted, isEmpty);

    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await _wait(tester);
    await tester.tap(find.text(AppStrings.deleteGroup));
    await _wait(tester);
    final yes = tester.getCenter(find.byKey(const ValueKey('nl-question-yes')));
    await tester.tapAt(yes);
    await tester.tapAt(yes);
    await _wait(tester);
    expect(delete.deleted, ['5']);
    await tester.pump(const Duration(seconds: 5));
  }, variant: _widths);

  testWidgets('Leave asks first', (tester) async {
    final leave = _F1();
    await _pump(tester, ownerId: 9, leave: leave);
    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await _wait(tester);
    expect(find.text(AppStrings.deleteGroup), findsNothing);
    await tester.tap(find.text(AppStrings.leaveGroup));
    await _wait(tester);
    expect(find.text('Leave the group Renal Club?'), findsOneWidget);
    expect(leave.left, isEmpty);
    await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
    await _wait(tester);
    expect(leave.left, ['5']);
    await tester.pump(const Duration(seconds: 5));
  }, variant: _widths);
}
