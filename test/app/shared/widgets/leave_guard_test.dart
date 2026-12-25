import 'package:egy_akin/app/shared/widgets/leave_guard.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> open(
    WidgetTester tester, {
    required bool unsaved,
    bool Function()? onBack,
  }) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => LeaveGuard(
                    unsaved: unsaved,
                    message: 'It is lost.',
                    onBack: onBack,
                    child: const Scaffold(body: Text('page')),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  testWidgets('nothing typed: back leaves at once', (tester) async {
    await open(tester, unsaved: false);
    await back(tester);
    expect(find.text('page'), findsNothing);
  });

  testWidgets('typed work: stay keeps the page, leave closes it', (
    tester,
  ) async {
    await open(tester, unsaved: true);
    await back(tester);
    expect(find.text('It is lost.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nl-question-no')));
    await tester.pumpAndSettle();
    expect(find.text('page'), findsOneWidget);

    await back(tester);
    await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
    await tester.pumpAndSettle();
    expect(find.text('page'), findsNothing);
  });

  testWidgets('a page with steps goes one step back first', (tester) async {
    var steps = 1;
    await open(tester, unsaved: true, onBack: () => steps-- > 0);
    await back(tester);
    expect(find.byKey(const ValueKey('nl-question')), findsNothing);
    expect(find.text('page'), findsOneWidget);
    await back(tester);
    expect(find.byKey(const ValueKey('nl-question')), findsOneWidget);
  });
}
