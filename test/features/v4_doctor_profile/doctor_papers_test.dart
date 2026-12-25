import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_papers_api.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_papers_models.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/doctor_profile_links.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/pages/doctor_profile_page.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/pages/find_papers_page.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/pages/my_papers_page.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/pages/profile_visibility_page.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import 'profile_harness.dart';

MyPapers _papers([
  void Function(Map<String, dynamic> data)? change,
  String name = 'my-papers.json',
]) {
  final body = contract(name);
  change?.call(body['data'] as Map<String, dynamic>);
  return MyPapers.fromResponse(body)!;
}

class _Papers implements DoctorPapersApi {
  MyPapers list = _papers();
  PaperSearchResult result = PaperSearchResult.fromResponse(
    contract('my-papers-search.json'),
  )!;
  Object? readError;
  Object? error;
  Completer<void>? hold;
  final calls = <String>[];

  Future<T> _do<T>(String call, T answer) async {
    calls.add(call);
    await hold?.future;
    if (error case final e?) throw e;
    return answer;
  }

  @override
  Future<MyPapers> mine() async {
    calls.add('mine');
    if (readError case final e?) throw e;
    return list;
  }

  @override
  Future<PaperSearchResult> search(PaperSearchTerms terms) => _do(
    'search ${terms.by.name} ${terms.name} / ${terms.affiliation}',
    result,
  );

  @override
  Future<MyPapers> confirm(List<int> pmids) =>
      _do('confirm $pmids', _papers(null, 'my-papers-confirmed.json'));

  @override
  Future<MyPapers> save(PaperDraft draft, {int? id}) =>
      _do('save $id ${draft.toBody()}', _papers(null, 'my-papers-saved.json'));

  @override
  Future<MyPapers> delete(int id) => _do(
    'delete $id',
    _papers((d) => (d['papers'] as List).removeWhere((p) => p['id'] == id)),
  );
}

const _sizes = [
  ('phone', Size(390, 844)),
  ('small phone', Size(320, 640)),
  ('narrow window', Size(700, 900)),
  ('desktop', Size(1200, 900)),
];
const _looks = [('light, English', false, false), ('dark, Arabic', true, true)];

Finder _field(String key) =>
    find.descendant(of: byKey(key), matching: find.byType(EditableText));

void main() {
  late _Papers api;
  late List<String> urls;
  late List<String> orcids;

  setUp(() {
    api = _Papers();
    urls = [];
    orcids = [];
  });

  Widget page() => onNewLookPage(
    MyPapersPage(
      api: api,
      onOpenUrl: urls.add,
      saveOrcid: (orcid) async => orcids.add(orcid),
    ),
  );

  Future<void> openFind(WidgetTester tester, {bool byName = true}) async {
    await pumpProfile(tester, page());
    await tapKey(tester, 'papers-find');
    if (byName) {
      await tester.tap(find.text('By name'));
      await tester.pumpAndSettle();
    }
  }

  for (final (name, size) in _sizes) {
    for (final (look, dark, rtl) in _looks) {
      testWidgets('list, search and form on a $name, $look', (tester) async {
        await pumpProfile(tester, page(), size: size, dark: dark, rtl: rtl);
        expect(tester.takeException(), isNull);
        expect(byKey('paper-12'), findsOneWidget);
        expect(byKey('paper-14'), findsOneWidget);

        await tapKey(tester, 'papers-find');
        await tapKey(tester, 'papers-search');
        await tapKey(tester, 'found-35111222');
        expect(byKey('papers-confirm').hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);

        // A ticked paper is not in the list yet, so leaving it asks.
        await tapKey(tester, 'papers-by-hand');
        expect(byKey('paper-title'), findsNothing);
        await tester.tap(find.byIcon(Icons.logout_rounded));
        await tester.pumpAndSettle();
        expect(byKey('paper-title'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a wide window keeps the search beside its results', (
    tester,
  ) async {
    await pumpProfile(tester, page(), size: const Size(1200, 900));
    await tapKey(tester, 'papers-find');
    await tapKey(tester, 'papers-search');
    expect(
      tester.getTopLeft(byKey('found-35111222')).dx,
      greaterThan(tester.getTopRight(byKey('papers-search')).dx),
    );
  });

  group('my papers', () {
    testWidgets('a PubMed paper opens; one typed by hand is edited', (
      tester,
    ) async {
      await pumpProfile(tester, page());
      await tapKey(tester, 'paper-12');
      expect(urls, ['https://doi.org/10.1177/08968608241234567']);

      await tapKey(tester, 'paper-14');
      expect(find.text('Access survival in haemodialysis'), findsWidgets);
      await tester.enterText(_field('paper-year'), '2017');
      await tapKey(tester, 'profile-save');
      expect(
        api.calls.last,
        'save 14 {title: Access survival in haemodialysis, type: thesis, '
        'journal: Mansoura University, year: 2017, authors: null, doi: null, '
        'url: null}',
      );
      expect(find.text('Saved.'), findsOneWidget);
    });

    testWidgets('a paper is removed only after a yes', (tester) async {
      await pumpProfile(tester, page());
      await tapKey(tester, 'paper-remove-12');
      await tapKey(tester, 'nl-question-no');
      expect(api.calls, ['mine']);
      await tapKey(tester, 'paper-remove-12');
      await tapKey(tester, 'nl-question-yes');
      expect(api.calls.last, 'delete 12');
      expect(byKey('paper-12'), findsNothing);
      expect(byKey('paper-14'), findsOneWidget);
    });

    testWidgets('a failed removal keeps the paper and says why', (
      tester,
    ) async {
      await pumpProfile(tester, page());
      api.error = const PatientApiException(PatientApiFailure.offline);
      await tapKey(tester, 'paper-remove-12');
      await tapKey(tester, 'nl-question-yes');
      expect(byKey('paper-12'), findsOneWidget);
      expect(find.text('No internet connection'), findsOneWidget);
    });

    testWidgets('an empty list says what to do', (tester) async {
      api.list = _papers((d) => d['papers'] = <dynamic>[]);
      await pumpProfile(tester, page());
      expect(byKey('papers-empty'), findsOneWidget);
      expect(byKey('papers-find'), findsOneWidget);
      expect(byKey('papers-add'), findsOneWidget);
    });

    testWidgets('a full list offers no way to add', (tester) async {
      api.list = _papers((d) => d['max'] = 2);
      await pumpProfile(tester, page());
      expect(byKey('papers-full'), findsOneWidget);
      expect(byKey('papers-find'), findsNothing);
      expect(byKey('papers-add'), findsNothing);
    });

    testWidgets('offline, then trying again', (tester) async {
      api.readError = const PatientApiException(PatientApiFailure.offline);
      await pumpProfile(tester, page());
      expect(byKey('papers-find'), findsNothing);
      api.readError = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(byKey('paper-12'), findsOneWidget);
    });
  });

  group('find on PubMed', () {
    testWidgets('nothing is ticked first, and only my ticks are added', (
      tester,
    ) async {
      await openFind(tester);
      await tapKey(tester, 'papers-search');
      expect(api.calls.last, 'search name Mona Fathy / Egypt');
      expect(byKey('papers-confirm'), findsNothing);

      // Already in my list: not a choice.
      await tapKey(tester, 'found-38456123');
      expect(byKey('papers-confirm'), findsNothing);
      expect(find.text('Already in your list'), findsOneWidget);

      await tapKey(tester, 'found-35111222');
      expect(find.text('Add to my papers (1)'), findsOneWidget);
      await tapKey(tester, 'found-35111222');
      expect(byKey('papers-confirm'), findsNothing);

      await tapKey(tester, 'found-35111222');
      await tapKey(tester, 'papers-confirm');
      expect(api.calls.last, 'confirm [35111222]');
      expect(find.byType(FindPapersPage), findsNothing);
      expect(find.text('1 paper added.'), findsOneWidget);
    });

    testWidgets('a found paper opens on PubMed without being ticked', (
      tester,
    ) async {
      await openFind(tester);
      await tapKey(tester, 'papers-search');
      await tapKey(tester, 'found-open-35111222');
      expect(urls, ['https://pubmed.ncbi.nlm.nih.gov/35111222/']);
      expect(byKey('papers-confirm'), findsNothing);
    });

    testWidgets('a new ORCID is saved once, before the search', (tester) async {
      await openFind(tester, byName: false);
      await tapKey(tester, 'papers-search');
      expect(orcids, isEmpty);
      await tester.enterText(
        _field('papers-orcid'),
        'https://orcid.org/0000-0002-1694-233X',
      );
      await tapKey(tester, 'papers-search');
      await tapKey(tester, 'papers-search');
      expect(orcids, ['0000-0002-1694-233X']);
      expect(api.calls.where((c) => c.startsWith('search orcid')).length, 3);
    });

    testWidgets('a wrong ORCID or an Arabic name is not searched', (
      tester,
    ) async {
      await openFind(tester, byName: false);
      await tester.enterText(_field('papers-orcid'), '0000-0002-1825-0098');
      await tapKey(tester, 'papers-search');
      await tester.tap(find.text('By name'));
      await tester.pumpAndSettle();
      for (final name in ['منى فتحي', 'Mona', '']) {
        await tester.enterText(_field('papers-name'), name);
        await tapKey(tester, 'papers-search');
      }
      expect(orcids, isEmpty);
      expect(api.calls, ['mine']);
    });

    testWidgets('while PubMed is slow, one search runs', (tester) async {
      await openFind(tester);
      api.hold = Completer<void>();
      await tester.tap(byKey('papers-search'));
      await tester.pump();
      expect(byKey('papers-searching'), findsOneWidget);
      await tester.tap(byKey('papers-search'), warnIfMissed: false);
      await tester.pump();
      expect(api.calls.where((c) => c.startsWith('search')).length, 1);
      api.hold!.complete();
      await tester.pumpAndSettle();
      expect(byKey('found-35111222'), findsOneWidget);
    });

    testWidgets('PubMed down, too many tries, and nothing found', (
      tester,
    ) async {
      await openFind(tester);
      api.error = httpError(503, contract('my-papers-pubmed-down.json'));
      await tapKey(tester, 'papers-search');
      expect(
        find.text('PubMed is not answering now. Try again in a few minutes.'),
        findsOneWidget,
      );
      expect(byKey('papers-by-hand'), findsOneWidget);

      api.error = httpError(429);
      await tapKey(tester, 'papers-search');
      expect(
        find.text('Too many tries. Wait a minute, then try again.'),
        findsOneWidget,
      );

      api
        ..error = null
        ..result = const PaperSearchResult();
      await tapKey(tester, 'papers-search');
      expect(byKey('papers-none-found'), findsOneWidget);
    });

    testWidgets('says so when PubMed has more', (tester) async {
      api.result = PaperSearchResult(papers: api.result.papers, more: true);
      await openFind(tester);
      await tapKey(tester, 'papers-search');
      expect(byKey('papers-more'), findsOneWidget);
    });

    testWidgets('a refused add keeps the ticks', (tester) async {
      await openFind(tester);
      await tapKey(tester, 'papers-search');
      await tapKey(tester, 'found-35111222');
      api.error = const PatientApiException(PatientApiFailure.offline);
      await tapKey(tester, 'papers-confirm');
      expect(find.text('Add to my papers (1)'), findsOneWidget);
      expect(find.text('No internet connection'), findsOneWidget);
    });

    testWidgets('a paper of another doctor: the reason of the server', (
      tester,
    ) async {
      await openFind(tester);
      await tapKey(tester, 'papers-search');
      await tapKey(tester, 'found-35111222');
      api.error = const PatientApiException(
        PatientApiFailure.invalid,
        code: 'not_yours',
        message: 'Your name is not among the authors.',
      );
      await tapKey(tester, 'papers-confirm');
      expect(find.text('Your name is not among the authors.'), findsOneWidget);
    });
  });

  group('by hand', () {
    testWidgets('a poster, with a DOI pasted as a link', (tester) async {
      await pumpProfile(tester, page());
      await tapKey(tester, 'papers-add');
      await tapKey(tester, 'paper-type-poster');
      await tester.enterText(_field('paper-title'), 'AKI in Mansoura');
      await tester.enterText(
        _field('paper-doi'),
        'https://doi.org/10.1000/xyz123',
      );
      await tapKey(tester, 'profile-save');
      expect(
        api.calls.last,
        'save null {title: AKI in Mansoura, type: poster, journal: null, '
        'year: null, authors: null, doi: 10.1000/xyz123, url: null}',
      );
    });

    testWidgets('no title, a bad year, DOI or link is not sent', (
      tester,
    ) async {
      await pumpProfile(tester, page());
      await tapKey(tester, 'papers-add');
      await tapKey(tester, 'paper-type-poster');
      await tapKey(tester, 'profile-save');
      await tester.enterText(_field('paper-title'), 'AKI');
      for (final (key, bad) in [
        ('paper-year', '1800'),
        ('paper-doi', 'abc'),
        ('paper-url', 'egyakin.com'),
      ]) {
        await tester.ensureVisible(byKey(key));
        await tester.enterText(_field(key), bad);
        await tapKey(tester, 'profile-save');
        await tester.ensureVisible(byKey(key));
        await tester.enterText(_field(key), '');
      }
      expect(api.calls, ['mine']);
    });
  });

  group('on the profile', () {
    late FakeDoctorProfileApi profiles;
    setUp(() => profiles = FakeDoctorProfileApi());

    Widget profile({bool mine = true, bool canAdd = true}) => DoctorProfilePage(
      api: profiles,
      links: const DoctorProfileLinks(
        doctor: DoctorModel(id: 7),
        homeData: HomeModelResponse(verified: true),
      ),
      doctorId: mine ? null : '71',
      papers: canAdd ? api : null,
    );

    testWidgets('my papers open from the profile, which is read again after', (
      tester,
    ) async {
      await pumpProfile(tester, profile());
      expect(find.text('Used EGYAKIN cases'), findsOneWidget);
      await tapKey(tester, 'edit-papers');
      expect(find.byType(MyPapersPage), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(profiles.calls, ['mine', 'mine']);
    });

    testWidgets('no papers yet invites me', (tester) async {
      profiles.mine = profileFrom('doctor-profile-mine.json', (d) {
        d['papers'] = <dynamic>[];
        d['orcid'] = null;
      });
      await pumpProfile(tester, profile());
      await tester.ensureVisible(
        find.text('Add your papers, thesis or posters'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add your papers, thesis or posters'));
      await tester.pumpAndSettle();
      expect(find.byType(MyPapersPage), findsOneWidget);
    });

    testWidgets('nobody edits another doctor’s papers', (tester) async {
      await pumpProfile(tester, profile(mine: false));
      expect(byKey('section-papers'), findsOneWidget);
      expect(byKey('edit-papers'), findsNothing);
    });

    testWidgets('a long list starts with five', (tester) async {
      profiles.theirs = profileFrom('doctor-profile.json', (d) {
        d['papers'] = [
          for (var i = 1; i <= 7; i++) {'title': 'Paper no $i', 'year': 2020},
        ];
      });
      await pumpProfile(tester, profile(mine: false));
      expect(find.text('Paper no 5'), findsOneWidget);
      expect(find.text('Paper no 6'), findsNothing);
      await tapKey(tester, 'papers-all');
      expect(find.text('Paper no 7'), findsOneWidget);
    });

    testWidgets('the leaderboard name has its own card in the settings', (
      tester,
    ) async {
      await pumpProfile(tester, profile());
      await tapKey(tester, 'profile-visibility');
      expect(find.byType(ProfileVisibilityPage), findsOneWidget);
      expect(
        find.descendant(
          of: byKey('visibility-challenge'),
          matching: byKey('visibility-leaderboard-switch'),
        ),
        findsOneWidget,
      );
      await tapKey(tester, 'visibility-leaderboard-switch');
      expect(profiles.calls.last, contains('shown: {leaderboard: false}'));
    });
  });
}
