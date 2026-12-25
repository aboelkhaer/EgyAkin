import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/notification/presentation/widgets/check_notification_type.dart';
import 'package:egy_akin/features/notification/presentation/widgets/notification_tile.dart';
import 'package:egy_akin/features/v4_case_team/data/case_team_api.dart';
import 'package:egy_akin/features/v4_case_team/presentation/case_requests_page.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:egy_akin/features/v4_research/data/my_research_api.dart';
import 'package:egy_akin/features/v4_research/presentation/my_research_page.dart';
import 'package:flutter_test/flutter_test.dart';

class _Home extends Fake implements HomeCubit {
  @override
  bool get isClosed => false;
  @override
  DoctorModel get currentDoctorModel => const DoctorModel(id: 5);
  @override
  HomeModelResponse get homeDataModel => const HomeModelResponse();
  @override
  bool get hideClinicalTabs => false;
}

class _Notifications extends Cubit<NotificationState>
    implements NotificationCubit {
  _Notifications() : super(const NotificationState.initial());

  @override
  Future<void> readNotice(NotificationsModel notice) async =>
      read.add(notice.id);

  final read = <int?>[];

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Nothing loads: only where the row goes matters here.
class _CaseTeam extends Fake implements CaseTeamApi {}

class _Research implements MyResearchApi {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<Never>.error(Exception('offline'));
}

void main() {
  final opened = <String?>[];

  setUp(() {
    opened.clear();
    sl
      ..registerSingleton<HomeCubit>(_Home())
      ..registerSingleton<CaseTeamApi>(_CaseTeam())
      ..registerSingleton<MyResearchApi>(_Research());
    PatientApiSwitch.apply(4);
  });
  tearDown(() async {
    PatientApiSwitch.apply(null);
    await sl.reset();
  });

  Future<void> tap(
    WidgetTester tester,
    NotificationsModel row, {
    bool press = true,
  }) async {
    // A second row starts on the list again, not on the page just opened.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          BlocProvider<NotificationCubit>(create: (_) => _Notifications()),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            navigatorKey: navigatorKey,
            onGenerateRoute: (settings) {
              opened.add(settings.name);
              return MaterialPageRoute<void>(builder: (_) => const SizedBox());
            },
            home: Scaffold(
              body: CheckNotificationType(
                notificationModel: row,
                currentDoctorModel: const DoctorModel(id: 5),
                accountVerification: true,
                isSyndicateCardRequired: 'Verified',
                currentDoctorRole: 'User',
                currentDoctorPoints: 0,
                homeDataModel: const HomeModelResponse(),
                isDarkMode: false,
              ),
            ),
          ),
        ),
      ),
    );
    if (!press) return;
    await tester.tap(find.byType(NotificationTile));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  for (final type in [
    AppStrings.newPatient,
    'Consultation',
    AppStrings.comment,
    AppStrings.outcome,
    'Achievement',
    'Syndicate Card',
  ]) {
    testWidgets('$type without its patient or doctor opens nothing', (
      tester,
    ) async {
      await tap(tester, NotificationsModel(id: 1, type: type, content: 'row'));
      expect(opened, isEmpty);
    });
  }

  testWidgets('it says why', (tester) async {
    // The app shows one message in a few seconds at most.
    await tester.runAsync(
      () => Future<void>.delayed(
        const Duration(seconds: AppStrings.snackBarDelay, milliseconds: 100),
      ),
    );
    await tap(
      tester,
      const NotificationsModel(id: 1, type: AppStrings.newPatient),
    );
    expect(find.text(AppStrings.notificationFileUnavailable), findsOneWidget);
  });

  testWidgets("a colleague's achievement opens their profile", (tester) async {
    await tap(
      tester,
      const NotificationsModel(
        id: 1,
        type: 'Achievement',
        typeDoctor: TypeDoctorForNotificationModel(id: 9),
      ),
    );
    expect(opened, [AppRoutes.doctorInfoView]);
  });

  testWidgets('a new patient still opens their file', (tester) async {
    await tap(
      tester,
      const NotificationsModel(
        id: 1,
        type: AppStrings.newPatient,
        patient: PatientNotificationModel(id: '12'),
      ),
    );
    expect(opened, [AppRoutes.patientSections]);
  });

  testWidgets('a request about a case opens Case requests, not its file', (
    tester,
  ) async {
    await tap(
      tester,
      const NotificationsModel(
        id: 1,
        type: 'Other',
        opens: 'case_requests',
        patient: PatientNotificationModel(id: '12'),
      ),
    );
    expect(opened, isEmpty);
    expect(find.byType(CaseRequestsPage), findsOneWidget);
  });

  testWidgets('a reminder about a patient opens their file', (tester) async {
    await tap(
      tester,
      const NotificationsModel(
        id: 1,
        type: 'Other',
        patient: PatientNotificationModel(id: '12'),
      ),
    );
    expect(opened, [AppRoutes.patientSections]);
    expect(find.byType(MyResearchPage), findsNothing);
  });

  testWidgets('a data request opens My research', (tester) async {
    await tap(
      tester,
      const NotificationsModel(
        id: 1,
        type: 'Other',
        typeId: 3,
        opens: 'research',
      ),
    );
    expect(find.byType(MyResearchPage), findsOneWidget);
  });

  for (final opens in [
    'research_access',
    'research_review',
    'question_review',
    'registry_question',
    'registry_query',
  ]) {
    testWidgets('a notice that names $opens leads somewhere', (tester) async {
      await tap(
        tester,
        NotificationsModel(id: 1, type: 'Other', typeId: 3, opens: opens),
        press: false,
      );
      expect(find.byKey(const ValueKey('notification-arrow')), findsOneWidget);
    });
  }

  testWidgets('other rows, and v3 screens, stay where they are', (
    tester,
  ) async {
    await tap(tester, const NotificationsModel(id: 1, type: 'Other'));
    expect(find.byType(MyResearchPage), findsNothing);
    expect(find.byKey(const ValueKey('notification-arrow')), findsNothing);
    PatientApiSwitch.apply(3);
    await tap(
      tester,
      const NotificationsModel(
        id: 1,
        type: 'Other',
        typeId: 3,
        opens: 'research',
      ),
    );
    expect(find.byType(MyResearchPage), findsNothing);
  });

  testWidgets('news about an administrator page does not open My research', (
    tester,
  ) async {
    await tap(
      tester,
      const NotificationsModel(id: 1, type: 'Other', typeId: 3),
    );
    expect(find.byType(MyResearchPage), findsNothing);
  });

  testWidgets('an outcome reminder opens the outcome', (tester) async {
    await tap(
      tester,
      const NotificationsModel(
        id: 1,
        type: 'Other',
        opens: 'outcome',
        patient: PatientNotificationModel(id: '12'),
      ),
    );
    expect(opened, [AppRoutes.patientSections]);
  });

  testWidgets('a request to join opens the group, a follower their profile', (
    tester,
  ) async {
    await tap(
      tester,
      const NotificationsModel(
        id: 1,
        type: 'group_join_request',
        typeId: 4,
        opens: 'group_requests',
      ),
    );
    await tap(
      tester,
      const NotificationsModel(
        id: 2,
        type: 'Other',
        opens: 'doctor_profile',
        typeDoctor: TypeDoctorForNotificationModel(id: 9),
      ),
    );
    expect(opened, [
      AppRoutes.groupDetailsInCommunity,
      AppRoutes.doctorInfoView,
    ]);
  });
}
