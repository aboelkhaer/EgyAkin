import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart';
import 'package:egy_akin/features/v4_patients_list/presentation/patient_filters.dart';
import 'package:egy_akin/features/v4_patients_list/presentation/patients_list_cubit.dart';
import 'package:egy_akin/features/v4_patients_list/presentation/patients_list_page.dart';
import 'package:egy_akin/features/v4_research/data/research_api.dart';
import 'package:egy_akin/features/v4_research/presentation/research_profile_card.dart';
import 'package:egy_akin/features/v4_research/presentation/snapshot_study.dart';
import 'package:egy_akin/features/v4_research/presentation/spss_export_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

const _offline = PatientApiException(PatientApiFailure.offline);

final Map<String, dynamic> _fx =
    jsonDecode(
          File('test/fixtures/api/v4/research-p5f1.json').readAsStringSync(),
        )
        as Map<String, dynamic>;

final _today = DateTime(2026, 12, 19);

class _Api implements ResearchApi {
  bool failStudies = false;
  bool failJoin = false;
  PatientApiException? joinError;
  final joined = <String>[];
  List<SavedFilter> filters = (_fx['cohorts']['data'] as List)
      .map(SavedFilter.fromJson)
      .whereType<SavedFilter>()
      .toList();
  final saved = <Map<String, Object?>>[];
  final renamed = <String>[];
  final deleted = <String>[];
  final builds = <Map<String, Object>>[];
  bool failBuild = false;
  ResearchProfile profile = ResearchProfile.fromResponse(
    _fx['research_profile'],
  );
  final profiles = <ResearchProfile>[];

  @override
  Future<List<OpenStudy>> openStudies() async {
    if (failStudies) throw _offline;
    return (_fx['studies_open']['data'] as List)
        .map(OpenStudy.fromJson)
        .whereType<OpenStudy>()
        .toList();
  }

  @override
  Future<void> joinStudy(String studyId) async {
    if (failJoin) throw _offline;
    if (joinError != null) throw joinError!;
    joined.add(studyId);
  }

  @override
  Future<StudyProgress> studyProgress(String studyId) async =>
      StudyProgress.fromResponse(_fx['study_progress']);

  @override
  Future<List<SavedFilter>> savedFilters() async => filters;

  @override
  Future<SavedFilter?> saveFilter(
    String name,
    Map<String, Object?> query,
  ) async {
    saved.add({'name': name, ...query});
    return SavedFilter(id: '9', name: name, definition: query);
  }

  @override
  Future<void> renameFilter(String id, String name) async =>
      renamed.add('$id=$name');

  @override
  Future<void> deleteFilter(String id) async => deleted.add(id);

  @override
  Future<List<ExportSection>> exportSections() async =>
      (_fx['export_options']['data']['sections'] as List)
          .map(ExportSection.fromJson)
          .whereType<ExportSection>()
          .toList();

  @override
  Future<SpssExportResult> buildSpssExport(SpssExportOptions options) async {
    builds.add(options.toJson());
    if (failBuild) throw _offline;
    return SpssExportResult.fromResponse(_fx['export_built']);
  }

  @override
  Future<ResearchProfile> researchProfile() async => profile;

  @override
  Future<ResearchProfile> saveResearchProfile(ResearchProfile p) async {
    profiles.add(p);
    return p;
  }
}

class _Store implements SnapshotBannerStore {
  final at = <String, DateTime>{};

  @override
  Future<DateTime?> dismissedAt(String studyId) async => at[studyId];

  @override
  Future<void> dismiss(String studyId, DateTime when) async =>
      at[studyId] = when;
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  final page = NewLookTheme(
    child: Scaffold(body: SingleChildScrollView(child: child)),
  );
  if (desktopWidths.currentValue != null) {
    await pumpDesktop(tester, page);
  } else {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(home: page),
        ),
      ),
    );
  }
  await tester.pumpAndSettle();
}

void main() {
  group('models', () {
    test('open studies, progress, filters, export and profile parse', () {
      final studies = (_fx['studies_open']['data'] as List)
          .map(OpenStudy.fromJson)
          .whereType<OpenStudy>()
          .toList();
      expect(studies, hasLength(3));
      final aki = studies.first;
      expect(aki.badge, 'AKI-Dec');
      expect(aki.registryFor('ar'), 'إصابة الكلى الحادة');
      expect(aki.targetN, 500);
      expect(aki.extraQuestions, 3);
      expect(aki.joined, isFalse);
      // The last day counts, as in the progress below.
      expect(aki.daysLeft(_today), 13);
      expect(aki.isRunning(_today), isTrue);
      expect(studies.last.isRunning(_today), isFalse);
      expect(studies[1].joined, isTrue);

      final p = StudyProgress.fromResponse(_fx['study_progress']);
      expect(
        [p.mine, p.center, p.total, p.target, p.daysLeft],
        [6, 41, 120, 200, 27],
      );

      final f = SavedFilter.fromJson(_fx['cohorts']['data'][0])!;
      expect(f.definition, {
        'classification': 'ckd',
        'stage': 'ckd_g3b',
        'minimum_complete': 0,
      });
      expect(f.lastCount, 14);
      // P5-L3 rows carry the list query as `query` beside the rules.
      final q = SavedFilter.fromJson({
        'id': 12,
        'name': 'HD',
        'query': {
          'classification': 'hd',
          'center_id': 3,
          'minimum_complete': false,
          'follow_up_due': true,
        },
        'filters': null,
        'definition': {'match': 'all', 'rules': []},
      })!;
      expect(q.definition, {
        'classification': 'hd',
        'center_id': 3,
        'minimum_complete': 0,
        'follow_up_due': 1,
      });

      final r = SpssExportResult.fromResponse(_fx['export_built']);
      expect([r.cases, r.variables], [214, 312]);
      expect(r.fileUrl, contains('me-214.zip'));

      expect(
        const SpssExportOptions(
          sections: ['3'],
          labsWide: false,
          exactDates: false,
        ).toJson(),
        {
          'format': 'spss',
          'sections': ['3'],
          'labs': 'long',
          'dates': 'relative',
        },
      );
      expect(const SpssExportOptions().toJson(), {
        'format': 'spss',
        'labs': 'wide',
        'dates': 'exact',
      });
    });

    test('ORCID check digit', () {
      expect(isValidOrcid('0000-0002-1825-0097'), isTrue);
      expect(isValidOrcid('0000-0002-1694-233X'), isTrue);
      expect(isValidOrcid('0000-0002-1694-233x'), isTrue);
      expect(isValidOrcid('0000-0002-1825-0098'), isFalse);
      expect(isValidOrcid('0000000218250097'), isFalse);
      expect(isValidOrcid('0000-0002-1825'), isFalse);
    });

    test('patient rows read the study badges; none when absent', () {
      final item = PatientListItem.fromJson({
        'id': 7,
        'is_owner': true,
        'studies': [
          {'id': 21, 'name': 'AKI in December', 'short_name': 'AKI-Dec'},
          {'id': 4, 'name': 'Thesis'},
        ],
      })!;
      expect(item.studyBadges, ['AKI-Dec', 'Thesis']);
      expect(
        PatientListItem.fromJson({'id': 8, 'is_owner': true})!.studyBadges,
        isEmpty,
      );
    });
  });

  group('snapshot study', () {
    testWidgets('banner, join sheet, progress card', (tester) async {
      final api = _Api();
      final events = <String, Map<String, Object>>{};
      await _pump(
        tester,
        SnapshotStudiesSection(
          api: api,
          store: _Store(),
          now: () => _today,
          track: (e, p) => events[e] = p,
        ),
      );
      expect(find.byKey(const ValueKey('snapshot-banner')), findsOneWidget);
      expect(
        find.text('Snapshot study: AKI in December. 13 days left.'),
        findsOneWidget,
      );
      // The joined study shows its progress, the ended one nothing.
      expect(
        find.byKey(const ValueKey('study-progress-card-22')),
        findsOneWidget,
      );
      expect(find.text('120 / 200'), findsOneWidget);
      expect(find.textContaining('Ended snapshot'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('snapshot-join')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('join-study-sheet')), findsOneWidget);
      expect(find.text('{n} cases'.replaceAll('{n}', '500')), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('join-study-confirm')));
      await tester.pumpAndSettle();
      expect(api.joined, ['21']);
      expect(events['study_joined'], {'type': 'snapshot'});
      expect(find.text('You joined the study.'), findsOneWidget);
    }, variant: desktopWidths);

    testWidgets('dismiss hides for 7 days', (tester) async {
      final store = _Store();
      final events = <String>[];
      await _pump(
        tester,
        SnapshotStudiesSection(
          api: _Api(),
          store: store,
          now: () => _today,
          track: (e, _) => events.add(e),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('snapshot-dismiss')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('snapshot-banner')), findsNothing);
      expect(store.at['21'], _today);
      expect(events, ['study_banner_dismissed']);

      // Six days later still hidden; eight days later back.
      await _pump(
        tester,
        SnapshotStudiesSection(
          key: const ValueKey('six'),
          api: _Api(),
          store: store,
          now: () => _today.add(const Duration(days: 6)),
        ),
      );
      expect(find.byKey(const ValueKey('snapshot-banner')), findsNothing);
      await _pump(
        tester,
        SnapshotStudiesSection(
          key: const ValueKey('eight'),
          api: _Api(),
          store: store,
          now: () => _today.add(const Duration(days: 8)),
        ),
      );
      expect(find.byKey(const ValueKey('snapshot-banner')), findsOneWidget);
    });

    testWidgets('a failed join stays on the sheet with the error', (
      tester,
    ) async {
      final api = _Api()..failJoin = true;
      await _pump(
        tester,
        SnapshotStudiesSection(api: api, store: _Store(), now: () => _today),
      );
      await tester.tap(find.byKey(const ValueKey('snapshot-join')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('join-study-confirm')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('join-study-sheet')), findsOneWidget);
      expect(find.text("Couldn't save. Try again."), findsOneWidget);
    });

    testWidgets('join sheet shows the description and a 422 reason', (
      tester,
    ) async {
      final api = _Api()
        ..joinError = const PatientApiException(
          PatientApiFailure.invalid,
          message: 'This study is full.',
        );
      await _pump(
        tester,
        SnapshotStudiesSection(api: api, store: _Store(), now: () => _today),
      );
      await tester.tap(find.byKey(const ValueKey('snapshot-join')));
      await tester.pumpAndSettle();
      expect(find.text('Every AKI case you see in December.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('join-study-confirm')));
      await tester.pumpAndSettle();
      expect(find.text('This study is full.'), findsOneWidget);
    });

    testWidgets('nothing shows when the server has no studies', (tester) async {
      await _pump(
        tester,
        SnapshotStudiesSection(
          api: _Api()..failStudies = true,
          store: _Store(),
          now: () => _today,
        ),
      );
      expect(find.byKey(const ValueKey('snapshot-banner')), findsNothing);
      expect(find.byType(StudyProgressCard), findsNothing);
    });

    testWidgets('study badge on a patient row', (tester) async {
      await _pump(
        tester,
        PatientListRow(
          item: PatientListItem.fromJson({
            'id': 7,
            'is_owner': true,
            'studies': [
              {'id': 21, 'name': 'AKI in December', 'short_name': 'AKI-Dec'},
            ],
          })!,
          onTap: () {},
        ),
      );
      expect(find.byKey(const ValueKey('study-badge-AKI-Dec')), findsOneWidget);
    });
  });

  group('saved filters', () {
    testWidgets('open, save, rename and delete', (tester) async {
      final api = _Api();
      final asked = <Map<String, Object?>>[];
      final cubit = PatientsListCubit((page, filters) async {
        asked.add(filters);
        return PatientListPage.fromResponse({
          'data': const [],
          'meta': {'current_page': 1, 'last_page': 1, 'total': 17},
        });
      }, filters: const {'follow_up_due': 1});
      await cubit.load();
      await _pump(
        tester,
        BlocProvider.value(
          value: cubit,
          child: PatientFiltersBar(
            base: const {'follow_up_due': 1},
            hideFollowUpDue: true,
            savedFilters: api,
            sources: PatientFilterSources(
              registries: () async => const [
                ClassificationNode(
                  id: '1',
                  key: 'aki',
                  name: 'AKI',
                  kind: 'registry',
                ),
              ],
              centers: () async => const [],
              studies: () async => const [],
            ),
          ),
        ),
      );
      expect(find.text('CKD G3b below minimum · 14'), findsOneWidget);

      // Open: the saved definition on top of the list base; count updates.
      await tester.tap(find.byKey(const ValueKey('saved-filter-5')));
      await tester.pumpAndSettle();
      expect(asked.last, {
        'follow_up_due': 1,
        'classification': 'ckd',
        'stage': 'ckd_g3b',
        'minimum_complete': 0,
      });
      expect(find.text('CKD G3b below minimum · 17'), findsOneWidget);

      // Tap again clears it.
      await tester.tap(find.byKey(const ValueKey('saved-filter-5')));
      await tester.pumpAndSettle();
      expect(asked.last, {'follow_up_due': 1});

      // Save from the sheet: only once something is picked.
      await tester.tap(find.byKey(const ValueKey('patients-filter')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('filter-save')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('filter-registry-aki')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('filter-save')));
      await tester.tap(find.byKey(const ValueKey('filter-save')));
      await tester.pumpAndSettle();
      // Save waits for a name.
      expect(find.text('Still needed: Name'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('filter-name-save')));
      await tester.pumpAndSettle();
      expect(api.saved, isEmpty);
      await tester.enterText(find.byKey(const ValueKey('filter-name')), 'AKI');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('filter-name-save')));
      await tester.pumpAndSettle();
      expect(api.saved, [
        {'name': 'AKI', 'classification': 'aki'},
      ]);
      expect(asked.last, {'follow_up_due': 1, 'classification': 'aki'});
      expect(find.byKey(const ValueKey('saved-filter-9')), findsOneWidget);

      // ⋮ says what the filter holds; a long press opens the same menu.
      await tester.tap(find.byKey(const ValueKey('saved-filter-menu-5')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('saved-filter-contents')))
            .data,
        'CKD · G3B · Below minimum',
      );
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      // Long-press → rename, then delete.
      await tester.longPress(find.byKey(const ValueKey('saved-filter-5')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('saved-filter-rename')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('filter-name')),
        'CKD late',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('filter-name-save')));
      await tester.pumpAndSettle();
      expect(api.renamed, ['5=CKD late']);
      expect(find.text('CKD late · 14'), findsOneWidget);

      await tester.longPress(find.byKey(const ValueKey('saved-filter-9')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('saved-filter-delete')));
      await tester.pumpAndSettle();
      // Asks first.
      expect(api.deleted, isEmpty);
      await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
      await tester.pumpAndSettle();
      expect(api.deleted, ['9']);
      expect(find.byKey(const ValueKey('saved-filter-9')), findsNothing);
      await cubit.close();
    });

    test('a filter made of rules has no list query', () {
      SavedFilter read(Object? raw) => SavedFilter.fromJson(raw)!;
      final list = jsonDecode(
        File('test/fixtures/api/v4/contract/cohorts.json').readAsStringSync(),
      );
      final own = read(list['data'][0]);
      expect(own.canOpen, isTrue);
      expect(own.definition, {'classification': 'hd', 'minimum_complete': 0});
      final rules = read({
        'id': 6,
        'name': 'eGFR rules',
        'query': null,
        'filters': {'71': 'x'},
        'definition': {
          'match': 'all',
          'rules': [
            {'type': 'filter', 'key': 71, 'value': 'x'},
          ],
        },
      });
      expect(rules.canOpen, isFalse);
      expect(rules.definition, isEmpty);
      expect(read({'id': 7, 'name': 'Empty', 'query': []}).canOpen, isFalse);
    });

    testWidgets('a filter the list cannot show says so and lists nothing', (
      tester,
    ) async {
      final api = _Api()
        ..filters = [const SavedFilter(id: '6', name: 'eGFR rules')];
      final asked = <Map<String, Object?>>[];
      final cubit = PatientsListCubit((page, filters) async {
        asked.add(filters);
        return PatientListPage.fromResponse({'data': const []});
      });
      await cubit.load();
      asked.clear();
      await _pump(
        tester,
        BlocProvider.value(
          value: cubit,
          child: PatientFiltersBar(
            savedFilters: api,
            sources: PatientFilterSources(
              registries: () async => const [],
              centers: () async => const [],
              studies: () async => const [],
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('saved-filter-6')));
      await tester.pumpAndSettle();
      expect(asked, isEmpty);
      expect(
        find.text(
          "This filter can't be opened in the app. Open it on the website.",
        ),
        findsOneWidget,
      );
      await cubit.close();
    });

    testWidgets('no saved row and no save button without the API', (
      tester,
    ) async {
      final cubit = PatientsListCubit(
        (page, filters) async => PatientListPage.fromResponse({'data': []}),
      );
      await cubit.load();
      await _pump(
        tester,
        BlocProvider.value(
          value: cubit,
          child: PatientFiltersBar(
            sources: PatientFilterSources(
              registries: () async => const [
                ClassificationNode(id: '1', key: 'aki', name: 'AKI'),
              ],
              centers: () async => const [],
              studies: () async => const [],
            ),
          ),
        ),
      );
      expect(find.byKey(const ValueKey('saved-filters')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('patients-filter')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('filter-registry-aki')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('filter-save')), findsNothing);
      await cubit.close();
    });
  });

  group('SPSS export', () {
    testWidgets('build with options, then share and open', (tester) async {
      final api = _Api();
      final events = <String, Map<String, Object>>{};
      final shared = <String>[];
      final opened = <String>[];
      await _pump(
        tester,
        SpssExportSheet(
          api: api,
          track: (e, p) => events[e] = p,
          shareUrl: (u) async => shared.add(u),
          openUrl: (u) async => opened.add(u),
        ),
      );
      expect(find.text('-99'), findsOneWidget);
      expect(find.text('Declined'), findsOneWidget);

      // Pick sections: Build waits for one.
      await tester.tap(find.text('Pick sections'));
      await tester.pumpAndSettle();
      final build = find.byKey(const ValueKey('spss-build'));
      await tester.ensureVisible(build);
      await tester.tap(build);
      await tester.pumpAndSettle();
      expect(api.builds, isEmpty);
      await tester.tap(find.byKey(const ValueKey('spss-section-3')));
      await tester.tap(find.text('Long (one row per result)'));
      await tester.tap(find.text('Days from the episode start'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(build);
      await tester.tap(build);
      await tester.pumpAndSettle();
      expect(api.builds.single, {
        'format': 'spss',
        'sections': ['3'],
        'labs': 'long',
        'dates': 'relative',
      });
      expect(events['spss_export_built'], {'cases': 214, 'variables': 312});
      expect(find.text('Ready: 214 patients, 312 columns'), findsOneWidget);

      // Sharing is for phones; a computer downloads the file.
      final share = find.byKey(const ValueKey('spss-share'));
      final wide = tester
          .element(find.byType(SpssExportSheet))
          .isWideWindow;
      expect(share, wide ? findsNothing : findsOneWidget);
      if (!wide) await tester.tap(share);
      await tester.tap(find.byKey(const ValueKey('spss-open')));
      await tester.pumpAndSettle();
      expect(shared, wide ? isEmpty : [contains('me-214.zip')]);
      expect(opened.single, contains('me-214.zip'));
    }, variant: desktopWidths);

    testWidgets('follows the filters of the page, or takes all my patients', (
      tester,
    ) async {
      const filters = {
        '9904': ['G4', 'none'],
      };
      final build = find.byKey(const ValueKey('spss-build'));
      final api = _Api();
      Future<void> open(Map<String, Object?> filters, {bool all = false}) async {
        await _pump(
          tester,
          SpssExportSheet(
            key: UniqueKey(),
            api: api,
            filters: filters,
            filteredCount: 3,
            track: (_, _) {},
          ),
        );
        if (all) {
          await tester.tap(find.text('All my patients'));
          await tester.pumpAndSettle();
        }
        await tester.ensureVisible(build);
        await tester.tap(build);
        await tester.pumpAndSettle();
      }

      await open(filters);
      expect(api.builds.last['filters'], filters);
      await open(filters, all: true);
      expect(api.builds.last.containsKey('filters'), isFalse);
      // With no filter on the page there is nothing to choose.
      await open(const {});
      expect(find.text('All my patients'), findsNothing);
      expect(api.builds.last.containsKey('filters'), isFalse);
    });

    testWidgets('a failed build shows the error and keeps the options', (
      tester,
    ) async {
      await _pump(tester, SpssExportSheet(api: _Api()..failBuild = true));
      final build = find.byKey(const ValueKey('spss-build'));
      await tester.ensureVisible(build);
      await tester.tap(build);
      await tester.pumpAndSettle();
      expect(find.text("Couldn't build the file. Try again."), findsOneWidget);
      expect(build, findsOneWidget);
    });
  });

  group('name on publications + ORCID', () {
    testWidgets('checks ORCID and saves', (tester) async {
      final api = _Api();
      await _pump(tester, ResearchProfileCard(api: api));
      expect(find.text('Mohamed A. Ali'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('publication-name')),
        'محمد',
      );
      await tester.enterText(
        find.byKey(const ValueKey('orcid')),
        '0000-0002-1825-0098',
      );
      final save = find.byKey(const ValueKey('research-profile-save'));
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('Use Latin letters.'), findsOneWidget);
      expect(
        find.text('Check the ORCID iD (0000-0000-0000-0000).'),
        findsOneWidget,
      );
      expect(api.profiles, isEmpty);

      await tester.enterText(
        find.byKey(const ValueKey('publication-name')),
        'M. Ali',
      );
      await tester.enterText(
        find.byKey(const ValueKey('orcid')),
        '0000-0002-1694-233x',
      );
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(api.profiles.single.publicationName, 'M. Ali');
      expect(api.profiles.single.orcid, '0000-0002-1694-233X');

      // Both optional: empty saves as null.
      await tester.enterText(
        find.byKey(const ValueKey('publication-name')),
        '',
      );
      await tester.enterText(find.byKey(const ValueKey('orcid')), '');
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(api.profiles.last.publicationName, isNull);
      expect(api.profiles.last.orcid, isNull);
    });
  });
}
