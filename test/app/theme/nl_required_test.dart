import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  BlocProvider<LocalizationBloc>(
    create: (_) => LocalizationBloc(),
    child: MaterialApp(
      home: Scaffold(body: NewLookTheme(child: Center(child: child))),
    ),
  ),
);

void main() {
  testWidgets('off while something is missing, and it names what', (
    tester,
  ) async {
    var taps = 0;
    Widget button(List<String> missing) => NLPrimaryButton(
      label: 'Save',
      missing: missing,
      onPressed: () => taps++,
    );
    await _pump(tester, button(const ['Full name', 'Age']));
    expect(find.text('Still needed: Full name, Age'), findsOneWidget);
    await tester.tap(find.text('Save'));
    expect(taps, 0);

    final semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Save')),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
    );
    semantics.dispose();

    await _pump(tester, button(const []));
    expect(find.textContaining('Still needed'), findsNothing);
    await tester.tap(find.text('Save'));
    expect(taps, 1);
  });

  testWidgets('an off button is flat, a ready one is not', (tester) async {
    BoxDecoration fill() =>
        tester.widget<Ink>(find.byType(Ink)).decoration! as BoxDecoration;
    await _pump(tester, const NLPrimaryButton(label: 'Save', onPressed: null));
    expect(fill().gradient, isNull);
    await _pump(tester, NLPrimaryButton(label: 'Save', onPressed: () {}));
    expect(fill().gradient, isNotNull);
    // Busy keeps its look: only a form that is not ready is grey.
    await _pump(
      tester,
      NLPrimaryButton(label: 'Save', loading: true, onPressed: () {}),
    );
    expect(fill().gradient, isNotNull);
  });

  testWidgets('a required field has a star that is read as "required"', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NLTextField(label: 'Full name', required: true),
          NLTextField(label: 'Phone'),
        ],
      ),
    );
    expect(find.text(' *'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Full name, required')), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('Phone, required')), findsNothing);
    semantics.dispose();
  });
}
