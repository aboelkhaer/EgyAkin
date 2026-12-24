import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Widget child, {bool dark = false}) =>
    tester.pumpWidget(
      MaterialApp(
        home: NewLookTheme(
          isDark: dark,
          child: Scaffold(body: Center(child: child)),
        ),
      ),
    );

BoxDecoration _box(WidgetTester tester, Type mark) =>
    tester
            .widget<AnimatedContainer>(
              find
                  .descendant(
                    of: find.byType(mark),
                    matching: find.byType(AnimatedContainer),
                  )
                  .first,
            )
            .decoration!
        as BoxDecoration;

void main() {
  for (final width in [390.0, 1300.0]) {
    for (final dark in [false, true]) {
      testWidgets('marks wear the brand colour, $width wide, dark $dark', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final c = dark ? NewLookColors.dark : NewLookColors.light;
        await _pump(tester, const NLRadioMark(selected: true), dark: dark);
        expect(
          _box(tester, NLRadioMark).border!.top.color,
          dark ? c.accent : c.primary,
        );
        await _pump(tester, const NLRadioMark(selected: false), dark: dark);
        await tester.pumpAndSettle();
        expect(_box(tester, NLRadioMark).border!.top.color, c.fieldBorder);
        await _pump(tester, const NLCheckMark(selected: true), dark: dark);
        expect(_box(tester, NLCheckMark).color, c.primary);
        expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      });
    }
  }

  testWidgets('the whole row takes the tap', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      NLOptionRow(
        selected: false,
        onTap: () => taps++,
        child: const Text('New study'),
      ),
    );
    await tester.tap(find.text('New study'));
    await tester.tap(find.byType(NLRadioMark));
    expect(taps, 2);
  });

  test('no screen draws its own radio button or check box', () {
    // Steps of an upload; the pills of the old filter sheet; the type icon
    // of a filter.
    const own = ['ai_form_upload_screen.dart', 'build_filter_widget.dart'];
    final drawn = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      if (own.any(file.path.endsWith)) continue;
      if (RegExp(
        r'Icons\.(radio_button_checked|check_box_outline_blank)|'
        r'RadioListTile|CheckboxListTile',
      ).hasMatch(file.readAsStringSync())) {
        drawn.add(file.path);
      }
    }
    expect(drawn, isEmpty, reason: 'use NLRadioMark, NLCheckMark, NLOptionRow');
  });
}
