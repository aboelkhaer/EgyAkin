import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: Scaffold(body: SizedBox(width: 600, child: child)),
    );

void main() {
  test('segmented only for 2 or 3 options', () {
    expect(AppChoiceRules.useSegmented(1), isFalse);
    expect(AppChoiceRules.useSegmented(2), isTrue);
    expect(AppChoiceRules.useSegmented(3), isTrue);
    expect(AppChoiceRules.useSegmented(4), isFalse);
  });

  testWidgets('segmented options share the width and are 44px tall', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        AppSegmentedChoice(
          options: const ['Yes', 'No'],
          selected: null,
          onChanged: (_) {},
        ),
      ),
    );
    final yes = tester.getSize(
      find
          .ancestor(of: find.text('Yes'), matching: find.byType(Material))
          .first,
    );
    final no = tester.getSize(
      find.ancestor(of: find.text('No'), matching: find.byType(Material)).first,
    );
    expect(yes.width, no.width);
    expect(yes.height, AppSize.control);
  });

  testWidgets('segmented selects, and deselects only when allowed', (
    tester,
  ) async {
    String? value = 'Yes';
    Future<void> pump({required bool allowDeselect}) => tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => AppSegmentedChoice(
            options: const ['Yes', 'No'],
            selected: value,
            allowDeselect: allowDeselect,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
    );

    await pump(allowDeselect: false);
    await tester.tap(find.text('No'));
    await tester.pump();
    expect(value, 'No');
    await tester.tap(find.text('No'));
    await tester.pump();
    expect(value, 'No');

    await pump(allowDeselect: true);
    await tester.tap(find.text('No'));
    await tester.pump();
    expect(value, isNull);
  });

  testWidgets('disabled segmented ignores taps', (tester) async {
    String? value;
    await tester.pumpWidget(
      _host(
        AppSegmentedChoice(
          options: const ['Yes', 'No'],
          selected: null,
          enabled: false,
          onChanged: (v) => value = v,
        ),
      ),
    );
    await tester.tap(find.text('Yes'));
    expect(value, isNull);
  });

  testWidgets('chips toggle options on and off', (tester) async {
    final selected = <String>{'Alcohol'};
    final calls = <(String, bool)>[];
    await tester.pumpWidget(
      _host(
        AppChipsChoice(
          options: const ['Smoker', 'Alcohol'],
          selected: selected,
          onToggle: (o, on) => calls.add((o, on)),
        ),
      ),
    );
    await tester.tap(find.text('Smoker'));
    await tester.tap(find.text('Alcohol'));
    expect(calls, [('Smoker', true), ('Alcohol', false)]);
  });

  testWidgets('selected chip uses the dark palette in dark mode', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        AppChipsChoice(
          options: const ['Smoker'],
          selected: const {'Smoker'},
          onToggle: (_, __) {},
        ),
        brightness: Brightness.dark,
      ),
    );
    final material = tester.widget<Material>(
      find
          .ancestor(of: find.text('Smoker'), matching: find.byType(Material))
          .first,
    );
    expect(material.color, AppPalette.dark.primarySoft);
  });
}
