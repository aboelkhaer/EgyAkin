import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:egy_akin/app/services/deep_link_handler.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/authentication/domain/usecases/sign_in_with_apple_usecase.dart';
import 'package:egy_akin/features/authentication/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:egy_akin/features/v4_centers/data/center_invite_link.dart';
import 'package:egy_akin/features/v4_centers/data/centers_api.dart';
import 'package:egy_akin/features/v4_centers/presentation/assistant_banner.dart';
import 'package:egy_akin/features/v4_centers/presentation/assistant_home_section.dart';
import 'package:egy_akin/features/v4_centers/presentation/center_invite_notice.dart';
import 'package:egy_akin/features/v4_centers/presentation/center_invite_question.dart';
import 'package:egy_akin/features/v4_centers/presentation/profile_center_card.dart';
import 'package:egy_akin/features/v4_centers/presentation/study_tag_sheet.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/widgets/overview_cards.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart' as v4;
import 'package:egy_akin/features/v4_patients_list/presentation/patients_list_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

PatientApiException _http(int status) => PatientApiException.fromDio(
  DioException(
    requestOptions: RequestOptions(path: '/'),
    response: Response(
      requestOptions: RequestOptions(path: '/'),
      statusCode: status,
      data: const {'value': false},
    ),
  ),
);

const _supervisor = {'id': 12, 'name': 'Mona Adel'};

class _Api implements CentersApi {
  final calls = <String>[];
  bool centersFail = false;
  bool noCenters = false;
  bool myCentersFail = false;
  Map<String, dynamic>? main;
  Map<String, dynamic> assistant = const {'is_assistant': false};
  int inviteStatus = 200;
  Map<String, dynamic> invite = {
    'center': _c('centers.json')['data'][0],
    'invited_by': {'name': 'Dr. Hany Salem'},
    'expires_at': '2099-12-31T22:00:00Z',
    'expired': false,
  };

  @override
  Future<List<v4.Center>> centers({String? search}) async {
    calls.add('centers:${search ?? ''}');
    if (centersFail) throw _http(500);
    if (noCenters) return const [];
    return v4.Center.listFromResponse(_c('centers.json'));
  }

  @override
  Future<v4.Center?> requestCenter({
    required String name,
    String? governorate,
    String? city,
  }) async {
    calls.add('request:$name:${governorate ?? ''}:${city ?? ''}');
    return v4.Center.fromJson({'id': 77, 'name': name, 'verified': false});
  }

  @override
  Future<v4.MyCenters> myCenters() async {
    calls.add('me/centers');
    if (myCentersFail) throw _http(404);
    return v4.MyCenters.fromResponse({
      'data': {'main_center': main, 'centers': []},
    });
  }

  @override
  Future<v4.MyCenters> setMainCenter(String centerId) async {
    calls.add('main:$centerId');
    return const v4.MyCenters();
  }

  @override
  Future<v4.CenterInvite> centerInvite(String token) async {
    calls.add('invite:$token');
    if (inviteStatus != 200) throw _http(inviteStatus);
    return v4.CenterInvite.fromResponse(token, {'data': invite});
  }

  @override
  Future<v4.Center?> acceptCenterInvite(String token) async {
    calls.add('accept:$token');
    return null;
  }

  @override
  Future<List<v4.Study>> studies() async {
    calls.add('studies');
    return v4.Study.listFromResponse(_c('studies.json'));
  }

  @override
  Future<v4.Study?> createStudy({
    required String name,
    required String type,
    String? supervisorName,
  }) async {
    calls.add('create:$name:$type:${supervisorName ?? ''}');
    return v4.Study(id: '9', name: name, type: type);
  }

  @override
  Future<v4.Study?> tagStudy(String studyId, String patientId) async {
    calls.add('tag:$studyId:$patientId');
    return v4.Study(id: studyId, name: 'tagged');
  }

  @override
  Future<v4.AssistantStatus> assistantStatus() async {
    calls.add('assistant');
    return v4.AssistantStatus.fromResponse({'data': assistant});
  }

  @override
  Future<v4.AssistantStatus> setSupervisor(String doctorId) async {
    calls.add('supervisor:$doctorId');
    return v4.AssistantStatus.fromResponse({
      'data': {'is_assistant': true, 'supervisor': _supervisor},
    });
  }

  @override
  Future<List<v4.SupervisorDoctor>> searchSupervisors(String search) async {
    calls.add('search:$search');
    return v4.SupervisorDoctor.listFromResponse({
      'data': [
        {..._supervisor, 'center': _c('centers.json')['data'][0]},
      ],
    });
  }
}

class _SignIn implements SignInUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Register implements RegisterUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Google implements SignInWithGoogleUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Apple implements SignInWithAppleUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('center invite link', () {
    test('reads the token from the website and app links only', () {
      String? t(String s) => CenterInviteLink.extractToken(Uri.parse(s));
      expect(
        t('https://egyakin.com/tools/invite/c7Jx2pQe9LmA'),
        'c7Jx2pQe9LmA',
      );
      expect(t('https://test.egyakin.com/tools/invite/abc_12'), 'abc_12');
      expect(t('egyakin://center-invite/c7Jx2pQe9LmA'), isNull);
      expect(t('egyakin:///center-invite/c7Jx2pQe9LmA'), isNull);
      expect(t('https://evil.example/tools/invite/c7Jx2pQe9LmA'), isNull);
      expect(t('https://egyakin.com/invite/c7Jx2pQe9LmA'), isNull);
      expect(t('egyakin://invite/c7Jx2pQe9LmA'), isNull);
      expect(t('https://egyakin.com/tools/invite/a%20b'), isNull);
    });

    test('the consultation invite link is unchanged', () {
      String? t(String s) => DeepLinkHandler.extractInviteToken(Uri.parse(s));
      expect(t('https://test.egyakin.com/invite/tok123'), 'tok123');
      expect(t('egyakin://invite/tok123'), 'tok123');
      expect(t('https://egyakin.com/tools/invite/tok123'), isNull);
    });

    test('stores, reads and clears the pending token', () async {
      expect(await CenterInviteLink.pending(), isNull);
      await CenterInviteLink.store('tok123');
      expect(await CenterInviteLink.pending(), 'tok123');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('pending_invite_token'), isNull);
      await CenterInviteLink.clear();
      expect(await CenterInviteLink.pending(), isNull);
    });

    test('sign-up sends center_token apart from invite_token', () async {
      final cubit = AuthenticationCubit(
        _SignIn(),
        _Register(),
        _Google(),
        _Apple(),
      );
      addTearDown(cubit.close);
      expect(cubit.registerBodyForTest('d').containsKey('center_token'), false);
      cubit.applyCenterToken('tok123');
      cubit.applyInviteToken('inv9');
      final body = cubit.registerBodyForTest('d');
      expect(body['center_token'], 'tok123');
      expect(body['invite_token'], 'inv9');
      cubit.applyCenterToken(null);
      expect(cubit.registerBodyForTest('d').containsKey('center_token'), false);
      // A colleague's invite is a third key, sent only when there is one.
      expect(body.containsKey('doctor_token'), false);
      cubit.registerDoctorToken = 'dr-1';
      expect(cubit.registerBodyForTest('d')['doctor_token'], 'dr-1');
    });
  });

  group('models', () {
    test('study from the contract fixture', () {
      final s = v4.Study.listFromResponse(_c('studies.json')).single;
      expect(s.id, '4');
      expect(s.type, 'thesis');
      expect(s.ethicsRef, 'MS.21.03.1452');
      expect(s.center?.id, '3');
      expect(s.patientsCount, 38);
    });

    test('invite, centers and assistant read tolerantly', () {
      final invite = v4.CenterInvite.fromResponse('t', {
        'data': {
          'center': {'id': 3, 'name': 'Mansoura'},
          'invited_by': {'name': 'Dr. Hany'},
          'expired': true,
        },
      });
      expect(invite.center?.name, 'Mansoura');
      expect(invite.invitedBy, 'Dr. Hany');
      expect(invite.expired, true);
      expect(v4.CenterInvite.fromResponse('t', null).center, isNull);
      expect(v4.MyCenters.fromResponse({}).main, isNull);
      final a = v4.AssistantStatus.fromResponse({
        'data': {'is_assistant': true, 'supervisor': _supervisor},
      });
      expect(a.isAssistant, true);
      expect(a.supervisor?.name, 'Mona Adel');
      expect(v4.AssistantStatus.fromResponse('x').isAssistant, false);
    });

    test('a failing status call reads as not an assistant', () async {
      final api = _ThrowingAssistant();
      expect((await AssistantSession.of(api)).isAssistant, false);
    });
  });

  group('screens', () {
    final looks = ValueVariant<(double, bool, bool)>({
      (390, false, false),
      (390, true, true),
      (1280, false, false),
      (1280, true, false),
    });

    Future<void> pump(WidgetTester tester, Widget child) async {
      final (width, dark, rtl) = looks.currentValue!;
      final size = Size(width, 1600);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
            BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          ],
          child: ScreenUtilInit(
            designSize: responsiveDesignSize(size),
            builder: (_, __) => MaterialApp(
              theme: ThemeData(
                brightness: dark ? Brightness.dark : Brightness.light,
              ),
              builder: (context, c) => Directionality(
                textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                child: c!,
              ),
              home: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, String key) async {
      final f = find.byKey(ValueKey(key));
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Future<void> type(WidgetTester tester, String key, String text) async {
      final f = find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(TextFormField),
      );
      await tester.ensureVisible(f);
      await tester.enterText(f, text);
      await tester.pumpAndSettle();
    }

    testWidgets('study sheet tags an existing study', (tester) async {
      final api = _Api();
      v4.Study? result;
      await pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            key: const ValueKey('open'),
            onPressed: () async => result = await showStudyTagSheet(
              context,
              api: api,
              patientId: '45',
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tap(tester, 'open');
      expect(find.byKey(const ValueKey('study-4')), findsOneWidget);
      expect(find.textContaining('38'), findsOneWidget);
      await tap(tester, 'study-4');
      await tap(tester, 'study-save');
      expect(api.calls, ['studies', 'tag:4:45']);
      expect(result?.id, '4');
      expect(tester.takeException(), isNull);
    }, variant: looks);

    testWidgets('study sheet makes a new paper and tags it', (tester) async {
      final api = _Api();
      await pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            key: const ValueKey('open'),
            onPressed: () => showStudyTagSheet(
              context,
              api: api,
              patientId: '45',
              taggedIds: {'4'},
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tap(tester, 'open');
      // Already tagged: not selectable.
      await tap(tester, 'study-4');
      final save = tester.widget<NLPrimaryButton>(
        find.byKey(const ValueKey('study-save')),
      );
      expect(save.onPressed, isNull);
      await tap(tester, 'study-new');
      await type(tester, 'study-name', 'Contrast AKI paper');
      await tester.tap(find.text('Observational'));
      await tester.pumpAndSettle();
      await type(tester, 'study-supervisor', 'Prof. Ali');
      await tap(tester, 'study-save');
      expect(api.calls, [
        'studies',
        'create:Contrast AKI paper:observational:Prof. Ali',
        'tag:9:45',
      ]);
    }, variant: looks);

    testWidgets('profile center: pick, request new, hidden on failure', (
      tester,
    ) async {
      final api = _Api();
      await pump(tester, ProfileCenterCard(api: api, debounce: Duration.zero));
      expect(find.text('Pick your center'), findsOneWidget);
      expect(find.byKey(const ValueKey('profile-supervisor')), findsNothing);
      await tap(tester, 'profile-center');
      expect(find.byKey(const ValueKey('center-pick-18')), findsOneWidget);
      expect(find.text('Waiting for review'), findsOneWidget);
      await tap(tester, 'center-pick-3');
      expect(api.calls, contains('main:3'));
      expect(find.text('Mansoura University Hospital'), findsOneWidget);

      await tap(tester, 'profile-center');
      await tap(tester, 'center-request');
      await type(tester, 'center-request-name', 'Talkha Dialysis Unit');
      await type(tester, 'center-request-city', 'Talkha');
      await tap(tester, 'center-request-send');
      expect(api.calls, contains('request:Talkha Dialysis Unit::Talkha'));
      expect(api.calls.last, 'main:77');
      expect(find.text('Waiting for review'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, variant: looks);

    testWidgets('center picker: nothing found, then a request and back', (
      tester,
    ) async {
      final api = _Api();
      await pump(tester, ProfileCenterCard(api: api, debounce: Duration.zero));
      await tap(tester, 'profile-center');
      expect(find.text('Mansoura · Dakahlia'), findsNWidgets(2));
      api.noCenters = true;
      await type(tester, 'center-search', 'Talkha');
      expect(find.byKey(const ValueKey('center-none')), findsOneWidget);
      await tap(tester, 'center-request');
      expect(find.text('Talkha'), findsOneWidget);
      await tap(tester, 'center-request-back');
      expect(find.byKey(const ValueKey('center-search')), findsOneWidget);
      expect(find.byKey(const ValueKey('center-none')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, variant: looks);

    testWidgets('profile center offers a retry when it cannot load', (
      tester,
    ) async {
      final api = _Api()..myCentersFail = true;
      await pump(tester, ProfileCenterCard(api: api));
      expect(find.byKey(const ValueKey('profile-center-card')), findsNothing);
      api.myCentersFail = false;
      await tap(tester, 'profile-center-retry');
      expect(find.byKey(const ValueKey('profile-center-card')), findsOneWidget);
    }, variant: looks);

    testWidgets('assistant: banner, supervisor picker, profile row', (
      tester,
    ) async {
      final api = _Api()..assistant = {'is_assistant': true};
      await pump(
        tester,
        Column(
          children: [
            AssistantBanner(api: api),
            ProfileCenterCard(api: api, debounce: Duration.zero),
          ],
        ),
      );
      expect(
        find.byKey(const ValueKey('assistant-pick-supervisor')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('profile-supervisor')), findsOneWidget);
      await tap(tester, 'assistant-pick-supervisor');
      await type(tester, 'supervisor-search', 'Mo');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tap(tester, 'supervisor-12');
      await tap(tester, 'supervisor-save');
      expect(api.calls, containsAll(['search:Mo', 'supervisor:12']));
      expect(find.byKey(const ValueKey('assistant-banner')), findsOneWidget);
      // The server's name carries "Dr." when the doctor wrote it: never twice.
      expect(find.text('You enter data for Mona Adel'), findsOneWidget);
    }, variant: looks);

    testWidgets('an assistant without a center is told how to join', (
      tester,
    ) async {
      final api = _Api()
        ..assistant = {'is_assistant': true}
        ..main = null;
      await pump(tester, AssistantBanner(api: api));
      await tap(tester, 'assistant-pick-supervisor');
      expect(
        find.byKey(const ValueKey('supervisor-no-center')),
        findsOneWidget,
      );
    }, variant: looks);

    testWidgets('Home of a data assistant: the doctor and their cases', (
      tester,
    ) async {
      final api = _Api()
        ..assistant = {'is_assistant': true, 'supervisor': _supervisor};
      final calls = <String>[];
      var fail = true;
      await pump(
        tester,
        AssistantHomeSection(
          api: api,
          loadCases: () async {
            if (fail) throw _http(500);
            return [
              v4.PatientListItem.fromJson({'id': 31, 'name': 'EG-31'})!,
            ];
          },
          onOpen: (item) => calls.add('open:${item.id}'),
          onNewPatient: () => calls.add('new'),
          onSeeAll: () => calls.add('all'),
        ),
      );
      expect(find.text('You enter data for Mona Adel'), findsOneWidget);
      fail = false;
      await tap(tester, 'assistant-cases-retry');
      await tap(tester, 'assistant-new-patient');
      await tap(tester, 'assistant-see-all');
      await tester.tap(find.byType(PatientListRow));
      expect(calls, ['new', 'all', 'open:31']);
      expect(tester.takeException(), isNull);
    }, variant: looks);

    testWidgets('care team card offers Add to a study', (tester) async {
      final o = PatientOverview.fromResponse(_c('patient-overview-owner.json'));
      expect(o.studyIds.length, o.studies.length);
      var taps = 0;
      await pump(tester, CareTeamCard(overview: o, onAddStudy: () => taps++));
      await tap(tester, 'overview-add-study');
      expect(taps, 1);
      await pump(tester, CareTeamCard(overview: o));
      expect(find.byKey(const ValueKey('overview-add-study')), findsNothing);
    }, variant: looks);

    testWidgets('no banner for a doctor who is not an assistant', (
      tester,
    ) async {
      await pump(tester, AssistantBanner(api: _Api()));
      expect(find.byType(NLNotice), findsNothing);
    }, variant: looks);

    Future<void> ask(WidgetTester tester, _Api api) async {
      await CenterInviteLink.store('c7Jx2pQe9LmA');
      await pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => askToJoinCenter(context, api),
            child: const Text('go'),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
    }

    testWidgets('an invite joins only when the doctor says so', (tester) async {
      final api = _Api();
      await ask(tester, api);
      expect(find.byKey(const ValueKey('center-invite-question')), findsOne);
      expect(api.calls.where((c) => c.startsWith('accept')), isEmpty);
      await tester.tap(find.byKey(const ValueKey('center-invite-not-now')));
      await tester.pumpAndSettle();
      expect(api.calls.where((c) => c.startsWith('accept')), isEmpty);
      expect(await CenterInviteLink.pending(), isNull);

      await ask(tester, api);
      await tester.tap(find.byKey(const ValueKey('center-invite-join')));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(api.calls.last, 'accept:c7Jx2pQe9LmA');
      expect(await CenterInviteLink.pending(), isNull);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    }, variant: looks);

    testWidgets('a dead invite asks nothing, no answer keeps it', (
      tester,
    ) async {
      final api = _Api()..inviteStatus = 500;
      await ask(tester, api);
      expect(
        find.byKey(const ValueKey('center-invite-question')),
        findsNothing,
      );
      expect(await CenterInviteLink.pending(), isNotNull);
      api.inviteStatus = 404;
      await ask(tester, api);
      expect(
        find.byKey(const ValueKey('center-invite-question')),
        findsNothing,
      );
      expect(await CenterInviteLink.pending(), isNull);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    }, variant: looks);

    testWidgets('invite shows the locked center and who invited', (
      tester,
    ) async {
      final api = _Api();
      await pump(tester, CenterInviteNotice(api: api, token: 'c7Jx2pQe9LmA'));
      expect(find.byKey(const ValueKey('center-invite')), findsOneWidget);
      expect(find.text('Mansoura University Hospital'), findsOneWidget);
      expect(find.text('Invited by Dr. Hany Salem'), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
    }, variant: looks);

    testWidgets('expired invite drops the token', (tester) async {
      for (final api in [
        _Api()..inviteStatus = 410,
        _Api()..invite = {'expired': true},
      ]) {
        var expired = 0;
        await pump(
          tester,
          CenterInviteNotice(
            key: UniqueKey(),
            api: api,
            token: 'old',
            onExpired: () => expired++,
          ),
        );
        expect(
          find.byKey(const ValueKey('center-invite-expired')),
          findsOneWidget,
        );
        expect(expired, 1);
      }
    }, variant: looks);

    testWidgets('invite lookup failure keeps a plain line', (tester) async {
      var expired = 0;
      await pump(
        tester,
        CenterInviteNotice(
          api: _Api()..inviteStatus = 500,
          token: 'tok',
          onExpired: () => expired++,
        ),
      );
      expect(
        find.byKey(const ValueKey('center-invite-generic')),
        findsOneWidget,
      );
      expect(expired, 0);
    }, variant: looks);
  });
}

class _ThrowingAssistant extends _Api {
  @override
  Future<v4.AssistantStatus> assistantStatus() async => throw _http(500);
}
