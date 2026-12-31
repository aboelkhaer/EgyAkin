import 'package:egy_akin/app/shared/widgets/sheet_guard.dart';
import 'package:egy_akin/app/theme/new_look/widgets/nl_sheet.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/v4_question_field.dart';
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

/// The ways a sheet with a long list opens.
final _openers = <String, void Function(BuildContext, WidgetBuilder)>{
  'guarded': (context, list) =>
      showGuardedBottomSheet<void>(context: context, builder: list),
  'custom': (context, list) =>
      showCustomBottomSheet(context: context, builder: list),
  'new look': (context, list) => showNLSheet<void>(context, builder: list),
};

/// Lists that never ask for the pull themselves.
final _lists = <String, WidgetBuilder>{
  'ListView': (_) => ListView.builder(
    itemCount: 60,
    itemExtent: 50,
    itemBuilder: (_, i) => Text('row $i'),
  ),
  'SingleChildScrollView': (_) => SingleChildScrollView(
    child: Column(
      children: [
        for (var i = 0; i < 60; i++)
          SizedBox(height: 50, child: Text('row $i')),
      ],
    ),
  ),
  'bouncing': (_) => ListView(
    physics: const AlwaysScrollableScrollPhysics(
      parent: BouncingScrollPhysics(),
    ),
    children: [
      for (var i = 0; i < 60; i++) SizedBox(height: 50, child: Text('row $i')),
    ],
  ),
};

Future<void> _openList(
  WidgetTester tester,
  void Function(BuildContext, WidgetBuilder) open,
  WidgetBuilder list,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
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
              onPressed: () => open(context, list),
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

  for (final opener in _openers.entries) {
    for (final list in _lists.entries) {
      testWidgets(
        '${opener.key} sheet, ${list.key}: a pull at the top closes it',
        (tester) async {
          await _openList(tester, opener.value, list.value);
          final first = find.text('row 0').hitTestable();
          expect(first, findsOneWidget);

          // Further down the list, a pull only scrolls it.
          await tester.drag(find.text('row 3'), const Offset(0, -600));
          await tester.pumpAndSettle();
          expect(first, findsNothing);
          await tester.dragFrom(const Offset(195, 700), const Offset(0, 100));
          await tester.pumpAndSettle();
          expect(find.byType(BottomSheet), findsOneWidget);

          // Back at the top, a small pull returns and a real one closes.
          await tester.fling(
            find.byType(Scrollable).last,
            const Offset(0, 100),
            6000,
          );
          await tester.pumpAndSettle();
          if (find.byType(BottomSheet).evaluate().isEmpty) {
            fail('a scroll up from the middle closed the sheet');
          }
          expect(first, findsOneWidget);
          await tester.timedDrag(
            first,
            const Offset(0, 40),
            const Duration(milliseconds: 600),
          );
          await tester.pumpAndSettle();
          expect(find.byType(BottomSheet), findsOneWidget);
          await tester.timedDrag(
            first,
            const Offset(0, 300),
            const Duration(milliseconds: 500),
          );
          await tester.pumpAndSettle();
          expect(find.byType(BottomSheet), findsNothing);
        },
        variant: const TargetPlatformVariant({
          TargetPlatform.iOS,
          TargetPlatform.android,
        }),
      );
    }
  }

  testWidgets('a long list of options closes with a pull too', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: LongOptionPicker(
              pickerId: 'x',
              labels: [for (var i = 0; i < 40; i++) 'choice $i'],
              selected: const {},
              onPick: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('option-picker-x')));
    await tester.pumpAndSettle();
    await tester.timedDrag(
      find.text('choice 1'),
      const Offset(0, 300),
      const Duration(milliseconds: 500),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });
}
