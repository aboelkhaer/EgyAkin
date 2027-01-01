import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/domain/form_status.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/v4_question_field.dart';
import 'package:flutter_test/flutter_test.dart';

/// Keeps the answer like the form does, so each edit builds on the last.
class _Host extends StatefulWidget {
  const _Host(this.question, this.initial, this.log);

  final FormQuestion question;
  final FormAnswer? initial;
  final List<FormAnswer?> log;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late FormAnswer? _answer = widget.initial;

  @override
  Widget build(BuildContext context) => V4QuestionField(
    question: widget.question,
    answer: _answer,
    status: QuestionStatus.answered,
    onChanged: (a) {
      widget.log.add(a);
      setState(() => _answer = a);
    },
  );
}

Future<List<FormAnswer?>> _pump(
  WidgetTester tester, {
  required String type,
  required List<String> values,
  required FormAnswer answer,
}) async {
  tester.view.physicalSize = const Size(390, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final log = <FormAnswer?>[];
  final question = FormQuestion.fromJson({
    'id': 1,
    'question': 'Cause',
    'type': type,
    'values': values,
  })!;
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          home: NewLookTheme(
            child: Scaffold(
              body: SingleChildScrollView(child: _Host(question, answer, log)),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return log;
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
}

final _many = [for (var i = 1; i <= 12; i++) 'Option $i'];

void main() {
  group('a stored value that is not in the list', () {
    testWidgets('select shows it until another is picked', (tester) async {
      final log = await _pump(
        tester,
        type: 'select',
        values: ['A', 'B'],
        answer: const FormAnswer(value: 'Old'),
      );
      expect(find.byKey(const ValueKey('option-1-Old')), findsOneWidget);
      await _tap(tester, 'option-1-A');
      expect(log.last?.value, 'A');
      expect(find.byKey(const ValueKey('option-1-Old')), findsNothing);
    });

    testWidgets('multiple keeps it when others are toggled', (tester) async {
      final log = await _pump(
        tester,
        type: 'multiple',
        values: ['A', 'B'],
        answer: const FormAnswer(value: ['Old', 'B']),
      );
      await _tap(tester, 'option-1-A');
      expect(log.last?.value, ['A', 'B', 'Old']);
      await _tap(tester, 'option-1-B');
      expect(log.last?.value, ['A', 'Old']);
      // Only the doctor takes it off.
      await _tap(tester, 'option-1-Old');
      expect(log.last?.value, ['A']);
    });

    testWidgets('long lists: shown in the field, kept by the sheet', (
      tester,
    ) async {
      await _pump(
        tester,
        type: 'select',
        values: _many,
        answer: const FormAnswer(value: 'Old'),
      );
      expect(find.text('Old'), findsOneWidget);

      final log = await _pump(
        tester,
        type: 'multiple',
        values: _many,
        answer: const FormAnswer(value: ['Old']),
      );
      expect(find.byKey(const ValueKey('option-1-Old')), findsOneWidget);
      await _tap(tester, 'option-picker-1');
      final option = find.byKey(const ValueKey('picker-option-1-Option 2'));
      await tester.ensureVisible(option);
      await tester.pumpAndSettle();
      await _tap(tester, 'picker-option-1-Option 2');
      expect(log.last?.value, ['Option 2', 'Old']);
    });
  });

  group('the "Other" text', () {
    testWidgets('goes when Others is taken off, and can be cleared', (
      tester,
    ) async {
      final log = await _pump(
        tester,
        type: 'select',
        values: ['A', 'Others'],
        answer: const FormAnswer(value: 'Others', other: 'Snake bite'),
      );
      final field = find.byKey(const ValueKey('other-text-1'));
      await tester.enterText(field, 'Scorpion');
      expect(log.last?.other, 'Scorpion');
      await tester.enterText(field, '');
      expect(log.last?.value, 'Others');
      expect(log.last?.other, isNull);
      await tester.enterText(field, 'Scorpion');
      await tester.pumpAndSettle();
      await _tap(tester, 'option-1-A');
      expect(log.last?.value, 'A');
      expect(log.last?.other, isNull);
    });

    testWidgets('multiple keeps it only while Others is picked', (
      tester,
    ) async {
      final log = await _pump(
        tester,
        type: 'multiple',
        values: ['A', 'B', 'Others'],
        answer: const FormAnswer(value: ['A', 'Others'], other: 'Snake bite'),
      );
      await _tap(tester, 'option-1-B');
      expect(log.last?.other, 'Snake bite');
      await _tap(tester, 'option-1-Others');
      expect(log.last?.value, ['A', 'B']);
      expect(log.last?.other, isNull);
    });

    test('a save of a choice always says it, null included', () {
      FormQuestion q(String type) =>
          FormQuestion.fromJson({'id': 1, 'question': 'Q', 'type': type})!;
      expect(
        FormAnswer.saveBody(q('select'), const FormAnswer(value: 'A')),
        {'value': 'A', 'other': null},
      );
      expect(
        FormAnswer.saveBody(
          q('multiple'),
          const FormAnswer(value: ['Others'], other: 'x'),
        ),
        {
          'value': ['Others'],
          'other': 'x',
        },
      );
      expect(
        FormAnswer.saveBody(q('select'), const FormAnswer(state: 'unknown')),
        {'state': 'unknown', 'other': null},
      );
      expect(
        FormAnswer.saveBody(q('string'), const FormAnswer(value: 'A')),
        {'value': 'A'},
      );
      expect(FormAnswer.saveBody(q('select'), null), {'value': null});
    });
  });
}
