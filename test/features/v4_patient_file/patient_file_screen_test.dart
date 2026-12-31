import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart' show DioException, RequestOptions, Response;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/add_data_sheet.dart'
    show AddDataOption;
import 'package:egy_akin/features/v4_patient_file/data/patient_file_repository.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_summary.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/patient_file_cubit.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/patient_file_screen.dart';
import 'package:flutter_test/flutter_test.dart';

dynamic _fixture(String name) =>
    jsonDecode(File('test/fixtures/api/v4/$name').readAsStringSync());

class _Repo implements PatientFileRepository {
  _Repo(
    this.overviewFixture, {
    this.fail = false,
    this.closedBecause,
    this.withSummary = false,
    this.aiEntry = false,
    this.submitted = false,
  });
  final String overviewFixture;
  bool fail;

  /// The server's words when this doctor may not open the file.
  final String? closedBecause;
  final bool withSummary;
  final bool aiEntry;

  /// Every registry of the file is submitted.
  final bool submitted;

  @override
  Future<PatientSummary> summary(String patientId) async {
    if (!withSummary) throw Exception('no summary yet');
    return PatientSummary.fromResponse(
      _fixture('contract/patient-summary.json'),
    );
  }

  @override
  Future<List<PatientFileItem>> files(String patientId) async => const [];

  @override
  Future<PatientOverview> overview(String patientId) async {
    if (fail) throw Exception('offline');
    if (closedBecause != null) {
      final request = RequestOptions(path: '/patients/$patientId');
      throw DioException(
        requestOptions: request,
        response: Response(
          requestOptions: request,
          statusCode: 403,
          data: {'value': false, 'message': closedBecause},
        ),
      );
    }
    final body = _fixture(overviewFixture) as Map;
    if (aiEntry) {
      (body['data'] as Map)['features'] = {'ai_entry': true};
    }
    if (submitted) {
      for (final e in (body['data'] as Map)['episodes'] as List) {
        (e as Map)['status'] = 'submitted';
      }
    }
    return PatientOverview.fromResponse(body);
  }

  @override
  Future<List<JourneyItem>> journey(String patientId) async =>
      JourneyItem.listFromResponse(_fixture('patient-journey.json'));
}

/// Phone and desktop widths, light and dark, LTR and RTL.
class _Look {
  const _Look(this.width, {this.dark = false, this.rtl = false});
  final double width;
  final bool dark;
  final bool rtl;

  @override
  String toString() =>
      '${width.toInt()}${dark ? ' dark' : ''}${rtl ? ' rtl' : ''}';
}

final _looks = ValueVariant<_Look>({
  const _Look(390),
  const _Look(390, dark: true, rtl: true),
  const _Look(1280),
  const _Look(1280, dark: true),
});

Future<PatientFileCubit> _pump(
  WidgetTester tester,
  _Repo repo, {
  ValueChanged<PatientEpisode>? onReview,
  ValueChanged<PatientEpisode>? onFillMissing,
  ValueChanged<String>? onOpenEpisode,
  ValueChanged<SummaryToDo>? onOpenToDo,
  ValueChanged<AddDataOption?>? onAddDataWith,
  List<PatientFileTab> tabs = const [],
  String? labsTabKey,
  VoidCallback? onAllLabs,
  String? initialTab,
  ValueChanged<String?>? onTab,
}) async {
  final look = _looks.currentValue!;
  final size = Size(look.width, 1400);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final cubit = PatientFileCubit(repo, '45')..load();
  await tester.pumpWidget(
    DesktopShellScope(
      active: look.width >= 900,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: ScreenUtilInit(
          designSize: responsiveDesignSize(size),
          builder: (_, __) => MaterialApp(
            theme: ThemeData(
              brightness: look.dark ? Brightness.dark : Brightness.light,
            ),
            builder: (context, child) => Directionality(
              textDirection: look.rtl ? TextDirection.rtl : TextDirection.ltr,
              child: child!,
            ),
            home: BlocProvider.value(
              value: cubit,
              child: PatientFileScreen(
                onReview: onReview ?? (_) {},
                onFillMissing: onFillMissing ?? (_) {},
                onOpenEpisode: onOpenEpisode ?? (_) {},
                onOpenToDo: onOpenToDo,
                onAddDataWith: onAddDataWith,
                tabs: tabs,
                labsTabKey: labsTabKey,
                onAllLabs: onAllLabs,
                initialTab: initialTab,
                onTab: onTab,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return cubit;
}

/// [text] inside one fact of the header's summary.
Finder _inFact(String key, String text) =>
    find.descendant(of: find.byKey(ValueKey(key)), matching: find.text(text));

void main() {
  testWidgets('starts on the tab in the address and tells of a change', (
    tester,
  ) async {
    final told = <String?>[];
    await _pump(
      tester,
      _Repo('patient-overview.json'),
      initialTab: 'data',
      onTab: told.add,
      tabs: [
        PatientFileTab(
          key: 'data',
          icon: Icons.assignment_outlined,
          label: 'Data',
          builder: (_) => const Text('data tab body'),
        ),
      ],
    );
    expect(find.text('data tab body'), findsOneWidget);
    await tester.tap(find.text('Overview'));
    await tester.pumpAndSettle();
    expect(find.text('data tab body'), findsNothing);
    expect(told, [null]);
  }, variant: _looks);

  testWidgets('full file: header, summary bar, cards, review', (tester) async {
    PatientEpisode? reviewed;
    PatientEpisode? filled;
    String? opened;
    await _pump(
      tester,
      _Repo('patient-overview.json'),
      onReview: (e) => reviewed = e,
      onFillMissing: (e) => filled = e,
      onOpenEpisode: (id) => opened = id,
    );
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Ahmed Ali'), findsOneWidget);
    expect(_inFact('summary-egfr', '38.2'), findsOneWidget);
    expect(find.text('Penicillin allergy'), findsOneWidget);
    expect(find.text('AKI · Stage 2'), findsWidgets);
    expect(
      find.text('Creatinine rose 2.1× from baseline: AKI stage 2.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('attention-minimum')), findsOneWidget);
    expect(find.byKey(const ValueKey('todo-follow-up')), findsOneWidget);
    expect(find.text('Dr. Mona'), findsOneWidget);
    expect(find.text('AKI outcomes 2027'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('attention-fill-missing')),
    );
    await tester.tap(find.byKey(const ValueKey('attention-fill-missing')));
    expect(filled?.id, '7');

    await tester.ensureVisible(find.byKey(const ValueKey('registry-8')));
    await tester.tap(find.byKey(const ValueKey('registry-8')));
    expect(opened, '8');

    await tester.tap(find.byKey(const ValueKey('patient-file-review')));
    expect(reviewed?.id, '7');
  }, variant: _looks);

  testWidgets('the buttons at the foot leave while the keyboard is up', (
    tester,
  ) async {
    await _pump(
      tester,
      _Repo('patient-overview.json', aiEntry: true),
      onAddDataWith: (_) {},
    );
    final wide = _looks.currentValue!.width >= 900;
    final review = find.byKey(const ValueKey('patient-file-review'));
    final add = find.byKey(const ValueKey('patient-file-add-data'));
    expect(review, findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(review, wide ? findsOneWidget : findsNothing);
    if (!wide) expect(add, findsNothing);
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    expect(review, findsOneWidget);
    expect(add, findsWidgets);
  }, variant: _looks);

  testWidgets('early server: nulls and empties show safely, no eGFR yet', (
    tester,
  ) async {
    await _pump(tester, _Repo('patient-overview-early.json'));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Patient #46'), findsOneWidget);
    expect(_inFact('summary-egfr', '—'), findsOneWidget);
    expect(_inFact('summary-egfr', 'No eGFR yet'), findsOneWidget);
    expect(find.byKey(const ValueKey('summary-completeness')), findsNothing);
    expect(find.text('No registry yet.'), findsOneWidget);
    expect(find.byKey(const ValueKey('attention-minimum')), findsNothing);
    expect(find.byKey(const ValueKey('overview-attention')), findsNothing);
    expect(find.byKey(const ValueKey('patient-file-review')), findsNothing);
    expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
  }, variant: _looks);

  testWidgets('server contract: owner file renders, population indented', (
    tester,
  ) async {
    await _pump(tester, _Repo('contract/patient-overview-owner.json'));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Ahmed Mostafa Ali'), findsOneWidget);
    expect(find.byKey(const ValueKey('registry-10')), findsOneWidget);
    final parent = tester.getRect(find.byKey(const ValueKey('registry-9')));
    final child = tester.getRect(find.byKey(const ValueKey('registry-10')));
    final rtl = _looks.currentValue!.rtl;
    expect(rtl ? child.right < parent.right : child.left > parent.left, isTrue);
    expect(find.byKey(const ValueKey('patient-file-review')), findsOneWidget);
  }, variant: _looks);

  testWidgets('load failure offers retry', (tester) async {
    final repo = _Repo('patient-overview.json', fail: true);
    await _pump(tester, repo);
    expect(find.byKey(const ValueKey('patient-file-retry')), findsOneWidget);
    repo.fail = false;
    await tester.tap(find.byKey(const ValueKey('patient-file-retry')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ahmed Ali'), findsOneWidget);
  }, variant: _looks);

  testWidgets('a file closed to this doctor says why, without a retry', (
    tester,
  ) async {
    await _pump(
      tester,
      _Repo(
        'patient-overview.json',
        closedBecause: 'You cannot open this patient.',
      ),
    );
    expect(find.text("You don't have access to this file."), findsOneWidget);
    expect(find.text('Back to my patients'), findsOneWidget);
    expect(find.byKey(const ValueKey('patient-file-retry')), findsNothing);
  }, variant: _looks);

  testWidgets('summary cards: kidney function, trends, discussion, server to do', (
    tester,
  ) async {
    SummaryToDo? openedToDo;
    await _pump(
      tester,
      _Repo('patient-overview.json', withSummary: true),
      onOpenToDo: (t) => openedToDo = t,
    );
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('overview-kidney-function')), findsOneWidget);
    // The values that can't be worked out share one line until it is opened.
    expect(find.text('Not calculable'), findsNothing);
    final waiting = find.byKey(const ValueKey('kidney-waiting'));
    await tester.ensureVisible(waiting);
    await tester.pumpAndSettle();
    await tester.tap(waiting);
    await tester.pumpAndSettle();
    expect(find.text('Not calculable'), findsWidgets);
    expect(find.text('Kidney failure risk, 5 years (KFRE)'), findsOneWidget);
    expect(find.text('kfre'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('kidney-egfr_ckd_epi_current')),
        matching: find.textContaining('38.2', findRichText: true),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('overview-trends')), findsOneWidget);
    expect(find.byIcon(Icons.arrow_downward_rounded), findsOneWidget);
    expect(find.text('Check potassium tomorrow.'), findsOneWidget);
    // One follow-up row, though both the overview and the summary know it.
    expect(find.byKey(const ValueKey('todo-follow-up')), findsOneWidget);
    expect(find.text('Add: Basal creatinine'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('todo-item-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('todo-item-0')));
    expect(openedToDo?.sectionId, '6');
  }, variant: _looks);

  testWidgets('All labs opens the Labs & trends tab when it exists', (
    tester,
  ) async {
    var pushed = 0;
    final labsTab = PatientFileTab(
      key: 'labs',
      icon: Icons.science_outlined,
      label: 'Labs & trends',
      builder: (_) => const Text('labs tab body'),
    );
    await _pump(
      tester,
      _Repo('patient-overview.json', withSummary: true),
      tabs: [labsTab],
      labsTabKey: 'labs',
      onAllLabs: () => pushed++,
    );
    await tester.ensureVisible(find.text('All labs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All labs'));
    await tester.pumpAndSettle();
    expect(find.text('labs tab body'), findsOneWidget);
    expect(pushed, 0);

    // No such tab: the old page opens.
    await _pump(
      tester,
      _Repo('patient-overview.json', withSummary: true),
      labsTabKey: 'labs',
      onAllLabs: () => pushed++,
    );
    await tester.ensureVisible(find.text('All labs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All labs'));
    await tester.pumpAndSettle();
    expect(pushed, 1);
  }, variant: _looks);

  testWidgets('no summary: cards hidden, file still opens', (tester) async {
    await _pump(tester, _Repo('patient-overview.json'));
    expect(find.byKey(const ValueKey('overview-kidney-function')), findsNothing);
    expect(find.byKey(const ValueKey('overview-trends')), findsNothing);
    expect(find.byKey(const ValueKey('overview-discussion')), findsNothing);
    expect(find.byKey(const ValueKey('attention-minimum')), findsOneWidget);
  }, variant: _looks);

  testWidgets('"Add with AI" is offered once, and not after the final submit', (
    tester,
  ) async {
    final button = find.text('Add with AI');
    final opened = <AddDataOption?>[];
    for (final (aiEntry, submitted, shown) in [
      (false, false, findsNothing),
      (true, false, findsOneWidget),
      (true, true, findsNothing),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await _pump(
        tester,
        _Repo('patient-overview.json', aiEntry: aiEntry, submitted: submitted),
        onAddDataWith: opened.add,
      );
      expect(button, shown, reason: '$aiEntry $submitted');
      expect(find.byKey(const ValueKey('add-data-banner')), findsNothing);
      if (shown == findsOneWidget) await tester.tap(button);
    }
    expect(opened, [null]);
  }, variant: _looks);

  testWidgets('journey timeline: done, suggested, due; tap opens episode', (
    tester,
  ) async {
    String? opened;
    await _pump(
      tester,
      _Repo('patient-overview.json'),
      onOpenEpisode: (id) => opened = id,
    );
    final card = find.byKey(const ValueKey('overview-journey'));
    await tester.ensureVisible(card);
    expect(find.text('AKI started'), findsOneWidget);
    expect(find.textContaining('Suggested'), findsOneWidget);
    // Due, or how far away it still is (`JourneyTimeline` test).
    expect(find.textContaining(RegExp(r'Due|In \d+')), findsWidgets);
    expect(find.text('Show all'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('journey-2')));
    expect(opened, '7');
    expect(tester.takeException(), isNull);
  }, variant: _looks);
}
