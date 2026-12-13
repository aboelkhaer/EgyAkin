import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _open(WidgetTester tester, {required bool desktop}) async {
  tester.view.physicalSize = const Size(1300, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DesktopShellScope(
      active: desktop,
      child: BlocProvider<ThemeBloc>(
        create: (_) => ThemeBloc(),
        child: MediaQuery(
          // Narrow window for the phone case.
          data: MediaQueryData(size: Size(desktop ? 1300 : 400, 900)),
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => showCustomBottomSheet(
                    context: context,
                    builder: (_) => const Text('sheet body'),
                  ),
                  child: const Text('open'),
                ),
              ),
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
  testWidgets('desktop opens a side panel at the end edge', (tester) async {
    await _open(tester, desktop: true);
    expect(find.text('sheet body'), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    final rect = tester.getRect(
      find.ancestor(of: find.text('sheet body'), matching: find.byType(Material)).first,
    );
    expect(rect.left, greaterThan(800));
    expect(rect.height, 900);
  });
}
