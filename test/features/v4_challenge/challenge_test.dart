import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_challenge/data/challenge_api.dart';
import 'package:egy_akin/features/v4_challenge/data/challenge_models.dart';
import 'package:egy_akin/features/v4_challenge/presentation/challenge_links.dart';
import 'package:egy_akin/features/v4_challenge/presentation/pages/challenge_page.dart';
import 'package:egy_akin/features/v4_challenge/presentation/pages/leaderboard_page.dart';
import 'package:egy_akin/features/v4_challenge/presentation/widgets/challenge_home_card.dart';
import 'package:egy_akin/features/v4_challenge/presentation/widgets/leaderboard_view.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import '../v4_doctor_profile/profile_harness.dart';

/// The challenge in [name] with three questions (the fixtures have one).
/// Each test passes its own [id]: answers not sent yet are kept by it.
Challenge _challenge(
  String name, {
  int id = 3,
  void Function(Map<String, dynamic> data)? change,
}) {
  final body = contract(name);
  final data = body['data'] as Map<String, dynamic>;
  data['id'] = id;
  final questions = data['questions'] as List;
  if (questions.isNotEmpty) {
    data['questions'] = [
      for (var i = 0; i < 3; i++) {...questions.single as Map, 'id': 11 + i},
    ];
  }
  change?.call(data);
  return Challenge.fromResponse(body)!;
}

class _Api implements ChallengeApi {
  _Api({this.id = 3});

  final int id;
  late Challenge? now = _challenge('challenge-ready.json', id: id);
  Leaderboard board = Leaderboard.fromResponse(contract('leaderboard.json'))!;
  Object? readError;
  Object? error;
  Object? boardError;
  Completer<void>? hold;
  final calls = <String>[];

  @override
  Future<Challenge?> current() async {
    calls.add('current');
    if (readError case final e?) throw e;
    return now;
  }

  Future<Challenge> _write(String call, String fixture) async {
    calls.add(call);
    await hold?.future;
    if (error case final e?) throw e;
    return now = _challenge(fixture, id: id);
  }

  @override
  Future<Challenge> start(int id) =>
      _write('start $id', 'challenge-started.json');

  @override
  Future<Challenge> answer(int id, Map<int, int> answers) =>
      _write('answer $id $answers', 'challenge-finished.json');

  @override
  Future<Leaderboard> leaderboard(LeaderboardPeriod period) async {
    calls.add('board ${period.name}');
    if (boardError case final e?) throw e;
    return board;
  }
}

class _Links extends ChallengeLinks {
  _Links()
    : super(
        doctor: const DoctorModel(id: 102),
        homeData: const HomeModelResponse(),
      );

  final calls = <String>[];

  @override
  Future<void> openLeaderboard() async => calls.add('leaderboard');
  @override
  void openDoctor(int id) => calls.add('doctor $id');
  @override
  void openSource(String url, String lang) => calls.add('source $url');
}

const _sizes = [
  ('phone', Size(390, 844)),
  ('small phone', Size(320, 640)),
  ('narrow window', Size(700, 900)),
  ('desktop', Size(1200, 900)),
];
const _looks = [('light, English', false, false), ('dark, Arabic', true, true)];

void main() {
  late _Links links;
  late FakeDoctorProfileApi profiles;

  setUp(() {
    links = _Links();
    profiles = FakeDoctorProfileApi();
  });

  Widget page(_Api api) =>
      onNewLookPage(ChallengePage(api: api, profiles: profiles, links: links));

  group('every step fits', () {
    var id = 100;
    for (final (name, size) in _sizes) {
      for (final (look, dark, rtl) in _looks) {
        testWidgets('$name, $look', (tester) async {
          final api = _Api(id: id++);
          await pumpProfile(
            tester,
            page(api),
            size: size,
            dark: dark,
            rtl: rtl,
          );
          expect(tester.takeException(), isNull);
          await tapKey(tester, 'challenge-start');
          expect(byKey('challenge-question-11'), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tapKey(tester, 'challenge-option-1');
          await tapKey(tester, 'challenge-next');
          await tapKey(tester, 'challenge-next');
          await tapKey(tester, 'challenge-send');
          expect(tester.takeException(), isNull);
          await tapKey(tester, 'nl-question-yes');
          expect(byKey('challenge-result'), findsOneWidget);
          expect(byKey('challenge-review-13'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('leaderboard, $name, $look', (tester) async {
          await pumpProfile(
            tester,
            onNewLookPage(
              LeaderboardPage(
                api: _Api(),
                profiles: profiles,
                onOpenDoctor: links.openDoctor,
              ),
            ),
            size: size,
            dark: dark,
            rtl: rtl,
          );
          expect(byKey('place-71'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('the challenge', () {
    testWidgets('a week without one says so', (tester) async {
      final api = _Api()..now = null;
      await pumpProfile(tester, page(api));
      expect(byKey('challenge-none'), findsOneWidget);
      expect(byKey('challenge-start'), findsNothing);
      await tapKey(tester, 'challenge-leaderboard');
      expect(links.calls, ['leaderboard']);
    });

    testWidgets('the leaderboard is beside it on a wide window only', (
      tester,
    ) async {
      await pumpProfile(tester, page(_Api()));
      expect(find.byType(LeaderboardView), findsNothing);
      await pumpProfile(tester, page(_Api()), size: const Size(1200, 900));
      expect(find.byType(LeaderboardView), findsOneWidget);
      expect(byKey('challenge-leaderboard'), findsNothing);
    });

    testWidgets('offline, then trying again', (tester) async {
      final api = _Api()
        ..readError = const PatientApiException(PatientApiFailure.offline);
      await pumpProfile(tester, page(api));
      expect(byKey('challenge-start'), findsNothing);
      api.readError = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(byKey('challenge-start'), findsOneWidget);
    });

    testWidgets('a failed opening says why and can be tried again', (
      tester,
    ) async {
      final api = _Api(id: 4)
        ..error = const PatientApiException(PatientApiFailure.offline);
      await pumpProfile(tester, page(api));
      await tapKey(tester, 'challenge-start');
      expect(byKey('challenge-start-problem'), findsOneWidget);
      api.error = null;
      await tapKey(tester, 'challenge-start');
      expect(byKey('challenge-question-11'), findsOneWidget);
    });

    testWidgets('answers go to the server by question, unanswered left out', (
      tester,
    ) async {
      final api = _Api(id: 5);
      await pumpProfile(tester, page(api));
      await tapKey(tester, 'challenge-start');
      await tapKey(tester, 'challenge-option-1');
      await tapKey(tester, 'challenge-option-2');
      await tapKey(tester, 'challenge-next');
      expect(find.text('Skip'), findsOneWidget);
      await tapKey(tester, 'challenge-next');
      await tapKey(tester, 'challenge-option-0');
      await tapKey(tester, 'challenge-send');
      // One was skipped: going back opens it.
      await tapKey(tester, 'nl-question-no');
      expect(byKey('challenge-question-12'), findsOneWidget);
      await tapKey(tester, 'challenge-next');
      await tapKey(tester, 'challenge-send');
      await tapKey(tester, 'nl-question-yes');
      expect(api.calls.last, 'answer 5 {11: 2, 13: 0}');
    });

    testWidgets('a full set of answers is sent without a question', (
      tester,
    ) async {
      final api = _Api(id: 6);
      await pumpProfile(tester, page(api));
      await tapKey(tester, 'challenge-start');
      for (final button in ['next', 'next', 'send']) {
        await tapKey(tester, 'challenge-option-0');
        await tapKey(tester, 'challenge-$button');
      }
      expect(api.calls.last, 'answer 6 {11: 0, 12: 0, 13: 0}');
      expect(find.text('4/5'), findsOneWidget);
      expect(find.text('1:30'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      await tapKey(tester, 'challenge-source');
      expect(links.calls, [
        'source https://egyakin.com/guides/kdigo-aki-staging',
      ]);
    });

    testWidgets('closing the page keeps the answers not sent', (tester) async {
      final api = _Api(id: 7);
      await pumpProfile(tester, page(api));
      await tapKey(tester, 'challenge-start');
      await tapKey(tester, 'challenge-option-1');
      await tapKey(tester, 'challenge-next');
      await tester.pumpWidget(const SizedBox());

      await pumpProfile(tester, page(api));
      expect(byKey('challenge-question-12'), findsOneWidget);
      await tapKey(tester, 'challenge-back');
      expect(byKey('challenge-question-11'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets('a failed send keeps the answers', (tester) async {
      final api = _Api(id: 8)
        ..now = _challenge('challenge-started.json', id: 8);
      await pumpProfile(tester, page(api));
      for (final button in ['next', 'next']) {
        await tapKey(tester, 'challenge-option-0');
        await tapKey(tester, 'challenge-$button');
      }
      await tapKey(tester, 'challenge-option-0');
      api.error = const PatientApiException(PatientApiFailure.offline);
      await tapKey(tester, 'challenge-send');
      expect(byKey('challenge-send-problem'), findsOneWidget);
      api.error = null;
      await tapKey(tester, 'challenge-send');
      expect(api.calls.last, 'answer 8 {11: 0, 12: 0, 13: 0}');
      expect(byKey('challenge-result'), findsOneWidget);
    });

    testWidgets('one tap sends once', (tester) async {
      final api = _Api(id: 9)
        ..now = _challenge(
          'challenge-started.json',
          id: 9,
          change: (d) => d['questions'] = (d['questions'] as List).sublist(2),
        );
      await pumpProfile(tester, page(api));
      await tapKey(tester, 'challenge-option-0');
      api.hold = Completer<void>();
      await tester.tap(byKey('challenge-send'));
      await tester.pump();
      await tester.tap(byKey('challenge-send'), warnIfMissed: false);
      await tester.tap(byKey('challenge-option-1'));
      await tester.pump();
      api.hold!.complete();
      await tester.pumpAndSettle();
      expect(api.calls, ['current', 'answer 9 {13: 0}']);
    });

    testWidgets('the week ended, or it was answered on another device', (
      tester,
    ) async {
      final api = _Api(id: 10);
      await pumpProfile(tester, page(api));
      api
        ..error = httpError(404, contract('challenge-closed.json'))
        ..now = null;
      await tapKey(tester, 'challenge-start');
      expect(find.text('This challenge is not open now.'), findsOneWidget);
      expect(byKey('challenge-none'), findsOneWidget);

      final other = _Api(id: 11)
        ..now = _challenge('challenge-started.json', id: 11);
      await tester.pumpWidget(const SizedBox());
      await pumpProfile(tester, page(other));
      for (var i = 0; i < 2; i++) {
        await tapKey(tester, 'challenge-next');
      }
      other
        ..error = httpError(409, contract('challenge-already-answered.json'))
        ..now = _challenge('challenge-finished.json', id: 11);
      await tapKey(tester, 'challenge-send');
      await tapKey(tester, 'nl-question-yes');
      expect(byKey('challenge-result'), findsOneWidget);
    });

    testWidgets('marking shows my answer, the right one and why', (
      tester,
    ) async {
      final api = _Api()
        ..now = _challenge(
          'challenge-finished.json',
          change: (d) {
            final q = d['questions'] as List;
            q[1] = {...q[1] as Map, 'my_answer': 0};
            q[2] = {...q[2] as Map, 'my_answer': null};
          },
        );
      await pumpProfile(tester, page(api));
      Finder inCard(int id, String text) => find.descendant(
        of: byKey('challenge-review-$id'),
        matching: find.text(text),
      );
      expect(inCard(11, 'Your answer is right'), findsOneWidget);
      expect(inCard(12, 'Your answer'), findsOneWidget);
      expect(inCard(12, 'Right answer'), findsOneWidget);
      expect(inCard(13, 'You did not answer this one'), findsOneWidget);
      expect(
        inCard(11, 'KDIGO uses whichever criterion gives the higher stage.'),
        findsOneWidget,
      );
    });
  });

  group('the leaderboard', () {
    Widget board(_Api api) => onNewLook(
      LeaderboardView(
        api: api,
        profiles: profiles,
        onOpenDoctor: links.openDoctor,
      ),
    );

    testWidgets('week, all time, and a doctor’s profile', (tester) async {
      final api = _Api();
      await pumpProfile(tester, board(api));
      expect(find.text('Your place: 2'), findsOneWidget);
      expect(find.text('Karim Fouad (You)'), findsOneWidget);
      await tapKey(tester, 'place-71');
      expect(links.calls, ['doctor 71']);
      await tester.tap(find.text('All time'));
      await tester.pumpAndSettle();
      expect(api.calls, ['board week', 'board all']);
    });

    testWidgets('hiding my name saves it and reads the list again', (
      tester,
    ) async {
      final api = _Api();
      await pumpProfile(tester, board(api));
      api.board = const Leaderboard(hidden: true, myPoints: 4);
      await tapKey(tester, 'leaderboard-show-me');
      expect(profiles.calls, ['save {shown: {leaderboard: false}}']);
      expect(
        find.text('Your name is hidden, so you have no place here.'),
        findsOneWidget,
      );
    });

    testWidgets('a refused switch goes back and says why', (tester) async {
      final api = _Api();
      profiles.saveError = const PatientApiException(PatientApiFailure.offline);
      await pumpProfile(tester, board(api));
      await tapKey(tester, 'leaderboard-show-me');
      expect(tester.widget<Switch>(byKey('leaderboard-show-me')).value, isTrue);
      expect(find.text('Saving needs internet'), findsOneWidget);
    });

    testWidgets('nobody yet, and offline', (tester) async {
      final api = _Api()..board = const Leaderboard();
      await pumpProfile(tester, board(api));
      expect(byKey('leaderboard-empty'), findsOneWidget);
      expect(find.text('You have no right answers here yet.'), findsOneWidget);
      api.boardError = const PatientApiException(PatientApiFailure.offline);
      await tester.tap(find.text('All time'));
      await tester.pumpAndSettle();
      expect(byKey('leaderboard-empty'), findsNothing);
      expect(find.text('Retry'), findsOneWidget);
    });
  });

  group('the home card', () {
    late int opened;
    setUp(() => opened = 0);

    Widget card(_Api api, {Object? home, DateTime? now}) => onNewLook(
      ChallengeHomeCard(
        api: api,
        home: home,
        now: () => now ?? DateTime.utc(2027, 2, 8),
        onOpen: () async => opened++,
      ),
    );

    testWidgets('shows nothing without a challenge, on an error or when over', (
      tester,
    ) async {
      for (final (api, now) in [
        (_Api()..now = null, null),
        (_Api()..readError = httpError(404), null),
        (_Api(), DateTime.utc(2027, 2, 13)),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await pumpProfile(tester, card(api, now: now));
        expect(byKey('challenge-home-card'), findsNothing);
      }
    });

    testWidgets('ready, started, finished', (tester) async {
      final api = _Api();
      await pumpProfile(tester, card(api));
      expect(find.textContaining('Questions: 5'), findsOneWidget);
      api.now = _challenge('challenge-started.json');
      await tapKey(tester, 'challenge-home-card');
      expect(opened, 1);
      expect(
        find.text('You opened it and the clock is running'),
        findsOneWidget,
      );
      api.now = _challenge('challenge-finished.json');
      await tapKey(tester, 'challenge-home-card');
      expect(find.textContaining('Rank 2'), findsOneWidget);
    });

    testWidgets('the featured Home banner opens and hides the same way', (
      tester,
    ) async {
      Widget banner(_Api api) => onNewLook(
        ChallengeHomeCard(
          api: api,
          featured: true,
          now: () => DateTime.utc(2027, 2, 8),
          onOpen: () async => opened++,
        ),
      );
      await pumpProfile(tester, banner(_Api()));
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'challenge-home-card');
      expect(opened, 1);
      await tester.pumpWidget(const SizedBox());
      await pumpProfile(tester, banner(_Api()..now = null));
      expect(byKey('challenge-home-card'), findsNothing);
    });

    testWidgets('a newer home reads it again, at most once a minute', (
      tester,
    ) async {
      final api = _Api();
      final start = DateTime.utc(2027, 2, 8);
      await pumpProfile(tester, card(api, home: 1, now: start));
      await pumpProfile(
        tester,
        card(api, home: 2, now: start.add(const Duration(seconds: 20))),
      );
      expect(api.calls, ['current']);
      await pumpProfile(
        tester,
        card(api, home: 3, now: start.add(const Duration(seconds: 70))),
      );
      expect(api.calls, ['current', 'current']);
    });
  });

  test('both pages have a web address of their own', () {
    expect(
      [WebAddress.weeklyChallenge, WebAddress.leaderboard],
      ['/weeklyChallenge', '/leaderboard'],
    );
  });

  test('every text of the new screens is in both languages', () {
    Map<String, dynamic> words(String lang) =>
        jsonDecode(File('assets/translations/$lang.json').readAsStringSync())
            as Map<String, dynamic>;
    final en = words('en');
    final ar = words('ar');
    final spoken = RegExp(r"\.tr\(\s*'((?:[^'\\]|\\.)*)'");
    for (final folder in ['v4_challenge', 'v4_doctor_profile']) {
      for (final file in Directory(
        'lib/features/$folder',
      ).listSync(recursive: true).whereType<File>()) {
        for (final m in spoken.allMatches(file.readAsStringSync())) {
          final key = m[1]!.replaceAll(r"\'", "'");
          expect(en, contains(key), reason: file.path);
          expect(ar, contains(key), reason: file.path);
        }
      }
    }
  });
}
