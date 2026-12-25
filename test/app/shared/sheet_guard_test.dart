import 'package:egy_akin/app/shared/widgets/sheet_guard.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

/// A sheet with one text field, opened by a button.
Future<void> _open(WidgetTester tester, {TextInputAction? action}) async {
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
      ],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showGuardedBottomSheet<void>(
                context: context,
                builder: (_) => SizedBox(
                  height: 300,
                  child: TextField(textInputAction: action),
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

Future<void> _pressOutside(WidgetTester tester) async {
  await tester.tapAt(const Offset(400, 20));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('typed words are asked about before a sheet closes', (
    tester,
  ) async {
    await _open(tester);
    await tester.enterText(find.byType(TextField), 'urine output is low');
    await tester.pumpAndSettle();

    await _pressOutside(tester);
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('urine output is low'), findsOneWidget);

    await tester.drag(find.byType(TextField), const Offset(0, 500));
    await tester.pumpAndSettle();
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('nothing typed, or only a search, closes at once', (
    tester,
  ) async {
    await _open(tester);
    await _pressOutside(tester);
    expect(find.byType(TextField), findsNothing);

    await _open(tester, action: TextInputAction.search);
    await tester.enterText(find.byType(TextField), 'creatinine');
    await _pressOutside(tester);
    expect(find.byType(TextField), findsNothing);
  });
}
