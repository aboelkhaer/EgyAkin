import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _open(WidgetTester tester, {required bool desktop}) async {
  final size = Size(desktop ? 1300 : 400, 900);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DesktopShellScope(
      active: desktop,
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showAppSheet<void>(
                context: context,
                desktopWidth: 420,
                isScrollControlled: true,
                builder: (_) => const SizedBox(
                  height: 200,
                  child: Center(child: Text('sheet body')),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('desktop opens the sheet content centred', (tester) async {
    await _open(tester, desktop: true);
    expect(find.byType(BottomSheet), findsNothing);
    final rect = tester.getRect(
      find.ancestor(of: find.text('sheet body'), matching: find.byType(SizedBox)).first,
    );
    expect(rect.width, 420);
    expect(rect.center.dx, closeTo(650, 1));
    expect(rect.center.dy, closeTo(450, 1));
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.text('sheet body'), findsNothing);
  });

  testWidgets('phone still opens a bottom sheet', (tester) async {
    await _open(tester, desktop: false);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('sheet body'), findsOneWidget);
  });
}
