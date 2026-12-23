import 'package:egy_akin/app/shared/widgets/failed_part.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _words = 'Something went wrong.';

void main() {
  /// Runs [body] with the app's release setting for parts that fail.
  Future<void> withFailedPart(Future<void> Function() body) async {
    final before = ErrorWidget.builder;
    ErrorWidget.builder = (_) => const FailedPart();
    try {
      await body();
    } finally {
      ErrorWidget.builder = before;
    }
  }

  Widget broken() => Builder(builder: (_) => throw StateError('broken'));

  testWidgets('a card that fails says so, the rest of the page stays', (
    tester,
  ) async {
    await withFailedPart(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: [const Text('above'), broken(), const Text('below')],
            ),
          ),
        ),
      );
    });
    expect(tester.takeException(), isA<StateError>());
    expect(find.text(_words), findsOneWidget);
    expect(find.text('Go back'), findsNothing);
    expect(find.text('below').hitTestable(), findsOneWidget);
    expect(tester.getSize(find.byType(FailedPart)).height, lessThan(120));
  });

  testWidgets('a page that fails can be left', (tester) async {
    await withFailedPart(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute<void>(builder: (_) => broken())),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    });
    expect(tester.takeException(), isA<StateError>());
    expect(
      tester.getSize(find.byType(FailedPart)),
      tester.view.physicalSize / tester.view.devicePixelRatio,
    );
    await tester.tap(find.text('Go back'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('needs nothing above it and fits anywhere', (tester) async {
    for (final place in <Widget Function(Widget)>[
      (w) => w,
      (w) => Center(child: SizedBox(width: 12, height: 8, child: w)),
      (w) => Center(child: SizedBox.shrink(child: w)),
      (w) => Center(child: UnconstrainedBox(child: w)),
      (w) => Center(child: IntrinsicHeight(child: w)),
      (w) => Column(
        textDirection: TextDirection.ltr,
        children: [Expanded(child: w)],
      ),
    ]) {
      await tester.pumpWidget(place(const FailedPart()));
      expect(tester.takeException(), isNull);
    }
  });
}
