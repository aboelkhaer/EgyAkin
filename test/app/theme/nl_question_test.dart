import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _yes = ValueKey('nl-question-yes');
const _no = ValueKey('nl-question-no');

Future<void> _pump(
  WidgetTester tester,
  Future<void> Function(BuildContext context) onPressed,
) => tester.pumpWidget(
  MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => onPressed(context),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets(
    'two quick presses on Delete are one answer, and close one page',
    (tester) async {
      final answers = <bool>[];
      await _pump(tester, (context) async {
        answers.add(
          await askNLQuestion(
            context,
            title: 'Delete the post?',
            yes: 'Delete',
            no: 'Cancel',
            yesIcon: Icons.delete_outline_rounded,
            destructive: true,
          ),
        );
      });
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final at = tester.getCenter(find.byKey(_yes));
      await tester.tapAt(at);
      await tester.tapAt(at);
      await tester.pumpAndSettle();
      expect(answers, [true]);
      expect(find.text('open'), findsOneWidget);
    },
  );

  testWidgets('a second press on the button behind opens no second window', (
    tester,
  ) async {
    final answers = <bool>[];
    late BuildContext page;
    Future<void> ask(BuildContext context) async {
      page = context;
      answers.add(
        await askNLQuestion(
          context,
          title: 'Delete?',
          yes: 'Delete',
          no: 'Cancel',
          yesIcon: Icons.delete_outline_rounded,
        ),
      );
    }

    await _pump(tester, ask);
    await tester.tap(find.text('open'));
    await tester.pump();
    await ask(page);
    expect(answers, [false]);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('nl-question')), findsOneWidget);
    await tester.tap(find.byKey(_no));
    await tester.pumpAndSettle();
    expect(answers, [false, false]);

    // And it can be asked again.
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(_yes));
    await tester.pumpAndSettle();
    expect(answers.last, isTrue);
  });

  testWidgets('the press that opened it does not answer it', (tester) async {
    final answers = <bool>[];
    await _pump(tester, (context) async {
      answers.add(
        await askNLQuestion(
          context,
          title: 'Delete?',
          yes: 'Delete',
          no: 'Cancel',
          yesIcon: Icons.delete_outline_rounded,
          destructive: true,
        ),
      );
    });
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(find.byKey(_yes), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(answers, isEmpty);
    expect(find.byKey(const ValueKey('nl-question')), findsOneWidget);
  });
}
