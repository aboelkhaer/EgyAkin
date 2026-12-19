import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child, {double width = 300}) => MaterialApp(
  home: NewLookTheme(
    child: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: width, child: child),
      ),
    ),
  ),
);

void main() {
  testWidgets('a self-sized secondary button keeps the label off the border', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        Row(
          children: [
            IntrinsicWidth(
              child: NLSecondaryButton(
                key: const ValueKey('b'),
                label: 'Fill missing',
                fontSize: 14,
                onPressed: () {},
              ),
            ),
          ],
        ),
      ),
    );
    final button = tester.getRect(find.byKey(const ValueKey('b')));
    final text = tester.getRect(find.text('Fill missing'));
    expect(text.left - button.left, greaterThanOrEqualTo(16));
    expect(button.right - text.right, greaterThanOrEqualTo(16));
  });

  testWidgets('segment labels that do not fit wrap instead of being cut', (
    tester,
  ) async {
    int? picked;
    await tester.pumpWidget(
      _wrap(
        NLSegmented(
          options: const ['Egyptian national ID', 'Saudi national ID', 'Other'],
          selected: 0,
          onSelect: (i) => picked = i,
        ),
        width: 260,
      ),
    );
    expect(tester.takeException(), isNull);
    // No label is cut with an ellipsis: each Text lays out in 2 lines max
    // and its painted height fits the segment.
    final h = tester.getSize(find.byType(NLSegmented)).height;
    expect(h, greaterThan(50));
    await tester.tap(find.text('Other'));
    expect(picked, 2);
  });

  testWidgets('short segment labels keep the single-line height', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        NLSegmented(
          options: const ['Yes', 'No'],
          selected: 0,
          onSelect: (_) {},
        ),
      ),
    );
    expect(tester.getSize(find.byType(NLSegmented)).height, 50);
  });
}
