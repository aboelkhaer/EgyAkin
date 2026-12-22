import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, double width, Widget child) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: NewLookTheme(child: child)));
  await tester.pumpAndSettle();
}

NLPageScaffold _page() => NLPageScaffold(
  title: 'My registries',
  desktopMaxWidth: ContentWidth.dashboard,
  actions: [
    TextButton(
      key: const ValueKey('action'),
      onPressed: () {},
      child: const Text('Export'),
    ),
  ],
  child: const SizedBox(
    key: ValueKey('content'),
    width: double.infinity,
    height: 200,
  ),
);

void main() {
  testWidgets('desktop: back sits in the page header beside the title and '
      'actions; the content uses the page', (tester) async {
    await _pump(tester, 1600, _page());
    final back = find.byKey(const ValueKey('nl-page-back'));
    expect(back, findsOneWidget);
    expect(
      find.descendant(of: back, matching: find.byType(OutlinedButton)),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('action')), findsOneWidget);
    final backRect = tester.getRect(back);
    final title = tester.getRect(find.text('My registries'));
    final content = tester.getRect(find.byKey(const ValueKey('content')));
    // One row: back, then the title.
    expect((backRect.center.dy - title.center.dy).abs(), lessThan(8));
    expect(title.left, greaterThan(backRect.right));
    // The content starts under the header, at the page gutter, and is as
    // wide as the page allows (1600 - 2 × 40), capped at the dashboard.
    expect(content.left, NLDesktopPageHeader.gutter);
    expect(content.width, ContentWidth.dashboard);
    expect(backRect.left, NLDesktopPageHeader.gutter);
  });

  testWidgets('phone: the bar with back stays; no desktop actions', (
    tester,
  ) async {
    await _pump(tester, 390, _page());
    final back = find.byKey(const ValueKey('nl-page-back'));
    expect(
      find.descendant(of: back, matching: find.byType(OutlinedButton)),
      findsNothing,
    );
    expect(tester.widget(back), isA<IconButton>());
    expect(find.byKey(const ValueKey('action')), findsNothing);
    final content = tester.getRect(find.byKey(const ValueKey('content')));
    expect(content.width, 390 - 40);
  });

  testWidgets('desktop: a narrow page keeps its width from the start edge', (
    tester,
  ) async {
    await _pump(
      tester,
      1600,
      const NLPageScaffold(
        title: 'Notifications',
        maxWidth: 640,
        child: SizedBox(
          key: ValueKey('content'),
          width: double.infinity,
          height: 50,
        ),
      ),
    );
    final content = tester.getRect(find.byKey(const ValueKey('content')));
    expect(content.width, 640);
    expect(content.left, NLDesktopPageHeader.gutter);
  });

  testWidgets('a back callback replaces pop', (tester) async {
    var backs = 0;
    await _pump(
      tester,
      1600,
      NLPageScaffold(
        title: 'Case submitted',
        onBack: () => backs++,
        child: const SizedBox(),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('nl-page-back')));
    expect(backs, 1);
  });

  group('NLCardGrid', () {
    Future<List<double>> widths(WidgetTester tester, double width) async {
      await _pump(
        tester,
        1600,
        Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: NLCardGrid(
                children: [
                  for (var i = 0; i < 4; i++)
                    SizedBox(key: ValueKey('card-$i'), height: 40),
                ],
              ),
            ),
          ),
        ),
      );
      return [
        for (var i = 0; i < 4; i++)
          tester.getRect(find.byKey(ValueKey('card-$i'))).width,
      ];
    }

    testWidgets('three columns on a wide page', (tester) async {
      final w = await widths(tester, 1200);
      expect(w.first, closeTo((1200 - 2 * 16) / 3, 0.01));
      final first = tester.getRect(find.byKey(const ValueKey('card-0')));
      final third = tester.getRect(find.byKey(const ValueKey('card-2')));
      final fourth = tester.getRect(find.byKey(const ValueKey('card-3')));
      expect(third.top, first.top);
      expect(fourth.top, greaterThan(first.top));
    });

    testWidgets('one column when narrow', (tester) async {
      final w = await widths(tester, 500);
      expect(w, everyElement(500));
    });
  });
}
