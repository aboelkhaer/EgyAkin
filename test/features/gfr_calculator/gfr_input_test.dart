import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/gfr_calculator/data/models/gfr_calculator_model_response.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_equation_formulas.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_history_result_codec.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_input.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/widgets/gfr_calculator_theme.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/widgets/gfr_calculator_ui.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/widgets/gfr_result_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the box holds after [typed] is put into it.
String _typed(List<TextInputFormatter> formatters, String typed) {
  var value = TextEditingValue(
    text: typed,
    selection: TextSelection.collapsed(offset: typed.length),
  );
  for (final formatter in formatters) {
    value = formatter.formatEditUpdate(TextEditingValue.empty, value);
  }
  return value.text;
}

Future<GfrCalculatorCubit> _pumpPhone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final cubit = GfrCalculatorCubit(
    AppPreferences(await SharedPreferences.getInstance()),
  );
  addTearDown(cubit.close);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        BlocProvider<GfrCalculatorCubit>.value(value: cubit),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => MaterialApp(
          theme: ThemeData(fontFamily: 'Plex'),
          home: const GfrCalculatorScreen(homeDataModel: HomeModelResponse()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return cubit;
}

/// Fills the boxes on the screen from top to bottom and presses Calculate.
Future<void> _calculate(
  WidgetTester tester,
  List<String> values, {
  bool chooseSex = true,
}) async {
  if (chooseSex) await _tapText(tester, AppStrings.male);
  final boxes = find.byType(TextFormField);
  expect(boxes, findsNWidgets(values.length));
  for (var i = 0; i < values.length; i++) {
    await tester.enterText(boxes.at(i), values[i]);
  }
  await tester.pump();
  await _tapText(tester, AppStrings.calculate);
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final target = find.text(text).first;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  // The test font is far wider than a real one: the phone rows overflow in it.
  setUpAll(() async {
    final loader = FontLoader('Plex');
    for (final file in Directory('assets/fonts/ibm_plex').listSync()) {
      if (file is File && file.path.endsWith('.ttf')) {
        loader.addFont(
          file.readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
        );
      }
    }
    await loader.load();
  });

  test(
    'the boxes turn Arabic digits and a decimal comma into 0-9 and a dot',
    () {
      expect(_typed(gfrAgeInputFormatters, '٥٤'), '54');
      expect(_typed(gfrAgeInputFormatters, '۵۴'), '54');
      expect(_typed(gfrCreatinineInputFormatters, '١٫٥'), '1.5');
      expect(_typed(gfrCreatinineInputFormatters, '1,5'), '1.5');
      expect(_typed(gfrDecimalInputFormatters, '٧٠,٥'), '70.5');
      // Pasted: 1.2 or 1200, nobody can tell.
      expect(_typed(gfrCreatinineInputFormatters, '1,200'), '');
      expect(_typed(gfrDecimalInputFormatters, 'abc'), '');
    },
  );

  test('typed key by key, "1,5" is 1.5 and not 15', () {
    for (final keys in ['1,5', '1.5', '١٫٥', '١,٥']) {
      var value = TextEditingValue.empty;
      for (final key in keys.split('')) {
        final next = TextEditingValue(
          text: value.text + key,
          selection: TextSelection.collapsed(offset: value.text.length + 1),
        );
        value = gfrCreatinineInputFormatters.fold(
          next,
          (current, formatter) => formatter.formatEditUpdate(value, current),
        );
      }
      expect(value.text, '1.5', reason: keys);
      expect(value.selection.extentOffset, 3, reason: keys);
    }
  });

  test('each number has limits, in the unit it was typed in', () {
    String tr(String key) => key;
    const umol = GfrCalculatorCubit.creatinineUmolPerMgDl;

    expect(GfrInput.age.problem('', tr), AppStrings.pleaseEnterAge);
    expect(GfrInput.age.problem('17', tr), AppStrings.gfrAdultsOnly);
    expect(GfrInput.age.problem('121', tr), AppStrings.gfrAdultsOnly);
    expect(GfrInput.age.problem('18', tr), isNull);
    expect(GfrInput.age.problem('120', tr), isNull);

    expect(
      GfrInput.creatinine.problem('0', tr),
      'Enter a number from 0.1 to 40.',
    );
    expect(
      GfrInput.creatinine.problem('130', tr),
      'Enter a number from 0.1 to 40.',
    );
    expect(GfrInput.creatinine.problem('130', tr, perUnit: umol), isNull);
    expect(GfrInput.creatinine.problem('3536', tr, perUnit: umol), isNull);
    expect(
      GfrInput.creatinine.problem('5', tr, perUnit: umol),
      'Enter a number from 8.84 to 3536.',
    );
    expect(
      GfrInput.height.problem('1.7', tr),
      'Enter a number from 30 to 250.',
    );
  });

  test(
    'the category colors are readable on the card and on their own tint',
    () {
      double contrast(Color a, Color b) {
        final x = a.computeLuminance() + 0.05, y = b.computeLuminance() + 0.05;
        return x > y ? x / y : y / x;
      }

      for (final dark in [false, true]) {
        final theme = GfrCalculatorTheme(dark);
        for (final egfr in [95.0, 50.0, 20.0]) {
          final color = gfrCkdStageColor(egfr, dark: dark);
          final tint = Color.alphaBlend(
            color.withValues(alpha: 0.12),
            theme.surfaceBg,
          );
          for (final behind in [theme.cardBg, theme.surfaceBg, tint]) {
            expect(
              contrast(color, behind),
              greaterThanOrEqualTo(4.5),
              reason: 'eGFR $egfr, dark: $dark',
            );
          }
        }
      }
    },
  );

  test('an "Infinity" saved by an older version shows as a dash', () {
    expect(gfrHistoryResultText('Infinity'), '—');
    expect(gfrHistoryResultText(null), '—');
    expect(gfrHistoryResultText('62.4'), '62.4');
    final nkf = encodeNkfHistoryResult(const [
      NkfEgfrResultLine(labelKey: AppStrings.ckdEpiCreatinine2021, egfr: 62.4),
    ]);
    expect(gfrHistoryResultText(nkf), nkf);
  });

  test('every new text is in both translation files', () {
    for (final language in ['en', 'ar']) {
      final texts =
          jsonDecode(
                File('assets/translations/$language.json').readAsStringSync(),
              )
              as Map<String, dynamic>;
      for (final key in const [
        AppStrings.gfrCategory,
        AppStrings.gfrSource,
        AppStrings.gfrAdultsOnly,
        AppStrings.gfrValueRange,
      ]) {
        expect(texts[key], isNotNull, reason: '$language: $key');
      }
      expect(
        texts[AppStrings.gfrValueRange],
        allOf(contains('{min}'), contains('{max}')),
      );
    }
  });

  testWidgets('phone: Arabic digits give the result, with a category that does '
      'not say CKD, and its source', (tester) async {
    final cubit = await _pumpPhone(tester);
    // Off until both boxes are filled, and it names them.
    expect(find.textContaining('Still needed'), findsOneWidget);
    await tester.tap(find.text(AppStrings.calculate));
    await tester.pumpAndSettle();
    expect(cubit.gfrHistory, isEmpty);
    await _calculate(tester, ['٠٫٩', '٣٠']);

    final expected = GfrEquationFormulas.ckdEpiCreatinine2021(
      isFemale: false,
      age: 30,
      scr: 0.9,
    );
    expect(cubit.gfrHistory, hasLength(1));
    expect(cubit.gfrHistory.single.age, '30');
    expect(find.byType(Dialog), findsOneWidget);
    // A whole number, as on the website.
    expect(find.text(expected.toStringAsFixed(0)), findsWidgets);
    expect(find.text('${AppStrings.gfrCategory} G1'), findsWidgets);
    expect(find.textContaining('CKD G'), findsNothing);
    expect(find.textContaining('N Engl J Med 2021'), findsOneWidget);
  });

  testWidgets('phone: a child or a zero creatinine gives a message under the '
      'box and no result', (tester) async {
    final cubit = await _pumpPhone(tester);
    await tester.tap(find.text('MDRD (2006)'));
    await tester.pumpAndSettle();
    final box = find.byKey(const ValueKey('gfr-age'));
    double lineTop() => tester
        .getTopLeft(find.descendant(of: box, matching: find.byType(EditableText)))
        .dy - tester.getTopLeft(box).dy;
    final before = lineTop();
    await _calculate(tester, ['6', '0']);
    // The message goes under the box and does not squeeze it.
    expect(lineTop(), before);

    expect(find.text(AppStrings.gfrAdultsOnly), findsOneWidget);
    expect(find.text('Enter a number from 0.1 to 40.'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(cubit.gfrHistory, isEmpty);

    await _calculate(tester, ['60', '1,5']);
    expect(find.byType(Dialog), findsOneWidget);
    expect(cubit.gfrHistory.single.creatinine, '1.5');
    expect(find.textContaining('Infinity'), findsNothing);
  });

  testWidgets('phone: Calculate waits for exactly the boxes on the screen, in '
      'every equation', (tester) async {
    final cubit = await _pumpPhone(tester);
    final modes = <(String, void Function(), List<String>)>[
      (
        'NKF creatinine',
        () => cubit.changeNkfBiomarkerMode(
          GfrCalculatorCubit.nkfBiomarkerCreatinine,
        ),
        ['Creatinine', 'Age'],
      ),
      (
        'NKF cystatin C',
        () => cubit.changeNkfBiomarkerMode(
          GfrCalculatorCubit.nkfBiomarkerCystatin,
        ),
        ['Cystatin C', 'Age'],
      ),
      (
        'NKF both',
        () =>
            cubit.changeNkfBiomarkerMode(GfrCalculatorCubit.nkfBiomarkerBoth),
        ['Creatinine', 'Cystatin C', 'Age'],
      ),
      (
        'Sobh',
        () => cubit.changeEquationTypeValue('Sobh Equation'),
        ['Creatinine', 'Height', 'Weight', 'Age'],
      ),
      (
        'MDRD',
        () => cubit.changeEquationTypeValue('MDRD'),
        ['Creatinine', 'Age'],
      ),
    ];
    NLPrimaryButton button() => tester.widget<NLPrimaryButton>(
      find.byKey(const ValueKey('gfr-calculate')),
    );
    cubit.changeGenderValue('Male');
    for (final (name, choose, needed) in modes) {
      choose();
      await tester.pumpAndSettle();
      final boxes = find.byType(TextFormField);
      expect(boxes, findsNWidgets(needed.length), reason: name);
      for (var i = 0; i < needed.length; i++) {
        await tester.enterText(boxes.at(i), '');
      }
      await tester.pump();
      final line = tester
          .widget<Text>(find.textContaining('Still needed'))
          .data!;
      for (final label in needed) {
        expect(line, contains(label), reason: name);
      }
      expect(line.split(', '), hasLength(needed.length), reason: name);
      expect(button().enabled, isFalse, reason: name);

      for (var i = 0; i < needed.length; i++) {
        await tester.enterText(boxes.at(i), '60');
      }
      await tester.pump();
      expect(find.textContaining('Still needed'), findsNothing, reason: name);
      expect(button().enabled, isTrue, reason: name);
    }
  });

  testWidgets('phone: an old "Infinity" in the history has no category', (
    tester,
  ) async {
    final cubit = await _pumpPhone(tester);
    cubit.gfrHistory = [
      const GFRCalculatorHistoryModelResponse(
        age: '50',
        creatinine: '0',
        gender: 'Male',
        result: 'Infinity',
        date: '2026-01-01 10:00:00',
        equationType: 'MDRD',
      ),
    ];
    cubit.changeGenderValue('Male');
    await tester.pumpAndSettle();

    expect(find.textContaining('—'), findsWidgets);
    expect(find.textContaining('Infinity'), findsNothing);
    expect(find.textContaining('${AppStrings.gfrCategory} G'), findsNothing);
  });
}
