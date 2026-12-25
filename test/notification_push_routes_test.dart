import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat/data/services/chat_push_navigation.dart';
import 'package:egy_akin/features/home/domain/usecases/get_home_usecase.dart';
import 'package:egy_akin/features/home/domain/usecases/get_role_permissions_usecase.dart';
import 'package:egy_akin/features/home/domain/usecases/get_user_me_usecase.dart';
import 'package:egy_akin/features/home/domain/usecases/upload_syndicate_card_usecase.dart';
import 'package:egy_akin/features/profile/domain/usecases/sign_out_usecase.dart';
import 'package:egy_akin/features/v4_case_team/data/case_team_api.dart';
import 'package:egy_akin/features/v4_case_team/presentation/case_requests_page.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:egy_akin/features/v4_research/data/my_research_api.dart';
import 'package:egy_akin/features/v4_research/presentation/my_research_page.dart';
import 'package:egy_akin/notification_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _GetHome implements GetHomeUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Upload implements UploadSyndicateCardUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SignOut implements SignOutUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Permissions implements GetRolePermissionsUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UserMe implements GetUserMeUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Signed in, with the home loaded.
class _Home extends HomeCubit {
  _Home()
    : super(_GetHome(), _Upload(), _SignOut(), _Permissions(), _UserMe()) {
    currentDoctorModel = const DoctorModel(id: 5);
    emit(
      HomeState.loaded(
        homeDataModel,
        currentDoctorModel,
        0,
        0,
        false,
        false,
        '',
        0,
        false,
        0,
      ),
    );
  }
}

/// Nothing loads: only where the push goes matters here.
class _CaseTeam extends Fake implements CaseTeamApi {}

class _Research implements MyResearchApi {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<Never>.error(Exception('offline'));
}

void main() {
  final opened = <RouteSettings>[];

  setUp(() {
    opened.clear();
    sl
      ..registerSingleton<HomeCubit>(_Home())
      ..registerSingleton<CaseTeamApi>(_CaseTeam())
      ..registerSingleton<MyResearchApi>(_Research());
    PatientApiSwitch.apply(4);
    NotificationServices().bindNonChatOpener();
  });
  tearDown(() async {
    ChatPushNavigation.nonChatOpener = null;
    PatientApiSwitch.apply(null);
    await sl.reset();
  });

  Future<void> open(WidgetTester tester, Map<String, dynamic> data) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            navigatorKey: navigatorKey,
            onGenerateRoute: (settings) {
              opened.add(settings);
              return MaterialPageRoute<void>(
                builder: (_) => const Text('opened'),
              );
            },
            home: const Scaffold(body: Text('home')),
          ),
        ),
      ),
    );
    ChatPushNavigation.nonChatOpener!(data);
    await tester.pumpAndSettle();
  }

  for (final type in [
    'monthly_report',
    'data_query',
    'data_access_request',
    'study_reminder',
    'study_update',
  ]) {
    testWidgets('a $type push opens My research', (tester) async {
      await open(tester, {'type': type, 'type_id': '12'});
      expect(find.byType(MyResearchPage), findsOneWidget);
    });
  }

  testWidgets('a request about a case opens Case requests', (tester) async {
    await open(tester, {'type': 'case_request', 'patient_id': '12'});
    expect(opened, isEmpty);
    expect(find.byType(CaseRequestsPage), findsOneWidget);
  });

  testWidgets('a new follower opens their profile', (tester) async {
    await open(tester, {'type': 'follow', 'type_doctor_id': '9'});
    expect(opened.single.name, AppRoutes.doctorInfoView);
  });

  testWidgets('a reminder about a patient opens their file', (tester) async {
    await open(tester, {'type': 'Other', 'patient_id': '12'});
    expect(opened.single.name, AppRoutes.patientSections);
    expect(opened.single.arguments.toString(), contains('12'));
  });

  testWidgets('any other message without a patient opens nothing', (
    tester,
  ) async {
    await open(tester, {'type': 'Other', 'type_id': '7'});
    expect(opened, isEmpty);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('the canonical type wins over the alias', (tester) async {
    await open(tester, {'type': 'other', 'notification_type': 'data_query'});
    expect(find.byType(MyResearchPage), findsOneWidget);
  });

  testWidgets('not on the v3 patient API', (tester) async {
    PatientApiSwitch.apply(3);
    await open(tester, {'type': 'data_query'});
    expect(find.byType(MyResearchPage), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });
}
