import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/desktop/desktop_patients_list.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart';
import 'package:egy_akin/features/v4_patients_list/presentation/v4_patient_details.dart';
import 'package:flutter_test/flutter_test.dart';

/// The desktop patients table on v4: values of the v4 file in every row, and
/// the search box filters the table itself.
void main() {
  late List<Map<String, Object?>> calls;
  late List<String> opened;

  final page = PatientListPage.fromResponse(
    jsonDecode(
      File(
        'test/fixtures/api/v4/contract/patients-list.json',
      ).readAsStringSync(),
    ),
  );

  Future<PatientListPage> load(int number, Map<String, Object?> filters) async {
    calls.add({'page': number, ...filters});
    return page;
  }

  setUp(() {
    calls = [];
    opened = [];
  });

  Future<void> pump(
    WidgetTester tester, {
    DesktopPatientScope scope = DesktopPatientScope.my,
    Map<String, Object?> searchWithin = const {},
    List<DesktopFilterChipData> chips = const [],
  }) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider<LocalizationBloc>(
        create: (_) => LocalizationBloc(),
        child: MaterialApp(
          home: Scaffold(
            body: DesktopPatientsList(
              loadV4: load,
              searchWithin: searchWithin,
              filterChips: chips,
              scope: scope,
              scopes: DesktopPatientScope.values,
              counts: const {},
              onScope: (_) {},
              onSearch: () => opened.add('search page'),
              patients: const [
                PatientHomeDataModel(
                  id: 45,
                  name: 'Ahmed Mostafa Ali',
                  sections: SectionHomeDataModel(submitStatus: true),
                ),
              ],
              rowActions: DesktopPatientRowActions(
                onOpen: (p) => opened.add('open ${p.id}'),
                onOutcome: (p) => opened.add('outcome ${p.id}'),
                onComment: (p) => opened.add('comment ${p.id}'),
                onDoctor: (_) {},
              ),
              isLoading: false,
              totalCount: 1,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('fills eGFR, completeness, registry and the Marked sign', (
    tester,
  ) async {
    await pump(tester);

    expect(calls.single['ids'], '45');
    expect(find.text('38'), findsOneWidget);
    expect(find.text('62%'), findsOneWidget);
    expect(find.textContaining('CKD · G3b'), findsOneWidget);
    expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
    expect(find.text('Completeness'), findsOneWidget);
  });

  testWidgets('the outcome is a part of the file: the row opens the file', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Outcome'), findsNothing);
    await tester.tap(find.text('Open'));
    expect(opened, ['open 45']);
  });

  testWidgets('searches in place while typing, in the tab on screen', (
    tester,
  ) async {
    await pump(tester, scope: DesktopPatientScope.marked);
    calls.clear();

    await tester.enterText(find.byKey(const ValueKey('patients-search')), 'a');
    await tester.enterText(
      find.byKey(const ValueKey('patients-search')),
      'ahm',
    );
    await tester.pump(V4PatientDetails.searchDelay);
    await tester.pump();

    expect(calls, hasLength(1));
    expect(calls.single, containsPair('q', 'ahm'));
    expect(calls.single, containsPair('marked', 1));
    expect(opened, isEmpty);
    // The second fixture row is only in the search result.
    expect(find.textContaining('#51'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('patients-search-clear')));
    await tester.pump();
    expect(find.textContaining('#51'), findsNothing);
    expect(find.textContaining('#45'), findsOneWidget);
  });

  testWidgets('a search stays inside the filters and keeps their chips', (
    tester,
  ) async {
    Map<String, Object?> within(List<String> stages) => {
      'sheet': {'9904': stages},
      'sort': 'age',
      'direction': 'asc',
    };
    final chips = [
      DesktopFilterChipData(label: 'CKD stage: G4', onRemove: () {}),
    ];
    await pump(tester, searchWithin: within(['G4']), chips: chips);
    calls.clear();

    await tester.enterText(find.byKey(const ValueKey('patients-search')), 'ah');
    await tester.pump(V4PatientDetails.searchDelay);
    await tester.pump();
    expect(calls.single, {
      'page': 1,
      'scope': 'mine',
      ...within(['G4']),
      'q': 'ah',
      'with_egfr': 1,
    });
    expect(find.text('CKD stage: G4'), findsOneWidget);

    // The same filters drawn again ask nothing; others search again.
    calls.clear();
    await pump(tester, searchWithin: within(['G4']), chips: chips);
    expect(calls, isEmpty);
    await pump(tester, searchWithin: within(['G5']), chips: chips);
    expect(calls.single['sheet'], {
      '9904': ['G5'],
    });
  });
}
