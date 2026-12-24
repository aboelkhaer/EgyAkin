import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/desktop/desktop_patients_list.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Widget child, {double width = 1300}) {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    BlocProvider<LocalizationBloc>(
      create: (_) => LocalizationBloc(),
      child: MaterialApp(home: Scaffold(body: child)),
    ),
  );
}

const _draft = PatientHomeDataModel(
  id: 101,
  name: 'Mona Adel',
  hospital: 'Ain Shams University',
  age: 61,
  egfr: 18,
  egfrDelta: -7,
  doctor: DoctorModel(id: 7, firstName: 'Mohamed', lastName: 'Ibrahim'),
  sections: SectionHomeDataModel(submitStatus: false, outcomeStatus: false),
  sectionsCompleted: 4,
  sectionsTotal: 8,
);

const _submitted = PatientHomeDataModel(
  id: 102,
  name: 'Youssef Hany',
  hospital: 'Kasr Al Ainy',
  age: 47,
  egfr: 64,
  egfrDelta: 6,
  doctor: DoctorModel(id: 9, firstName: 'Sara', lastName: 'Elhosary'),
  sections: SectionHomeDataModel(submitStatus: true, outcomeStatus: false),
  sectionsCompleted: 8,
  sectionsTotal: 8,
);

DesktopPatientsList _list({
  required List<String> calls,
  DesktopPatientScope scope = DesktopPatientScope.my,
  List<PatientHomeDataModel> patients = const [_draft, _submitted],
  bool tools = true,
  bool hasMore = true,
  bool isLoading = false,
  List<DesktopFilterChipData> chips = const [],
}) {
  return DesktopPatientsList(
    scope: scope,
    scopes: DesktopPatientScope.values,
    counts: const {
      DesktopPatientScope.my: 24,
      DesktopPatientScope.all: 510,
      DesktopPatientScope.marked: 5,
    },
    onScope: (s) => calls.add('scope ${s.name}'),
    onSearch: () => calls.add('search'),
    onNewPatient: () => calls.add('new'),
    onExport: tools ? () => calls.add('export') : null,
    onFilter: tools ? () => calls.add('filter') : null,
    activeFilterCount: chips.length,
    sortLabel: tools ? 'Last updated' : null,
    onSort: tools ? (_) => calls.add('sort') : null,
    filterChips: chips,
    onResetFilters: chips.isEmpty ? null : () => calls.add('reset'),
    patients: patients,
    rowActions: DesktopPatientRowActions(
      onOpen: (p) => calls.add('open ${p.id}'),
      onOutcome: (p) => calls.add('outcome ${p.id}'),
      onComment: (p) => calls.add('comment ${p.id}'),
      onDoctor: (p) => calls.add('doctor ${p.id}'),
    ),
    isLoading: isLoading,
    totalCount: 24,
    hasMore: hasMore,
    onLoadMore: () => calls.add('more'),
  );
}

void main() {
  testWidgets('toolbar, scopes and header actions call back', (tester) async {
    final calls = <String>[];
    await _pump(tester, _list(calls: calls));

    expect(find.text('Patients'), findsOneWidget);
    expect(find.text('Patients you added'), findsOneWidget);
    expect(find.text('My patients · 24'), findsOneWidget);
    expect(find.text('Marked · 5'), findsOneWidget);
    expect(find.text('Sort: Last updated'), findsOneWidget);

    await tester.tap(find.text('All patients · 510'));
    await tester.tap(find.text('Marked · 5'));
    await tester.tap(find.text('Search patients'));
    await tester.tap(find.text('Filter'));
    await tester.tap(find.text('Sort: Last updated'));
    await tester.tap(find.text('Export filtered'));
    await tester.tap(find.text('New Patient'));
    expect(calls, [
      'scope all',
      'scope marked',
      'search',
      'filter',
      'sort',
      'export',
      'new',
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rows show eGFR, sections and the right action', (tester) async {
    final calls = <String>[];
    await _pump(tester, _list(calls: calls, scope: DesktopPatientScope.all));

    expect(find.text('Mona Adel'), findsOneWidget);
    expect(find.text('61y · #101'), findsOneWidget);
    expect(find.text('4 of 8'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
    expect(find.text('Submitted'), findsOneWidget);
    expect(find.text('Showing 2 of 24'), findsOneWidget);

    // Draft resumes on the patient page; submitted opens the outcome.
    await tester.tap(find.text('Resume'));
    await tester.tap(find.text('Outcome'));
    await tester.tap(find.text('Comment').first);
    await tester.tap(find.text('Sara Elhosary'));
    await tester.tap(find.text('Kasr Al Ainy'));
    await tester.tap(find.text('Load More'));
    expect(calls, [
      'open 101',
      'outcome 102',
      'comment 101',
      'doctor 102',
      'open 102',
      'more',
    ]);
  });

  testWidgets('eGFR says what it was, and own lists have no Doctor', (
    tester,
  ) async {
    await _pump(
      tester,
      _list(
        calls: [],
        patients: [
          _draft.copyWith(egfr: 16, egfrDelta: -64, egfrPrevious: 80),
          _submitted.copyWith(egfrDelta: null),
        ],
      ),
    );
    expect(find.text('was 80'), findsOneWidget);
    expect(find.text('64'), findsOneWidget); // its eGFR, and no bare change
    expect(find.text('Doctor'), findsNothing);
    expect(find.text('Hospital'), findsOneWidget);

    await _pump(tester, _list(calls: [], scope: DesktopPatientScope.all));
    expect(find.text('Doctor'), findsOneWidget);
  });

  testWidgets('a small window drops Doctor, then Hospital, before the rest', (
    tester,
  ) async {
    Future<Set<String>> columns(double width) async {
      await _pump(
        tester,
        _list(calls: [], scope: DesktopPatientScope.all),
        width: width,
      );
      expect(tester.takeException(), isNull);
      return {
        for (final name in ['Doctor', 'Hospital', 'Updated', 'eGFR'])
          if (find.text(name).evaluate().isNotEmpty) name,
      };
    }

    expect(await columns(1300), {'Doctor', 'Hospital', 'Updated', 'eGFR'});
    expect(await columns(1100), {'Hospital', 'Updated', 'eGFR'});
    expect(await columns(1000), {'Updated', 'eGFR'});
    expect(await columns(800), {'eGFR'});
  });

  testWidgets('filter chips remove one filter or reset all', (tester) async {
    final calls = <String>[];
    await _pump(
      tester,
      _list(
        calls: calls,
        chips: [
          DesktopFilterChipData(
            label: 'Hospital: Kasr Al Ainy',
            onRemove: () => calls.add('remove hospital'),
          ),
        ],
      ),
    );
    expect(find.text('Filtered by'), findsOneWidget);
    expect(find.text('1'), findsOneWidget); // badge on Filter
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.tap(find.text('Reset'));
    expect(calls, ['remove hospital', 'reset']);
  });

  testWidgets('marked tab hides list tools; empty and loading states', (
    tester,
  ) async {
    final calls = <String>[];
    await _pump(
      tester,
      _list(
        calls: calls,
        scope: DesktopPatientScope.marked,
        tools: false,
        patients: const [],
        hasMore: false,
      ),
    );
    expect(find.text('Patients you marked to follow'), findsOneWidget);
    expect(find.text('Filter'), findsNothing);
    expect(find.textContaining('Sort'), findsNothing);
    expect(find.text('Export filtered'), findsNothing);
    expect(find.text('No patients to show'), findsOneWidget);
    expect(find.text('Load More'), findsNothing);

    await _pump(
      tester,
      _list(calls: calls, patients: const [], isLoading: true, hasMore: false),
    );
    expect(find.text('No patients to show'), findsNothing);
  });

  testWidgets('narrow page scrolls the table sideways without overflow', (
    tester,
  ) async {
    await _pump(tester, _list(calls: []), width: 700);
    expect(tester.takeException(), isNull);
    expect(find.text('Mona Adel'), findsOneWidget);
  });
}
