import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/more/data/models/change_language_model_response.dart';
import 'package:egy_akin/features/more/domain/usecases/change_language_usecase.dart';
import 'package:egy_akin/features/more/presentation/widgets/desktop/desktop_settings_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeNotifications extends Fake implements NotificationServices {}

class _FakeChangeLanguage extends Fake implements ChangeLanguageUsecase {
  @override
  Future<Either<Failure, ChangeLanguageModelResponse>> execute(
    String locale,
  ) async => const Right(ChangeLanguageModelResponse());
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    if (!sl.isRegistered<NotificationServices>()) {
      sl.registerSingleton<NotificationServices>(_FakeNotifications());
    }
  });

  Future<void> pump(WidgetTester tester, {required VoidCallback onCalculators, bool v4 = true}) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final moreCubit = MoreCubit(_FakeChangeLanguage());
    addTearDown(moreCubit.close);
    await tester.pumpWidget(
      DesktopShellScope(
        active: true,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
            BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          ],
          child: ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (_, __) => MaterialApp(
              home: DesktopSettingsView(
                moreCubit: moreCubit,
                homeDataModel: const HomeModelResponse(verified: false),
                showEmailVerification: false,
                showSyndicate: false,
                onAnalytics: () {},
                onChangePassword: () {},
                onEmailVerification: () {},
                onBlockedUsers: () {},
                onPrivacyPolicy: () {},
                onContactUs: () {},
                onAboutUs: () {},
                onClearUpdateFlag: () {},
                onShowPermissions: () {},
                versionLabel: () => 'v9.9.9',
                onCalculators: onCalculators,
                onTool: v4 ? (_) {} : null,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('one row opens every calculator, GFR has no row of its own', (
    tester,
  ) async {
    var opened = 0;
    await pump(tester, onCalculators: () => opened++);
    expect(find.byKey(const ValueKey('more-calculators')), findsOneWidget);
    expect(find.text(AppStrings.gfrCalculator), findsNothing);
    await tester.tap(find.byKey(const ValueKey('more-calculators')));
    expect(opened, 1);
  });

  testWidgets('without the calculators list the row says GFR', (tester) async {
    var opened = 0;
    await pump(tester, onCalculators: () => opened++, v4: false);
    expect(find.text(AppStrings.gfrCalculator), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('more-calculators')));
    expect(opened, 1);
  });
}
