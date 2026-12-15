import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/desktop_harness.dart';

void main() {
  testWidgets('messages show as a toast at the bottom start on desktop', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                customSnackBar(context: context, message: 'Patient saved'),
            child: const Text('save'),
          ),
        ),
      ),
    );
    // customSnackBar drops repeats within 2 real seconds.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 2100)),
    );
    await tester.tap(find.text('save'));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing);
    final toast = tester.getRect(
      find.ancestor(
        of: find.text('Patient saved'),
        matching: find.byType(Material),
      ).first,
    );
    expect(toast.left, 24);
    expect(toast.bottom, 1000 - 24);
    expect(toast.width, inInclusiveRange(360, 480));

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Patient saved'), findsNothing);
  }, variant: desktopWidths);
}
