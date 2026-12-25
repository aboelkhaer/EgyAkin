import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_cases/data/case_models.dart';
import 'package:egy_akin/features/v4_cases/data/week_store.dart';
import 'package:egy_akin/features/v4_cases/presentation/pages/past_cases_page.dart';
import 'package:egy_akin/features/v4_cases/presentation/pages/week_requests_page.dart';
import 'package:egy_akin/features/v4_cases/presentation/widgets/case_post_extras.dart';
import 'package:egy_akin/features/v4_cases/presentation/widgets/week_case_banner.dart';
import 'package:flutter_test/flutter_test.dart';

import 'cases_harness.dart';

/// A live week that can still be voted on at the time the test runs.
void _open(Map<String, dynamic> keys, {int? mine}) {
  final week = keys['case_of_week'] as Map<String, dynamic>;
  week['reveal_at'] = DateTime.now()
      .add(const Duration(days: 2))
      .toUtc()
      .toIso8601String();
  week['my_option_id'] = mine;
}

void main() {
  late FakeCasesApi api;

  setUp(() {
    api = FakeCasesApi();
    WeekVotes.clear();
    AnsweredRequests.ids.value = const {};
  });

  Widget extras(
    PostCommunityModel feed, {
    DoctorModel me = reader,
    HomeModelResponse homeData = home,
    bool whole = false,
  }) => onNewLook(
    CasePostExtras(
      feed: feed,
      currentDoctorModel: me,
      homeDataModel: homeData,
      whole: whole,
      api: api,
    ),
  );

  testWidgets('any other post stays as it was', (tester) async {
    const post = PostCommunityModel(id: 1, content: 'Hi');
    await pumpCases(tester, extras(post));
    expect(tester.getSize(find.byType(CasePostExtras)).height, 0);
    expect(CasePostExtras.replacesPoll(post), isFalse);
  });

  testWidgets('the feed starts short and opens the whole case', (tester) async {
    await pumpCases(tester, extras(casePost()));
    expect(find.textContaining('40-49'), findsOneWidget);
    expect(find.text('Labs'), findsNothing);
    await tapKey(tester, 'case-card-toggle');
    expect(find.text('Labs'), findsOneWidget);
    expect(find.text('Day 3'), findsOneWidget);
    expect(find.text('Outcome'), findsNothing);
  });

  testWidgets('a locked case asks for the syndicate card', (tester) async {
    final post = casePost(fixture: 'feed-post-case-locked.json');
    await pumpCases(tester, extras(post));
    expect(byKey('case-card-upload'), findsOneWidget);
    await pumpCases(
      tester,
      extras(
        post,
        homeData: const HomeModelResponse(isSyndicateCardRequired: 'Pending'),
      ),
    );
    expect(byKey('case-card-locked'), findsOneWidget);
    expect(byKey('case-card-upload'), findsNothing);
  });

  testWidgets('votes: counts only after voting, changed and taken back', (
    tester,
  ) async {
    await pumpCases(tester, extras(casePost(change: _open)));
    expect(find.textContaining('%'), findsNothing);
    expect(find.textContaining('The answer shows on'), findsOneWidget);
    await tapKey(tester, 'week-option-402');
    // 21 others and me, of 35.
    expect(find.text('63%'), findsOneWidget);
    await tapKey(tester, 'week-option-401');
    expect(find.text('29%'), findsOneWidget);
    await tapKey(tester, 'week-option-401');
    expect(find.textContaining('%'), findsNothing);
    expect(api.calls, [
      'vote 88 402 true',
      'vote 88 401 true',
      'vote 88 401 false',
    ]);
  });

  testWidgets('a refused vote is undone and says why', (tester) async {
    api.voteError = httpError(422, {'message': 'Voting is over.'});
    await pumpCases(
      tester,
      extras(casePost(change: (k) => _open(k, mine: 402))),
    );
    await tapKey(tester, 'week-option-401');
    expect(find.text('Voting is over.'), findsOneWidget);
    expect(
      WeekVotes.apply(5, 88, const [
        WeekOption(id: 402, text: ''),
      ]).single.isMine,
      isTrue,
    );
    await tapKey(tester, 'week-option-401');
    expect(api.calls, ['vote 88 401 true']);
  });

  testWidgets('another doctor on the same phone starts without that vote', (
    tester,
  ) async {
    await pumpCases(tester, extras(casePost(change: _open)));
    await tapKey(tester, 'week-option-402');
    expect(
      WeekVotes.apply(6, 88, const [
        WeekOption(id: 402, text: ''),
      ]).single.isMine,
      isFalse,
    );
  });

  testWidgets('after the reveal: the answer, and no more votes', (
    tester,
  ) async {
    final post = casePost(
      change: (k) => k['case_of_week'] =
          (contract('case-of-week-archive.json')['data'] as List)
              .single['case_of_week'],
    );
    await pumpCases(tester, extras(post, whole: true));
    expect(byKey('week-answer'), findsOneWidget);
    expect(find.text('You chose the right answer.'), findsOneWidget);
    await tapKey(tester, 'week-option-401');
    expect(api.calls, isEmpty);
  });

  testWidgets('only the doctor of the case is asked to agree', (tester) async {
    PostCommunityModel draft() => casePost(
      poll: false,
      change: (k) => (k['case_of_week'] as Map<String, dynamic>).addAll({
        'status': 'draft',
        'poll_id': null,
        'needs_my_consent': true,
      }),
    );
    await pumpCases(tester, extras(draft(), me: doctor));
    expect(byKey('week-consent-needed'), findsOneWidget);
    expect(byKey('week-poll'), findsNothing);
    AnsweredRequests.add(4);
    await tester.pumpAndSettle();
    expect(byKey('week-consent-needed'), findsNothing);
    await pumpCases(tester, extras(draft()));
    expect(byKey('week-manage'), findsNothing);
  });

  group('banner', () {
    Widget banner(FakeCasesApi? api, {DoctorModel me = reader}) => onNewLook(
      WeekCaseBanner(currentDoctorModel: me, homeDataModel: home, api: api),
    );

    testWidgets('shows the case, the past ones and my request', (tester) async {
      await pumpCases(tester, banner(api));
      expect(find.text('What is the most likely diagnosis?'), findsOneWidget);
      expect(byKey('week-open'), findsOneWidget);
      expect(byKey('week-past'), findsOneWidget);
      expect(byKey('week-waiting'), findsOneWidget);
    });

    for (final (name, error) in [
      ('off', httpError(404)),
      ('offline', offline),
    ]) {
      testWidgets('takes no room while $name', (tester) async {
        api.weekError = error;
        await pumpCases(
          tester,
          banner(api, me: DoctorModel(id: name.length + 100)),
        );
        expect(tester.getSize(find.byType(WeekCaseBanner)).height, 0);
      });
    }

    testWidgets('v3 asks nothing', (tester) async {
      await pumpCases(tester, banner(null, me: const DoctorModel(id: 300)));
      expect(byKey('week-banner'), findsNothing);
    });

    testWidgets('a week without a case and no past ones shows nothing', (
      tester,
    ) async {
      api
        ..week = null
        ..past = [const WeekCasePage()]
        ..mine = const [];
      await pumpCases(tester, banner(api, me: const DoctorModel(id: 301)));
      expect(byKey('week-banner'), findsNothing);
    });
  });

  testWidgets('past cases open their post', (tester) async {
    int? opened;
    await pumpCases(
      tester,
      NewLookTheme(
        child: PastCasesPage(
          api: api,
          doctorId: 5,
          onOpenPost: (id) => opened = id,
        ),
      ),
    );
    expect(find.text('Acute interstitial nephritis'), findsOneWidget);
    await tapKey(tester, 'past-case-4');
    expect(opened, 512);
  });

  group('requests', () {
    Future<void> open(WidgetTester tester) => pumpCases(
      tester,
      NewLookTheme(
        child: WeekRequestsPage(api: api, onOpenPost: (_) {}),
      ),
    );

    testWidgets('all is read before agreeing, the answer too', (tester) async {
      await open(tester);
      expect(find.text('What is the most likely diagnosis?'), findsOneWidget);
      expect(find.textContaining('eosinophils'), findsOneWidget);
      expect(byKey('case-card'), findsOneWidget);
      await tapKey(tester, 'agree-4');
      expect(api.calls.last, 'answer 4 true');
      expect(byKey('agree-4'), findsNothing);
      expect(AnsweredRequests.ids.value, {4});
      expect(find.text('Take it back'), findsOneWidget);
    });

    testWidgets('a case chosen without asking can still be taken back', (
      tester,
    ) async {
      final body = contract('case-of-week-requests.json');
      ((body['data'] as List).first as Map<String, dynamic>).addAll({
        'status': 'scheduled',
        'consented_at': null,
        'can_agree': false,
        'can_refuse': true,
      });
      api.mine = WeekRequest.listFromResponse(body);
      await open(tester);
      expect(find.textContaining('You agreed'), findsNothing);
      expect(find.textContaining('Your case was chosen.'), findsOneWidget);
      expect(byKey('agree-4'), findsNothing);
      await tapKey(tester, 'refuse-4');
      expect(find.text('Take your case back?'), findsOneWidget);
      await tapKey(tester, 'nl-question-yes');
      expect(api.calls.last, 'answer 4 false');
    });

    testWidgets('refusing asks first', (tester) async {
      await open(tester);
      await tapKey(tester, 'refuse-4');
      await tapKey(tester, 'nl-question-no');
      expect(api.calls, ['requests']);
      await tapKey(tester, 'refuse-4');
      await tapKey(tester, 'nl-question-yes');
      expect(api.calls.last, 'answer 4 false');
    });

    testWidgets('a request that no longer waits is read again', (tester) async {
      api.answerError = httpError(422, {'message': 'It is no longer waiting.'});
      await open(tester);
      await tapKey(tester, 'agree-4');
      expect(find.text('It is no longer waiting.'), findsOneWidget);
      expect(api.calls, ['requests', 'answer 4 true', 'requests']);
    });
  });
}
