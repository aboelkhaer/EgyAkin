import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/responsive/responsive_design_size.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

final _widths = ValueVariant<double>({652, 1000, 1440});

class _FakeDetails extends Fake implements GetGroupDetailsInCommunityUsecase {
  @override
  Future<Either<Failure, GetGroupDetailsInCommunityModelResponse>> execute(
    GetGroupDetailsInCommunityUsecaseInput input,
  ) async =>
      const Right(
        GetGroupDetailsInCommunityModelResponse(
          data: GetGroupDetailsInCommunityDataModelResponse(
            group: GroupModel(
              id: 5,
              name: 'Renal Club',
              description: 'Weekly nephrology cases',
              memberCount: 12,
              privacy: 'public',
              userStatus: 'joined',
              createdAt: '2026-01-10T10:00:00Z',
            ),
            posts: GetPostsCommunityDataModelResponse(data: []),
          ),
        ),
      );
}

class _F1 extends Fake implements LeaveGroupInCommunityUsecase {}

class _F2 extends Fake implements JoinGroupInCommunityUsecase {}

class _F3 extends Fake implements AddLikeOnPostUsecase {}

class _F4 extends Fake implements SaveOrUnsavePostUsecase {}

class _F5 extends Fake implements DeleteGroupInCommunityUsecase {}

class _F6 extends Fake implements AddVoteAndUnvoteUsecase {}

class _F7 extends Fake implements AddOptionOnPollUsecase {}

class _F8 extends Fake implements AcceptOrDeclineMemberInGroupUsecase {}

void main() {
  testWidgets('desktop group details: feed with About beside it', (
    tester,
  ) async {
    tester.view.physicalSize = Size(_widths.currentValue!, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = GroupDetailsInCommunityCubit(
      _FakeDetails(),
      _F1(),
      _F2(),
      _F3(),
      _F4(),
      _F5(),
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

    expect(find.text('Renal Club'), findsWidgets);
    final feed = tester.getRect(find.byKey(const ValueKey('group-feed')));
    final about = tester.getRect(find.byKey(const ValueKey('group-about')));
    expect(about.left, greaterThan(feed.right));
    expect(find.text('Weekly nephrology cases'), findsWidgets);
    // About is the side card's title only: no Posts / About tabs.
    expect(find.text(AppStrings.about), findsOneWidget);
  }, variant: _widths);
}
