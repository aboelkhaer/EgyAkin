import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: NewLookTheme(
          child: Scaffold(
            body: Builder(
              builder: (page) => TextButton(
                onPressed: () => showNLSheet<void>(
                  page,
                  builder: (_) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Add medicine'),
                      Builder(
                        builder: (field) => TextButton(
                          onPressed: () => showNLSheet<void>(
                            field,
                            anchored: true,
                            builder: (_) => const Text('mg'),
                          ),
                          child: const Text('Unit'),
                        ),
                      ),
                    ],
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('phones keep the bottom sheet', (tester) async {
    await pump(tester, const Size(400, 800));
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byKey(const ValueKey('nl-window')), findsNothing);
  });

  testWidgets('desktop: a window with a close button', (tester) async {
    await pump(tester, const Size(1300, 900));
    expect(find.byType(BottomSheet), findsNothing);
    final window = tester.getRect(find.byKey(const ValueKey('nl-window')));
    expect(window.center.dx, 650);
    expect(window.width, 560);
    await tester.tap(find.byKey(const ValueKey('nl-window-close')));
    await tester.pumpAndSettle();
    expect(find.text('Add medicine'), findsNothing);
  });

  for (final rtl in [false, true]) {
    testWidgets('desktop: long titles and scrolled text stay clear of the '
        'close button, rtl: $rtl', (tester) async {
      tester.view.physicalSize = const Size(1300, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          builder: (_, child) => Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: child!,
          ),
          home: NewLookTheme(
            child: Scaffold(
              body: Builder(
                builder: (page) => TextButton(
                  onPressed: () => showNLSheet<void>(
                    page,
                    builder: (_) => SingleChildScrollView(
                      child: Column(
                        children: [
                          Text('Outcomes of kidney disease ' * 6),
                          const SizedBox(height: 1500),
                        ],
                      ),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final close = tester.getRect(
        find.byKey(const ValueKey('nl-window-close')),
      );
      // Everything the sheet draws is inside this view, scrolled or not.
      final view = tester.getRect(find.byType(SingleChildScrollView));
      expect(view.top, greaterThanOrEqualTo(close.bottom));
      expect(
        tester.getRect(find.textContaining('Outcomes')).top,
        greaterThanOrEqualTo(close.bottom),
      );
    });
  }

  testWidgets('desktop: a choice opens under its field', (tester) async {
    await pump(tester, const Size(1300, 900));
    final field = tester.getRect(find.byType(TextButton).last);
    await tester.tap(find.text('Unit'));
    await tester.pumpAndSettle();
    final list = tester.getRect(find.byKey(const ValueKey('nl-dropdown')));
    expect(list.top, closeTo(field.bottom + 4, 0.1));
    expect(list.left, closeTo(field.left, 0.1));
  });

  for (final (name, size) in const [
    ('phone', Size(400, 800)),
    ('desktop', Size(1300, 900)),
  ]) {
    testWidgets('$name: Escape and a tap outside close the top one only', (
      tester,
    ) async {
      await pump(tester, size);
      Future<void> openUnits() async {
        await tester.tap(find.text('Unit'));
        await tester.pumpAndSettle();
        expect(find.text('mg'), findsOneWidget);
      }

      await openUnits();
      // The focus left the sheet, as after a click on a blank part.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('mg'), findsNothing);
      expect(find.text('Add medicine'), findsOneWidget);

      await openUnits();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('mg'), findsNothing);
      expect(find.text('Add medicine'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Add medicine'), findsNothing);
    });
  }
}
