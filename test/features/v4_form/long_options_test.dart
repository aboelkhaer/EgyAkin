import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/domain/form_status.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/v4_question_field.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(390, 1200);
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
        builder: (_, __) => MaterialApp(
          home: NewLookTheme(
            child: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: child,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

FormQuestion _q(Map<String, Object?> raw) =>
    FormQuestion.fromJson({'id': 501, 'question': 'Gestational age', ...raw})!;

final _many = [for (var i = 1; i <= 12; i++) 'Option $i'];

void main() {
  testWidgets('short select list stays as pills', (tester) async {
    await _pump(
      tester,
      V4QuestionField(
        question: _q({
          'type': 'select',
          'values': ['A', 'B', 'C']
        }),
        answer: null,
        status: QuestionStatus.answered,
        onChanged: (_) {},
      ),
    );
    expect(find.byKey(const ValueKey('option-501-A')), findsOneWidget);
    expect(find.byKey(const ValueKey('option-picker-501')), findsNothing);
  });

  testWidgets('long select list is a searchable picker', (tester) async {
    FormAnswer? last;
    await _pump(
      tester,
      V4QuestionField(
        question: _q({'type': 'select', 'values': _many}),
        answer: null,
        status: QuestionStatus.answered,
        onChanged: (a) => last = a,
      ),
    );
    expect(find.byKey(const ValueKey('option-501-Option 3')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('option-picker-501')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('picker-search-501')),
      'option 12',
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('picker-option-501-Option 3')),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('picker-option-501-Option 12')));
    await tester.pumpAndSettle();
    expect(last!.value, 'Option 12');
    expect(find.byKey(const ValueKey('picker-search-501')), findsNothing);
  });

  testWidgets('long multiple list keeps every pick and shows chips', (
    tester,
  ) async {
    FormAnswer? answer;
    await _pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => V4QuestionField(
          question: _q({'type': 'multiple', 'values': _many}),
          answer: answer,
          status: QuestionStatus.answered,
          onChanged: (a) => setState(() => answer = a),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('option-picker-501')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('picker-option-501-Option 2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('picker-option-501-Option 9')));
    await tester.pumpAndSettle();
    expect(answer!.value, ['Option 2', 'Option 9']);
    await tester.tap(find.byKey(const ValueKey('picker-done-501')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('option-501-Option 2')), findsOneWidget);
    expect(find.byKey(const ValueKey('option-501-Option 9')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('option-501-Option 2')));
    await tester.pumpAndSettle();
    expect(answer!.value, ['Option 9']);
  });
}
