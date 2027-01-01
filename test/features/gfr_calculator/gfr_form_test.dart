import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_equation_formulas.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_input.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_start.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/widgets/gfr_result_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

Future<GfrCalculatorCubit> _pump(
  WidgetTester tester, {
  GfrStart? start,
  bool desktop = true,
}) async {
  tester.view.physicalSize = Size(desktop ? 1200 : 1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final cubit = GfrCalculatorCubit(
    AppPreferences(await SharedPreferences.getInstance()),
  )..fillFrom(start);
  addTearDown(cubit.close);
  await tester.pumpWidget(
    DesktopShellScope(
      active: desktop,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          BlocProvider<GfrCalculatorCubit>.value(value: cubit),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => const MaterialApp(
            home: Scaffold(
              body: GfrCalculatorScreen(homeDataModel: HomeModelResponse()),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return cubit;
}

Future<void> _type(WidgetTester tester, String box, String value) async {
  await tester.enterText(_key('gfr-$box'), value);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

String _shown(GfrCalculatorCubit cubit, GfrInput input) =>
    cubit.box(input).text;

void main() {
  // Copied from the server's tests/Fixtures/calculations: the app, the server
  // and the website must give the same number.
  test('the equations give the numbers of the server', () {
    final fixture =
        jsonDecode(
              File(
                'test/fixtures/calculations/egfr-ckd-epi.json',
              ).readAsStringSync(),
            )
            as Map;
    for (final raw in fixture['cases'] as List) {
      final inputs = raw['inputs'] as Map;
      final expected = raw['expected'] as Map;
      if (inputs['age'] == null) continue;
      final lines = {
        for (final line in computeNkfEgfrResults(
          age: (inputs['age'] as num).toInt(),
          isFemale: inputs['female'] == true,
          scr: (inputs['creatinine'] as num?)?.toDouble(),
          scys: (inputs['cystatin'] as num?)?.toDouble(),
        ))
          line.labelKey: line.egfr,
      };
      for (final (key, label) in [
        ('egfr_cr', AppStrings.ckdEpiCreatinine2021),
        ('egfr_cr_cys', AppStrings.ckdEpiCreatinineCystatin2021),
        ('egfr_cys', AppStrings.ckdEpiCystatinC2012),
      ]) {
        if (!expected.containsKey(key)) continue;
        final value = expected[key] as num?;
        expect(
          lines[label],
          value == null ? isNull : closeTo(value, 0.01),
          reason: '${raw['name']} $key',
        );
      }
    }
  });

  test('a rounded number never reaches the next category', () {
    expect(gfrNumberText(59.6), '59.6');
    expect(gfrNumberText(59.96), '59.9');
    expect(gfrNumberText(60.4), '60');
    expect(gfrNumberText(86.16), '86');
    expect(gfrNumberText(29.7), '29.7');
    // mL/min has no category limits.
    expect(gfrNumberText(59.6, indexed: false), '60');
  });

  testWidgets('no sex is chosen for the doctor, and a changed value takes the '
      'old result away', (tester) async {
    final cubit = await _pump(tester);
    expect(cubit.genderForm, isEmpty);
    await _type(tester, 'creatinine', '1.8');
    await _type(tester, 'age', '60');
    expect(find.text('Still needed: Gender'), findsOneWidget);
    await _tap(tester, find.text(AppStrings.male));
    await _tap(tester, _key('gfr-calculate'));
    expect(_key('gfr-result-inputs'), findsOneWidget);
    expect(find.text('43'), findsWidgets);

    await _type(tester, 'creatinine', '1.9');
    expect(_key('gfr-result-inputs'), findsNothing);
    expect(find.text(AppStrings.gfrResultPlaceholder), findsOneWidget);

    await _tap(tester, _key('gfr-calculate'));
    expect(_key('gfr-result-inputs'), findsOneWidget);
    await _tap(tester, find.text(AppStrings.female));
    expect(_key('gfr-result-inputs'), findsNothing);
  });

  testWidgets('a cystatin C value whose box went with a change of equation '
      'never counts', (tester) async {
    final cubit = await _pump(tester);
    cubit
      ..changeNkfBiomarkerMode(
        GfrCalculatorCubit.nkfBiomarkerBoth,
      )
      ..cystatinForm = '3.0'
      ..changeEquationTypeValue('MDRD')
      ..changeEquationTypeValue(GfrCalculatorCubit.equationNkfEgfr);
    expect(cubit.cystatinForm, isEmpty);
    expect(cubit.showNkfCystatinField, isFalse);
  });

  testWidgets('both markers: the combined value leads and gives the category', (
    tester,
  ) async {
    final cubit = await _pump(tester);
    cubit.changeNkfBiomarkerMode(GfrCalculatorCubit.nkfBiomarkerBoth);
    cubit.changeGenderValue('Male');
    await tester.pumpAndSettle();
    await _type(tester, 'creatinine', '1.2');
    await _type(tester, 'cystatin', '1.8');
    await _type(tester, 'age', '60');
    await _tap(tester, _key('gfr-calculate'));

    final combined = GfrEquationFormulas.ckdEpiCreatinineCystatin2021(
      isFemale: false,
      age: 60,
      scr: 1.2,
      scys: 1.8,
    );
    final creatinine = GfrEquationFormulas.ckdEpiCreatinine2021(
      isFemale: false,
      age: 60,
      scr: 1.2,
    );
    expect(gfrCkdStageLabel(combined), isNot(gfrCkdStageLabel(creatinine)));
    final result = _key('gfr-result');
    final top = tester.getTopLeft(
      find.descendant(
        of: result,
        matching: find.text(AppStrings.ckdEpiCreatinineCystatin2021),
      ),
    );
    final second = tester.getTopLeft(
      find.descendant(
        of: result,
        matching: find.text(AppStrings.ckdEpiCreatinine2021),
      ),
    );
    expect(top.dy, lessThan(second.dy));
    final numbers = find.descendant(
      of: result,
      matching: find.textContaining(
        gfrNumberText(combined),
        findRichText: true,
      ),
    );
    expect(numbers, findsWidgets);
    // One category, the combined value's.
    expect(
      find.descendant(
        of: result,
        matching: find.textContaining('${AppStrings.gfrCategory} '),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: result,
        matching: find.text(
          '${AppStrings.gfrCategory} ${gfrCkdStageLabel(combined)}',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Sobh: mL/min, no category and no sex', (tester) async {
    final cubit = await _pump(tester);
    await _tap(tester, find.text('Sobh'));
    expect(find.text(AppStrings.male), findsNothing);
    await _type(tester, 'creatinine', '1');
    await _type(tester, 'height', '170');
    await _type(tester, 'weight', '70');
    await _type(tester, 'age', '40');
    await _tap(tester, _key('gfr-calculate'));

    final result = _key('gfr-result');
    expect(
      find.descendant(
        of: result,
        matching: find.textContaining('mL/min', findRichText: true),
      ),
      findsWidgets,
    );
    expect(
      find.descendant(
        of: result,
        matching: find.textContaining('1.73', findRichText: true),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: result,
        matching: find.textContaining(AppStrings.gfrCategory),
      ),
      findsNothing,
    );
    expect(cubit.gfrHistory.single.gender, isNull);
    expect(cubit.gfrHistory.single.height, '170');
  });

  testWidgets('the unit turns the number round, and back to the same one', (
    tester,
  ) async {
    final cubit = await _pump(tester);
    await _type(tester, 'creatinine', '1.8');
    cubit.changeCreatinineUnit(GfrCalculatorCubit.unitUmolL);
    await tester.pumpAndSettle();
    expect(_shown(cubit, GfrInput.creatinine), '159');
    cubit.changeCreatinineUnit(GfrCalculatorCubit.unitMgDl);
    await tester.pumpAndSettle();
    expect(_shown(cubit, GfrInput.creatinine), '1.8');

    // A number typed in between is turned by itself.
    cubit.changeCreatinineUnit(GfrCalculatorCubit.unitUmolL);
    await _type(tester, 'creatinine', '221');
    cubit.changeCreatinineUnit(GfrCalculatorCubit.unitMgDl);
    await tester.pumpAndSettle();
    expect(_shown(cubit, GfrInput.creatinine), '2.5');
  });

  testWidgets('a saved line fills the form again', (tester) async {
    final cubit = await _pump(tester);
    await _type(tester, 'creatinine', '1.8');
    await _type(tester, 'age', '60');
    await _tap(tester, find.text(AppStrings.male));
    await _tap(tester, _key('gfr-calculate'));
    final saved = cubit.gfrHistory.single;

    cubit.resetForm();
    await tester.pumpAndSettle();
    expect(_shown(cubit, GfrInput.creatinine), isEmpty);
    expect(cubit.genderForm, isEmpty);
    expect(_key('gfr-result-inputs'), findsNothing);

    cubit.useHistoryEntry(saved);
    await tester.pumpAndSettle();
    expect(_shown(cubit, GfrInput.creatinine), '1.8');
    expect(_shown(cubit, GfrInput.age), '60');
    expect(cubit.genderForm, 'Male');
    await _tap(tester, _key('gfr-calculate'));
    expect(cubit.gfrHistory, hasLength(2));
  });

  for (final desktop in [true, false]) {
    testWidgets("filled from a patient's file, and says so "
        '(${desktop ? 'desktop' : 'phone'})', (tester) async {
      final cubit = await _pump(
        tester,
        desktop: desktop,
        start: GfrStart(
          age: 60,
          gender: 'female',
          creatinine: 1.8,
          creatinineDate: DateTime(2026, 12, 20),
        ),
      );
      expect(_shown(cubit, GfrInput.creatinine), '1.8');
      expect(_shown(cubit, GfrInput.age), '60');
      expect(cubit.genderForm, 'Female');
      expect(_key('gfr-filled-from-file'), findsOneWidget);
      expect(find.textContaining('Still needed'), findsNothing);

      cubit.resetForm();
      await tester.pumpAndSettle();
      expect(_key('gfr-filled-from-file'), findsNothing);
    });
  }
}
