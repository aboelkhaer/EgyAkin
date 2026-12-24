import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/all_doctors_patients/data/models/get_filters_options_model_response.dart';
import 'package:egy_akin/features/all_doctors_patients/presentation/pages/widgets/build_filter_widget.dart';
import 'package:flutter_test/flutter_test.dart';

class _Cubit {
  Map<String, String> formData = {};
  Map<String, TextEditingController> controllers = {};
  final applied = <Map<String, String>>[];

  void setFiltersForRequest(Object? _) {}

  void textFormFieldControllersInit(
    List<GetFiltersOptionsDataModelResponse> filters,
  ) {
    for (final f in filters) {
      controllers['${f.id}'] = TextEditingController(text: formData['${f.id}']);
    }
  }

  void resetFormData() => formData.clear();

  void applyPatientFilters(String _) => applied.add({...formData});
}

const _filters = [
  GetFiltersOptionsDataModelResponse(
    id: 8,
    condition: 'Sex',
    values: ['Male', 'Female'],
    type: 'checkbox',
    group: 'patient',
    groupName: 'Patient',
    options: [
      {'value': 'Male', 'label': 'ذكر'},
      {'value': 'Female', 'label': 'أنثى'},
    ],
  ),
  GetFiltersOptionsDataModelResponse(
    id: 7,
    condition: 'Age',
    type: 'number_range',
    group: 'patient',
    groupName: 'Patient',
  ),
  GetFiltersOptionsDataModelResponse(
    id: 9904,
    condition: 'CKD stage',
    values: ['G4', 'G5', 'none'],
    type: 'multiple',
    group: 'registry',
    groupName: 'Registry and kidney function',
    options: [
      {'value': 'G4', 'label': 'G4'},
      {'value': 'G5', 'label': 'G5'},
      {'value': 'none', 'label': 'No stage'},
    ],
  ),
];

void main() {
  late _Cubit cubit;
  var resets = 0;

  setUp(() {
    cubit = _Cubit();
    resets = 0;
  });

  Future<void> open(WidgetTester tester) async {
    const size = Size(390, 1200);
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
          builder: (_, _) => MaterialApp(
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      body: BuildFilterWidget(
                        filters: _filters,
                        cubit: cubit,
                        isCurrentDoctor: true,
                        onReset: () => resets++,
                      ),
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('groups, several stages, texts from the server', (tester) async {
    cubit.formData['only_my_patients'] = 'true';
    await open(tester);
    expect(find.text('Filter'), findsOneWidget);
    expect(find.text('Create filter'), findsNothing);
    expect(find.text('Patient'), findsOneWidget);
    expect(find.text('Registry and kidney function'), findsOneWidget);
    // What only says whose patients these are is not counted.
    expect(find.text('1'), findsNothing);

    await tester.tap(find.text('ذكر'));
    await tester.tap(find.text('G4'));
    await tester.pump();
    await tester.tap(find.text('No stage'));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(cubit.applied.single, {
      'only_my_patients': 'true',
      '8': 'Male',
      '9904': 'G4,none',
    });
  });

  testWidgets('a number box takes Arabic digits and nothing but digits', (
    tester,
  ) async {
    await open(tester);
    final from = find.descendant(
      of: find.byKey(const ValueKey('filter-7-from')),
      matching: find.byType(EditableText),
    );
    await tester.enterText(from, '١٨ سنة');
    await tester.pump();
    expect(cubit.formData['7'], '{from:18}');
    await tester.enterText(from, '');
    await tester.pump();
    expect(cubit.formData, isEmpty);
  });

  testWidgets('closing without Apply changes nothing', (tester) async {
    cubit.formData['9904'] = 'G5';
    await open(tester);
    await tester.tap(find.text('G4'));
    await tester.pump();
    expect(cubit.formData['9904'], 'G5,G4');
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(cubit.formData, {'9904': 'G5'});
    expect(cubit.applied, isEmpty);
  });

  testWidgets('Reset takes the filters off the list at once', (tester) async {
    cubit.formData['9904'] = 'G5';
    await open(tester);
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(resets, 1);
    expect(cubit.formData, isEmpty);
    expect(find.text('Apply'), findsNothing);

    // Nothing was on the list yet: only the choices here go.
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('G4'));
    await tester.pump();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(resets, 1);
    expect(cubit.formData, isEmpty);
    expect(find.text('Apply'), findsOneWidget);
  });
}
