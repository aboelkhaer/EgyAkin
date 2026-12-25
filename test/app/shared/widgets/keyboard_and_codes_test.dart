import 'package:egy_akin/app/shared/widgets/keyboard_focus_ring.dart';
import 'package:egy_akin/app/shared/widgets/page_arrows.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/reset_password/presentation/widgets/otp_row.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('code boxes', () {
    Future<(List<String>, List<String>)> open(WidgetTester tester) async {
      final digits = ['', '', '', ''];
      final done = <String>[];
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            home: Scaffold(
              body: OTPRow(
                formKey: GlobalKey<FormState>(),
                newLook: true,
                firstOTPOnChanged: (v) => digits[0] = v,
                secondOTPOnChanged: (v) => digits[1] = v,
                thirdOTPOnChanged: (v) => digits[2] = v,
                fourthOTPOnChanged: (v) => digits[3] = v,
                firstOTPValidator: (_) => null,
                secondOTPValidator: (_) => null,
                thirdOTPValidator: (_) => null,
                fourthOTPValidator: (_) => null,
                onDone: () => done.add(digits.join()),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      return (digits, done);
    }

    for (final (name, typed) in const [
      ('a pasted code', '4071'),
      ('a pasted code with a space', '40 71'),
      ('a code in Arabic digits', '٤٠٧١'),
    ]) {
      testWidgets('$name fills the four boxes and goes on once', (
        tester,
      ) async {
        final (digits, done) = await open(tester);
        await tester.enterText(find.byType(EditableText).first, typed);
        await tester.pump();
        await tester.pump();
        expect(digits, ['4', '0', '7', '1']);
        expect(done, ['4071']);
      });
    }

    testWidgets('the last digit goes on only when all four are in', (
      tester,
    ) async {
      final (_, done) = await open(tester);
      await tester.enterText(find.byType(EditableText).last, '1');
      await tester.pump();
      await tester.pump();
      expect(done, isEmpty);
    });
  });

  group('arrows of pictures', () {
    Future<PageController> open(WidgetTester tester, TextDirection side) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final pages = PageController();
      addTearDown(pages.dispose);
      await tester.pumpWidget(
        BlocProvider<LocalizationBloc>(
          create: (_) => LocalizationBloc(),
          child: MaterialApp(
            home: Directionality(
              textDirection: side,
              child: Scaffold(
                body: Stack(
                  children: [
                    PageView(
                      controller: pages,
                      children: const [Text('one'), Text('two')],
                    ),
                    Positioned.fill(
                      child: PageArrows(controller: pages, count: 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return pages;
    }

    for (final side in TextDirection.values) {
      testWidgets('next and previous, ${side.name}', (tester) async {
        final pages = await open(tester, side);
        final next = find.byKey(const ValueKey('page-next'));
        final previous = find.byKey(const ValueKey('page-previous'));
        expect(previous, findsNothing);
        final right = tester.getCenter(next).dx > 600;
        expect(right, side == TextDirection.ltr);
        await tester.tap(next);
        await tester.pumpAndSettle();
        expect(pages.page, 1);
        expect(next, findsNothing);
        await tester.tap(previous);
        await tester.pumpAndSettle();
        expect(pages.page, 0);
      });
    }
  });

  testWidgets('the ring shows for the keyboard and goes with the mouse', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (_, child) => KeyboardFocusRing(child: child!),
        home: Scaffold(
          body: Center(
            child: TextButton(onPressed: () {}, child: const Text('Save')),
          ),
        ),
      ),
    );
    final ring = find.byKey(const ValueKey('keyboard-focus-ring'));
    expect(ring, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(ring, findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(ring, findsNothing);
  });
}
