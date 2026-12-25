import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/more/data/models/change_language_model_response.dart';
import 'package:egy_akin/features/more/domain/usecases/change_language_usecase.dart';
import 'package:egy_akin/features/more/presentation/widgets/desktop/desktop_settings_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Content widths: a 900px window minus the sidebar, a small laptop, and a
/// wide screen.
final _widths = ValueVariant<double>({652, 1000, 1440});

Future<void> _pumpDesktop(WidgetTester tester, Widget app) =>
    tester.pumpWidget(DesktopShellScope(active: true, child: app));

class _FakeNotifications extends Fake implements NotificationServices {}

class _FakeChangeLanguage extends Fake implements ChangeLanguageUsecase {
  final locales = <String>[];

  @override
  Future<Either<Failure, ChangeLanguageModelResponse>> execute(
    String locale,
  ) async {
    locales.add(locale);
    return const Right(ChangeLanguageModelResponse());
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    if (!sl.isRegistered<NotificationServices>()) {
      sl.registerSingleton<NotificationServices>(_FakeNotifications());
    }
  });

  testWidgets('desktop settings: grouped cards, rows call back, '
      'language in a desktop dialog', (tester) async {
    tester.view.physicalSize = Size(_widths.currentValue!, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final language = _FakeChangeLanguage();
    final moreCubit = MoreCubit(language);
    addTearDown(moreCubit.close);
    final calls = <String>[];

    await _pumpDesktop(tester, 
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()..add(InitializeTheme())),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, __) => MaterialApp(
            home: DesktopSettingsView(
              moreCubit: moreCubit,
              homeDataModel: const HomeModelResponse(verified: false),
              showEmailVerification: true,
              showSyndicate: false,
              onCalculators: () => calls.add('calculators'),
              onAnalytics: () => calls.add('analytics'),
              onChangePassword: () => calls.add('password'),
              onEmailVerification: () => calls.add('email'),
              onBlockedUsers: () => calls.add('blocked'),
              onPrivacyPolicy: () => calls.add('policy'),
              onCommunityRules: () => calls.add('rules'),
              onDeleteAccount: () => calls.add('delete'),
              onContactUs: () => calls.add('contact'),
              onAboutUs: () => calls.add('about'),
              onClearUpdateFlag: () => calls.add('clear'),
              onShowPermissions: () => calls.add('permissions'),
              versionLabel: () => 'v9.9.9',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final title in [
      AppStrings.general,
      AppStrings.privacySecurity,
      AppStrings.preferences,
      AppStrings.support,
    ]) {
      expect(find.text(title), findsWidgets);
    }
    // Admin tools need the admin permission.
    expect(find.byKey(const ValueKey('settings-admin')), findsNothing);

    // General and Privacy sit in the left column, Preferences on the right.
    final left = tester.getTopLeft(find.text(AppStrings.general)).dx;
    final right = tester.getTopLeft(find.text(AppStrings.preferences)).dx;
    expect(right, greaterThan(left + 300));

    for (final entry in {
      AppStrings.gfrCalculator: 'calculators',
      AppStrings.analytics: 'analytics',
      AppStrings.changePassword: 'password',
      AppStrings.emailVerification: 'email',
      AppStrings.blockedUsers: 'blocked',
      AppStrings.privacyPolicy: 'policy',
      AppStrings.communityRules: 'rules',
      AppStrings.deleteAccount: 'delete',
      AppStrings.contactUs: 'contact',
      AppStrings.aboutUs: 'about',
    }.entries) {
      await tester.tap(find.text(entry.key));
      expect(calls.last, entry.value);
    }

    // Language opens a desktop dialog; picking Arabic sends it.
    await tester.tap(find.byKey(const ValueKey('settings-language')));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(find.byKey(const ValueKey('language-ar')));
    await tester.pumpAndSettle();
    expect(language.locales, ['ar']);

    // Theme row toggles (system goes to light first, then dark).
    expect(find.text('Dark Mode'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('settings-theme')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-theme')));
    await tester.pumpAndSettle();
    expect(find.text('Dark Mode'), findsOneWidget);
  }, variant: _widths);
}
