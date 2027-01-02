import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_add_patient/presentation/add_patient_v4_screen.dart';
import 'package:egy_akin/features/v4_case_team/data/case_team_api.dart';
import 'package:egy_akin/features/v4_case_team/presentation/ask_for_case.dart';
import 'package:egy_akin/features/v4_case_team/presentation/care_team_members.dart';
import 'package:egy_akin/features/v4_case_team/presentation/case_requests_notice.dart';
import 'package:egy_akin/features/v4_case_team/presentation/case_requests_page.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart'
    as v4;
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/widgets/overview_cards.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

const _mona = CaseColleague(
  id: '7',
  name: 'Mona Samir',
  specialty: 'ICU',
  workplace: 'Kasr Al Ainy',
);

class _Api implements CaseTeamApi {
  List<TeamRequest> waiting = [];
  List<TeamRequest> sent = [];
  List<TeamRequest> aboutCase = [];
  PatientApiException? error;
  final done = <String>[];

  Future<String> _say(String what) async {
    final error = this.error;
    if (error != null) throw error;
    done.add(what);
    return 'Server says $what';
  }

  @override
  Future<CaseRequests> requests() async {
    final error = this.error;
    if (error != null) throw error;
    return (waiting: waiting, sent: sent);
  }

  @override
  Future<List<TeamRequest>> about(String patientId) async => aboutCase;

  @override
  Future<String> offer(
    String patientId, {
    required TeamRequestKind kind,
    required String colleagueId,
  }) => _say('${kind.name} $patientId $colleagueId');

  @override
  Future<String> ask(String patientId, {String? message}) =>
      _say('ask $patientId $message');

  @override
  Future<String> accept(String requestId) async {
    final said = await _say('accept $requestId');
    waiting = [];
    return said;
  }

  @override
  Future<String> decline(String requestId) async {
    final said = await _say('decline $requestId');
    waiting = [];
    return said;
  }

  @override
  Future<String> cancel(String requestId) async {
    final said = await _say('cancel $requestId');
    sent = [];
    aboutCase = [];
    return said;
  }

  @override
  Future<void> remove(String patientId, String memberId) =>
      _say('remove $patientId $memberId');
}

TeamRequest _request(String type, {String id = '3'}) => TeamRequest.fromJson({
  'id': id,
  'type': type,
  'message': 'She is in my ward now',
  'from': {'id': 7, 'name': 'Mona Samir', 'specialty': 'ICU'},
  'to': type == 'takeover' ? null : {'id': 5, 'name': 'Ali Hassan'},
  'card': {'patient_id': 45, 'age': 54, 'gender': 'male', 'can_open': false},
})!;

/// The file as its server answer says it, for the signed-in doctor 5.
PatientOverview _file({
  bool manage = true,
  String owner = '5',
  bool hasDoctor = true,
  String? ownerImage,
}) => PatientOverview.fromResponse({
  'data': {
  'id': 45,
  'is_owner': manage,
  'has_doctor': hasDoctor,
  'care_team': [
    if (hasDoctor)
      {
        'id': int.parse(owner),
        'name': 'Ali Hassan',
        'image': ?ownerImage,
        'role': 'owner',
      },
    {
      'id': 9,
      'name': 'Sara Adel',
      // What the server sends for a doctor without a photo.
      'image': 'https://test.example/images/logo.jpg',
      'role': 'contributor',
    },
  ],
  'permissions': {'edit': true, 'manage_care_team': manage},
  },
});

void main() {
  Future<void> pump(WidgetTester tester, Widget child) async {
    await pumpDesktop(
      tester,
      NewLookTheme(
        child: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String key) async {
    final finder = find.byKey(ValueKey(key));
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> write(WidgetTester tester, String key, String text) async {
    await tester.enterText(
      find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(EditableText),
      ),
      text,
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));
  }

  group('a file found by its number', () {
    v4.PatientCard card(Map<String, dynamic> more) =>
        v4.PatientCard.fromJson({'patient_id': 45, ...more})!;

    testWidgets('of another doctor: ask, never "View file"', (tester) async {
      final api = _Api();
      sl.registerSingleton<CaseTeamApi>(api);
      addTearDown(sl.reset);
      await pump(
        tester,
        ExistingFileCard(
          card: card({
            'owner': {'name': 'Dr. Mona'},
            'can_open': false,
            'has_doctor': true,
          }),
          onOpen: () => fail('the file is closed'),
        ),
      );
      expect(find.byKey(const ValueKey('existing-open')), findsNothing);
      expect(
        find.text('This case is with Dr. Mona. Only they can let you in.'),
        findsOneWidget,
      );
      await tap(tester, 'case-ask');
      await write(tester, 'case-ask-note', 'In my ward');
      await tap(tester, 'case-ask-send');
      expect(api.done, ['ask 45 In my ward']);
      expect(find.byKey(const ValueKey('case-asked')), findsOneWidget);
      expect(find.byKey(const ValueKey('case-ask')), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    }, variant: desktopWidths);

    testWidgets('without a doctor: ask to follow it; a refusal says why', (
      tester,
    ) async {
      final api = _Api()
        ..error = const PatientApiException(
          PatientApiFailure.invalid,
          message: 'You already asked for this case.',
        );
      await pump(
        tester,
        AskForCase(patientId: '45', hasDoctor: false, api: api),
      );
      expect(find.text('This case has no doctor now.'), findsOneWidget);
      await tap(tester, 'case-ask');
      await tap(tester, 'case-ask-send');
      expect(find.text('You already asked for this case.'), findsOneWidget);
      expect(find.byKey(const ValueKey('case-asked')), findsNothing);
    }, variant: desktopWidths);

    testWidgets('of the doctor: their own patient, with the name', (
      tester,
    ) async {
      var opened = 0;
      await pump(
        tester,
        ExistingFileCard(
          card: card({
            'is_owner': true,
            'can_open': true,
            'name': 'Hoda Kamal',
            'owner': {'name': 'Dr. Ali'},
          }),
          onOpen: () => opened++,
        ),
      );
      expect(find.text('Hoda Kamal'), findsOneWidget);
      expect(find.textContaining('Your patient'), findsOneWidget);
      expect(find.textContaining('Dr. Ali'), findsNothing);
      await tap(tester, 'existing-open');
      expect(opened, 1);
    }, variant: desktopWidths);
  });

  group('Case requests', () {
    testWidgets('accept, then open the case from the same page', (
      tester,
    ) async {
      final api = _Api()..waiting = [_request('invite')];
      final opened = <String>[];
      var changed = 0;
      await pumpDesktop(
        tester,
        NewLookTheme(
          child: CaseRequestsPage(
            api: api,
            onOpenFile: opened.add,
            onTeamChanged: () => changed++,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Mona Samir invites you to work on this case'),
        findsOneWidget,
      );
      expect(find.text('Case #45 · 54 · Male'), findsOneWidget);
      expect(find.textContaining('She is in my ward now'), findsOneWidget);
      await tap(tester, 'case-accept-3');
      expect(api.done, ['accept 3']);
      expect(changed, 1);
      expect(find.byKey(const ValueKey('case-accept-3')), findsNothing);
      await tap(tester, 'case-joined-open-45');
      expect(opened, ['45']);
      expect(tester.takeException(), isNull);
    }, variant: desktopWidths);

    testWidgets('decline and take back', (tester) async {
      final api = _Api()
        ..waiting = [_request('ask')]
        ..sent = [_request('takeover', id: '4')];
      await pumpDesktop(
        tester,
        NewLookTheme(
          child: CaseRequestsPage(
            api: api,
            onOpenFile: (_) {},
            onTeamChanged: () => fail('no case was gained'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Mona Samir asks to join your case'), findsOneWidget);
      expect(
        find.text(
          'You asked to follow this case. The EGYAKIN team answers you.',
        ),
        findsOneWidget,
      );
      await tap(tester, 'case-decline-3');
      await tap(tester, 'case-cancel-4');
      expect(api.done, ['decline 3', 'cancel 4']);
      expect(
        find.text('No one waits for an answer from you.'),
        findsOneWidget,
      );
      await tester.pumpAndSettle(const Duration(seconds: 5));
    }, variant: desktopWidths);

    testWidgets('the line in Patients shows only when someone waits', (
      tester,
    ) async {
      final api = _Api();
      var opened = 0;
      Widget line(Key key) => CaseRequestsNotice(
        key: key,
        api: api,
        open: (_) async => opened++,
      );
      await pump(tester, line(const ValueKey(1)));
      final notice = find.byKey(const ValueKey('case-requests-notice'));
      expect(notice, findsNothing);

      api.waiting = [_request('ask')];
      await pump(tester, line(const ValueKey(2)));
      expect(notice, findsOneWidget);
      api.waiting = [];
      await tester.tap(notice);
      await tester.pumpAndSettle();
      expect(opened, 1);
      expect(notice, findsNothing, reason: 'answered on that page');

      api.error = const PatientApiException(PatientApiFailure.offline);
      await pump(tester, line(const ValueKey(3)));
      expect(notice, findsNothing);
    }, variant: desktopWidths);
  });

  group('Care team', () {
    late _Api api;
    late int changed;
    late int left;
    setUp(() {
      api = _Api();
      changed = left = 0;
    });

    Widget team(PatientOverview file) => CareTeamMembers(
      api: api,
      overview: file,
      myId: '5',
      onChanged: () => changed++,
      onLeft: () => left++,
      find: (_) async => const [
        _mona,
        CaseColleague(id: '9', name: 'Sara Adel'),
      ],
      openRequests: (_) async {},
    );

    testWidgets('a doctor shows with their photo, or the letter without one', (
      tester,
    ) async {
      const photo = 'https://test.example/storage/profile_images/ali.jpg';
      await pump(tester, team(_file(ownerImage: photo)));
      final shown = tester.widget<CachedNetworkImage>(
        find.byType(CachedNetworkImage),
      );
      expect(shown.imageUrl, photo);
      expect(find.text('S'), findsOneWidget);
      // While it loads, or when it fails, the letter stands there.
      expect(find.text('A'), findsOneWidget);

      await pump(tester, CareTeamCard(overview: _file(ownerImage: photo)));
      expect(find.byType(CachedNetworkImage), findsOneWidget);
      expect(find.text('S'), findsOneWidget);
    }, variant: desktopWidths);

    testWidgets('its doctor invites someone who is not on it yet', (
      tester,
    ) async {
      await pump(tester, team(_file()));
      await tap(tester, 'care-team-add');
      await write(tester, 'colleague-search', 'sa');
      expect(find.byKey(const ValueKey('colleague-pick-7')), findsOneWidget);
      expect(find.byKey(const ValueKey('colleague-pick-9')), findsNothing);
      api.aboutCase = [
        TeamRequest.fromJson({
          'id': 8,
          'type': 'invite',
          'from': {'id': 5, 'name': 'Ali Hassan'},
          'to': {'id': 7, 'name': 'Mona Samir'},
        })!,
      ];
      await tap(tester, 'colleague-pick-7');
      expect(api.done, ['invite 45 7']);
      expect(find.text('Invited, not answered yet'), findsOneWidget);
      await tap(tester, 'care-team-cancel-8');
      expect(api.done.last, 'cancel 8');
      expect(find.text('Invited, not answered yet'), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    }, variant: desktopWidths);

    testWidgets('handing over asks first', (tester) async {
      await pump(tester, team(_file()));
      await tap(tester, 'care-team-hand-over');
      await write(tester, 'colleague-search', 'mona');
      await tap(tester, 'colleague-pick-7');
      expect(find.text('Hand the case to Mona Samir?'), findsOneWidget);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      expect(api.done, isEmpty);
    }, variant: desktopWidths);

    testWidgets('taking someone off asks first, then reads the file again', (
      tester,
    ) async {
      await pump(tester, team(_file()));
      await tap(tester, 'care-team-remove-9');
      expect(api.done, isEmpty);
      await tester.tap(find.text('Take off the team').last);
      await tester.pumpAndSettle();
      expect(api.done, ['remove 45 9']);
      expect((changed, left), (1, 0));
    }, variant: desktopWidths);

    testWidgets('a colleague manages nothing, and may leave', (tester) async {
      await pump(
        tester,
        CareTeamMembers(
          api: api,
          overview: _file(manage: false, owner: '6'),
          myId: '9',
          onChanged: () => changed++,
          onLeft: () => left++,
        ),
      );
      expect(find.byKey(const ValueKey('care-team-add')), findsNothing);
      expect(find.byKey(const ValueKey('care-team-hand-over')), findsNothing);
      expect(find.byKey(const ValueKey('care-team-remove-9')), findsNothing);
      await tap(tester, 'care-team-leave');
      await tester.tap(find.text('Leave the team').last);
      await tester.pumpAndSettle();
      expect(api.done, ['remove 45 9']);
      expect((changed, left), (0, 1));
    }, variant: desktopWidths);

    testWidgets('a case whose doctor is gone can be asked for', (
      tester,
    ) async {
      await pump(
        tester,
        CareTeamMembers(
          api: api,
          overview: _file(manage: false, hasDoctor: false),
          myId: '9',
          onChanged: () {},
          onLeft: () {},
        ),
      );
      expect(find.text('This case has no doctor now.'), findsOneWidget);
      await tap(tester, 'case-ask');
      await tap(tester, 'case-ask-send');
      expect(api.done, ['ask 45 ']);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    }, variant: desktopWidths);
  });

  test('requests of a kind the app does not know are left out', () {
    expect(
      TeamRequest.listFrom([
        {'id': 1, 'type': 'later'},
        {'id': 2, 'type': 'ask'},
        'x',
      ]).map((r) => r.id),
      ['2'],
    );
  });
}
