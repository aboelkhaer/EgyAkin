import 'package:egy_akin/features/home/presentation/widgets/start/get_started_card.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/data/models/home_dashboard_fake_data.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_consultations_section.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_network_insights_section.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_outcomes_section.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_patients_section.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_resume_drafts_section.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_search_field.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_stats_section.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_tab_loading.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_tools_section.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_week_summary_section.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_dashboard.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

const _draft = PatientHomeDataModel(
  id: 1,
  name: 'Draft Patient',
  sectionsCompleted: 2,
  sectionsTotal: 5,
  sections: SectionHomeDataModel(submitStatus: false),
);
const _pending = PatientHomeDataModel(
  id: 2,
  name: 'Outcome Patient',
  hospital: 'Cairo Uni',
  sections: SectionHomeDataModel(submitStatus: true, outcomeStatus: false),
);
const _recap = WeekRecapModel(
  patientsAdded: 3,
  allPatientsAdded: 20,
  outcomesSubmitted: 2,
  pointsEarned: 15,
);
const _consult = GetCurrentDoctorConsultationModelResponse(
  id: '9',
  doctorFirstName: 'Sara',
  doctorLastName: 'Ali',
  patientName: 'Consult Patient',
);
const _insights = ResearchInsightsModel(
  akiIncidencePct: 21.5,
  akiIncidenceDeltaPct: 1.2,
  mostCommonCause: 'Sepsis',
  mostCommonCausePct: 34,
  avgEgfrAtAdmission: 42,
);
const _home = HomeModelResponse(
  doctorPatientCount: '12',
  allPatientCount: '340',
  scoreValue: '150',
  data: HomeDataModelResponse(
    currentPatients: [_draft, _pending],
    allPatients: [_pending],
    pendingOutcomes: [_pending],
    weekRecap: _recap,
  ),
);

/// Pumps [child] in a scroll view, optionally inside [NewLookTheme].
Future<void> _pump(
  WidgetTester tester,
  Widget Function(bool isDark) child, {
  double width = 390,
  bool dark = false,
  bool rtl = false,
  bool newLook = true,
}) async {
  tester.view.physicalSize = Size(width, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final body = SingleChildScrollView(child: child(dark));
  final theme = ThemeBloc();
  if (dark) {
    theme.emit(ThemeLoaded(themeMode: ThemeMode.dark, isDarkMode: true));
  }
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>.value(value: theme),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          theme: ThemeData(
            brightness: dark ? Brightness.dark : Brightness.light,
          ),
          builder: (context, child) => Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: child!,
          ),
          home: Scaffold(
            body: newLook ? NewLookTheme(isDark: dark, child: body) : body,
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

Widget _mobileHome(bool isDark) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSearchField(isDark: isDark),
        GetStartedCard(
          start: const GetStarted(
            emailVerified: false,
            cardStatus: 'Required',
            hasPatient: false,
          ),
          email: 'mona@example.com',
          onVerifyEmail: () {},
          onCard: () {},
          onAddPatient: () {},
        ),
        HomeStatsSection(
          isDark: isDark,
          myPatientsCount: 12,
          allPatientsCount: 340,
          score: 150,
          myPatientsDelta: 3,
        ),
        HomeResumeDraftsSection(
          isDark: isDark,
          drafts: const [_draft],
          onResume: (_) {},
        ),
        HomeOutcomesSection(
          isDark: isDark,
          outcomes: const [_pending],
          onAddOutcome: (_) {},
        ),
        HomePatientsSection(
          isDark: isDark,
          myPatients: const [],
          allPatients: const [],
          onAddPatient: () {},
        ),
        HomePatientsSection(
          isDark: isDark,
          myPatients: const [_draft, _pending],
          allPatients: const [_pending],
          myPatientsCount: 2,
          allPatientsCount: 1,
          onAddPatient: () {},
        ),
        HomeNetworkInsightsSection(isDark: isDark, insights: _insights),
        HomeToolsSection(
          isDark: isDark,
          tools: HomeDashboardFakeData.tools,
          currentDoctorModel: const DoctorModel(),
          homeDataModel: _home,
        ),
        HomeWeekSummarySection(isDark: isDark, summary: _recap),
        HomeTabLoading(isDark: isDark),
      ],
    );

String? _fontOf(WidgetTester tester, String text) {
  final element = tester.element(find.text(text).first);
  final widget = element.widget as Text;
  return DefaultTextStyle.of(element).style.merge(widget.style).fontFamily;
}

void main() {
  setUpAll(() => initializeDateFormatting());
  setUp(
    () => PermissionHelper.setGrantedForTest({AppPermissions.viewAllPatients}),
  );

  group('HomeLook', () {
    for (final dark in [false, true]) {
      final mode = dark ? 'dark' : 'light';

      testWidgets('without new-look tokens uses the shared palette ($mode)', (
        tester,
      ) async {
        late HomeLook look;
        late AppPalette tokens;
        await _pump(
          tester,
          (_) => Builder(
            builder: (context) {
              look = HomeLook.of(context);
              tokens = context.tokens;
              return const SizedBox();
            },
          ),
          dark: dark,
          newLook: false,
        );
        expect(look.isNewLook, isFalse);
        expect(look.title, HomeDashboardColors.title(dark));
        expect(look.primary, HomeDashboardColors.primary(dark));
        expect(look.primaryFill, HomeDashboardColors.primary(dark));
        expect(look.cardBg, HomeDashboardColors.cardBg(dark));
        expect(look.scaffold, HomeDashboardColors.scaffold(dark));
        expect(look.success, HomeDashboardColors.success);
        expect(look.card(), HomeDashboardDecor.card(dark));
        expect(tokens, same(dark ? AppPalette.dark : AppPalette.light));
      });

      testWidgets('inside the new look uses its tokens ($mode)', (
        tester,
      ) async {
        late HomeLook look;
        late AppPalette tokens;
        await _pump(
          tester,
          (_) => Builder(
            builder: (context) {
              look = HomeLook.of(context);
              tokens = context.tokens;
              return const SizedBox();
            },
          ),
          dark: dark,
        );
        final nl = dark ? NewLookColors.dark : NewLookColors.light;
        expect(look.isNewLook, isTrue);
        expect(look.title, nl.text);
        expect(look.primary, nl.accent);
        expect(look.primaryFill, nl.primary);
        expect(look.onPrimaryFill, nl.onPrimary);
        expect(look.scaffold, nl.background);
        expect(look.cardBg, nl.surface);
        expect(tokens.page, nl.background);
        expect(tokens.primary, nl.primary);
        expect(tokens.primaryText, nl.accent);
        expect(tokens.ink, nl.text);
      });
    }
  });

  testWidgets('shared avatar without new-look tokens keeps its colour',
      (tester) async {
    await _pump(
      tester,
      (_) => const HomeInitialsAvatar(initials: 'mo'),
      newLook: false,
    );
    final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
    expect(avatar.backgroundColor, AppColors.primary.withValues(alpha: 0.15));
  });

  group('mobile Home sections on the new look', () {
    for (final dark in [false, true]) {
      for (final rtl in [false, true]) {
        final label = '${dark ? 'dark' : 'light'} ${rtl ? 'rtl' : 'ltr'}';
        testWidgets('render at phone width without overflow ($label)', (
          tester,
        ) async {
          await _pump(tester, _mobileHome, dark: dark, rtl: rtl);
          expect(tester.takeException(), isNull);
          expect(find.byType(HomeStatsSection), findsOneWidget);
          expect(find.byType(HomeTabLoading), findsOneWidget);
          final family = rtl ? NewLookFonts.arabic : NewLookFonts.sans;
          expect(_fontOf(tester, 'Draft Patient'), family);
        });
      }
    }

    testWidgets('sections ease in and the counts settle', (tester) async {
      final shown = ValueNotifier(false);
      addTearDown(shown.dispose);
      await _pump(
        tester,
        (_) => ValueListenableBuilder<bool>(
          valueListenable: shown,
          builder: (_, on, child) => HomeMotion(shown: on, child: child!),
          child: const HomeReveal(
            order: 2,
            child: HomeStatsSection(
              isDark: false,
              myPatientsCount: 12,
              allPatientsCount: 1084,
              score: 150,
              allPatientsDelta: 396,
            ),
          ),
        ),
        width: 320,
      );
      expect(find.text('1084'), findsNothing);
      shown.value = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('1084'), findsNothing);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('1084'), findsOneWidget);
    });

    // The test font draws every glyph a full square, so this header's title
    // row overflows with it on the old look too. Only a layout overflow is
    // tolerated here.
    testWidgets('consultations section builds', (tester) async {
      await _pump(
        tester,
        (isDark) => HomeConsultationsSection(
          isDark: isDark,
          currentDoctorModel: const DoctorModel(),
          homeDataModel: _home,
          consultations: const [_consult],
        ),
        dark: true,
      );
      final error = tester.takeException();
      expect(error == null || '$error'.contains('overflowed'), isTrue);
      expect(find.byType(HomeConsultationsSection), findsOneWidget);
    });

    testWidgets('filled buttons use the primary colour', (tester) async {
      await _pump(tester, _mobileHome, dark: true);
      final button = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton).first,
      );
      final bg = button.style!.backgroundColor!.resolve({});
      final fg = button.style!.foregroundColor!.resolve({});
      expect(bg, NewLookColors.dark.primary);
      expect(fg, NewLookColors.dark.onPrimary);
    });
  });

  for (final dark in [false, true]) {
    testWidgets('desktop dashboard builds on the new look (dark: $dark)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        BlocProvider<LocalizationBloc>(
          create: (_) => LocalizationBloc(),
          child: MaterialApp(
            home: Scaffold(
              body: NewLookTheme(
                isDark: dark,
                child: SingleChildScrollView(
                  child: DesktopHomeDashboard(
                    homeData: _home,
                    doctor: const DoctorModel(firstName: 'Mona'),
                    drafts: const [_draft],
                    hasUnreadNotifications: false,
                    banners: const SizedBox(),
                    adminSection: const SizedBox(),
                    actions: DesktopHomeActions(
                      onSearch: () {},
                      onNotifications: () {},
                      onResumeDraft: (_) {},
                      onAddOutcome: (_) {},
                      onOpenCase: (_) {},
                      onOpenConsultation: (_) {},
                      onViewAllDrafts: () {},
                      onViewAllOutcomes: () {},
                      onViewAllConsultations: () {},
                      onViewAllFollowUps: () {},
                      onScore: () {},
                      onSeeAllPatients: () {},
                      onPatientTap: (_, {required isAllDataOpen}) {},
                      onOutcomeTap: (_, {required isAllDataOpen}) {},
                      onCommentTap: (_, {required isAllDataOpen}) {},
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(AppKpiTile), findsNWidgets(4));
      final cards = tester.widgetList<AppCard>(find.byType(AppCard));
      expect(cards, isNotEmpty);
      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(AppCard).first,
              matching: find.byType(Material),
            )
            .first,
      );
      expect(
        material.color,
        (dark ? NewLookColors.dark : NewLookColors.light).surface,
      );
    });
  }
}
