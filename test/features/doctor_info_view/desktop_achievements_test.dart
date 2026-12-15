import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/doctor_info_view/presentation/widgets/desktop/desktop_achievements.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

class _Info extends Fake implements GetDoctorInfoViewUsecase {}

class _Badges extends Fake implements GetAchievementsUsecase {
  bool fail = true;
  @override
  Future<Either<Failure, List<GetAchievementsModelResponse>>> execute(
    String doctorId,
  ) async => fail
      ? Left(Failure(500, 'No connection'))
      : Right([
          for (var i = 1; i <= 7; i++)
            GetAchievementsModelResponse(
              id: i,
              name: 'Badge $i',
              description: 'About $i',
              score: '10',
              image: '',
            ),
        ]);
}

class _Syndicate extends Fake implements ChangeSyndicateCardStatusUsecase {}

class _Block extends Fake implements BlockUserUsecase {}

class _Verify extends Fake implements VerifyUserEmailUsecase {}

class _Home extends Fake implements HomeCubit {}

void main() {
  testWidgets('my achievements: retry, responsive grid and the badge dialog', (
    tester,
  ) async {
    final badges = _Badges();
    final cubit = DoctorInfoViewCubit(
      _Info(),
      badges,
      _Syndicate(),
      _Block(),
      _Verify(),
      _Home(),
    );
    addTearDown(cubit.close);
    await pumpDesktop(
      tester,
      const AchievementsTab(isProfileFeature: true, currentDoctorId: '7'),
      providers: [BlocProvider<DoctorInfoViewCubit>.value(value: cubit)],
    );
    await tester.pumpAndSettle();
    expect(find.text('No connection'), findsOneWidget);

    badges.fail = false;
    await tester.tap(find.text(AppStrings.tryAgain));
    await tester.pumpAndSettle();
    expect(find.text('7 ${AppStrings.badges}'), findsOneWidget);
    final cards = find.descendant(
      of: find.byType(DesktopAchievementsGrid),
      matching: find.byType(AppCard),
    );
    expect(cards, findsNWidgets(7));
    expect(tester.getSize(cards.first).width, greaterThanOrEqualTo(180));
    expect(tester.getSize(cards.last).width, tester.getSize(cards.first).width);

    await tester.tap(find.text('Badge 1'));
    await tester.pumpAndSettle();
    expect(find.text('About 1'), findsOneWidget);
    await tester.tap(find.text(AppStrings.ok));
    await tester.pumpAndSettle();
    expect(find.text('About 1'), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('opens as a page and goes back', (tester) async {
    sl
      ..registerSingleton<GetDoctorInfoViewUsecase>(_Info())
      ..registerSingleton<GetAchievementsUsecase>(_Badges()..fail = false)
      ..registerSingleton<ChangeSyndicateCardStatusUsecase>(_Syndicate())
      ..registerSingleton<BlockUserUsecase>(_Block())
      ..registerSingleton<VerifyUserEmailUsecase>(_Verify())
      ..registerSingleton<HomeCubit>(_Home());
    addTearDown(sl.reset);
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      DesktopShellScope(
        active: true,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
            BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          ],
          child: MaterialApp(
            navigatorKey: navigatorKey,
            home: const Text('home'),
          ),
        ),
      ),
    );
    openDesktopAchievements(doctorId: '7');
    await tester.pumpAndSettle();
    expect(find.byType(DesktopAchievementsPage), findsOneWidget);
    expect(
      ModalRoute.of(
        tester.element(find.byType(DesktopAchievementsPage)),
      )?.settings.name,
      AppRoutes.achievements,
    );
    expect(find.text('Badge 7'), findsOneWidget);
    await tester.tap(find.text(AppStrings.profile));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
