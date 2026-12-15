import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/desktop_harness.dart';

void main() {
  final openers = <String, void Function(BuildContext)>{
    'dialog': (context) => showAppDialog<void>(
      context: context,
      builder: (_) => const Text('body'),
    ),
    'side panel': (context) => showAppSidePanel<void>(
      context: context,
      builder: (_) => const Text('body'),
    ),
    'sheet': (context) => showAppSheet<void>(
      context: context,
      builder: (_) => const Text('body'),
    ),
  };

  openers.forEach((name, open) {
    testWidgets('Esc closes the desktop $name', (tester) async {
      await pumpDesktop(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => open(context),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('body'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('body'), findsNothing);
    }, variant: desktopWidths);
  });
}
