import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/shared/widgets/app_keys.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/shared/widgets/keyboard_focus_ring.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/theme/new_look/widgets/nl_question.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final _navigator = GlobalKey<NavigatorState>();

Future<BuildContext> _pump(WidgetTester tester, Widget body) async {
  tester.view
    ..physicalSize = const Size(1200, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      navigatorKey: _navigator,
      navigatorObservers: [DesktopShellController.instance.observer],
      builder: (_, child) => KeyboardFocusRing(
        child: AppKeys(navigatorKey: _navigator, child: child!),
      ),
      home: Scaffold(body: body),
    ),
  );
  await tester.pumpAndSettle();
  return tester.element(find.byType(Scaffold));
}

Future<void> _enter(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pumpAndSettle();
}

Finder _field(String key) => find.byKey(ValueKey(key));

bool _focused(WidgetTester tester, String key) => tester
    .state<EditableTextState>(
      find.descendant(of: _field(key), matching: find.byType(EditableText)),
    )
    .widget
    .focusNode
    .hasFocus;

void main() {
  setUp(DesktopShellController.instance.reset);

  testWidgets('Enter goes field by field, then presses the main button', (
    tester,
  ) async {
    var saved = 0;
    var other = 0;
    await _pump(
      tester,
      Column(
        children: [
          AppButton(label: 'New', icon: Icons.add, onPressed: () => other++),
          const TextField(key: ValueKey('one')),
          IconButton(onPressed: () => other++, icon: const Icon(Icons.info)),
          const TextField(key: ValueKey('off'), enabled: false),
          const TextField(key: ValueKey('two')),
          AppButton.secondary(
            label: 'Cancel',
            icon: Icons.close,
            onPressed: () => other++,
          ),
          AppButton(label: 'Save', icon: Icons.check, onPressed: () => saved++),
        ],
      ),
    );
    await tester.tap(_field('one'));
    await _enter(tester);
    expect(_focused(tester, 'two'), isTrue);
    expect(saved, 0);
    await _enter(tester);
    expect(saved, 1);
    expect(other, 0);
  });

  testWidgets('Enter never presses a button that is off or one that deletes', (
    tester,
  ) async {
    var pressed = 0;
    await _pump(
      tester,
      Column(
        children: [
          const TextField(key: ValueKey('one')),
          const AppButton(label: 'Save', icon: Icons.check, onPressed: null),
          const TextField(key: ValueKey('two')),
          AppButton(
            label: 'Delete',
            icon: Icons.delete,
            variant: AppButtonVariant.danger,
            onPressed: () => pressed++,
          ),
        ],
      ),
    );
    await tester.tap(_field('one'));
    await _enter(tester);
    expect(_focused(tester, 'one'), isTrue, reason: 'something is missing');
    await tester.tap(_field('two'));
    await _enter(tester);
    expect(pressed, 0);
  });

  testWidgets('a search, a long text and a form with its own answer', (
    tester,
  ) async {
    var pressed = 0;
    final own = <String>[];
    await _pump(
      tester,
      Column(
        children: [
          const TextField(
            key: ValueKey('search'),
            decoration: InputDecoration(prefixIcon: Icon(Icons.search_rounded)),
          ),
          const TextField(key: ValueKey('long'), maxLines: 3),
          TextField(key: const ValueKey('own'), onSubmitted: own.add),
          AppButton(label: 'Go', icon: Icons.check, onPressed: () => pressed++),
        ],
      ),
    );
    for (final key in ['search', 'long', 'own']) {
      await tester.tap(_field(key));
      await _enter(tester);
    }
    expect(pressed, 0);
    expect(_focused(tester, 'own'), isTrue);
  });

  testWidgets('Enter answers a question; one that deletes needs two', (
    tester,
  ) async {
    final context = await _pump(tester, const SizedBox());
    Future<bool> ask({bool destructive = false}) => askNLQuestion(
      context,
      title: 'Sure?',
      yes: 'Yes',
      yesIcon: Icons.check,
      no: 'No',
      destructive: destructive,
    );

    var answer = ask();
    await tester.pumpAndSettle();
    await _enter(tester);
    expect(find.text('Sure?'), findsNothing);
    expect(await answer, isTrue);

    answer = ask(destructive: true);
    await tester.pumpAndSettle();
    await _enter(tester);
    expect(find.text('Sure?'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('keyboard-focus-ring')),
      findsOneWidget,
      reason: 'the doctor sees which button is next',
    );
    await _enter(tester);
    expect(await answer, isTrue);

    answer = ask();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(await answer, isFalse);
  });

  testWidgets('Escape leaves a window that must be answered', (tester) async {
    final context = await _pump(tester, const SizedBox());
    showAppDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Text('recording'),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('recording'), findsOneWidget);
    _navigator.currentState!.pop();
    await tester.pumpAndSettle();
  });

  testWidgets('Escape in a field closes a window that is a whole page', (
    tester,
  ) async {
    final context = await _pump(tester, const SizedBox());
    showAppDialog<void>(
      context: context,
      builder: (_) => const Scaffold(body: TextField()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('a control that uses the key itself keeps it', (tester) async {
    var pressed = 0;
    await _pump(
      tester,
      Column(
        children: [
          Focus(
            onKeyEvent: (_, _) => KeyEventResult.handled,
            child: const TextField(key: ValueKey('one')),
          ),
          AppButton(label: 'Go', icon: Icons.check, onPressed: () => pressed++),
        ],
      ),
    );
    await tester.tap(_field('one'));
    await _enter(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(pressed, 0);
    expect(_focused(tester, 'one'), isTrue);
  });
}
