import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child, {double width = 360, bool rtl = false}) =>
    MaterialApp(
      home: Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: NewLookTheme(
          child: Scaffold(
            body: Align(
              alignment: AlignmentDirectional.topEnd,
              child: SizedBox(width: width, child: child),
            ),
          ),
        ),
      ),
    );

void main() {
  // The test font is far wider than the app's.
  setUpAll(() async {
    final loader = FontLoader('IBMPlexSans');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(
        File(
          'assets/fonts/ibm_plex/IBMPlexSans-$weight.ttf',
        ).readAsBytes().then(ByteData.sublistView),
      );
    }
    await loader.load();
  });

  for (final rtl in [false, true]) {
    testWidgets('the menu opens under its button, rtl: $rtl', (tester) async {
      var deleted = 0;
      await tester.pumpWidget(
        _wrap(
          Align(
            alignment: AlignmentDirectional.centerEnd,
            heightFactor: 1,
            child: NLMenuButton(
              key: const ValueKey('more'),
              items: [
                NLMenuItem(
                  label: 'Delete patient',
                  icon: Icons.delete_outline_rounded,
                  destructive: true,
                  onTap: () => deleted++,
                ),
              ],
            ),
          ),
          rtl: rtl,
        ),
      );
      final button = tester.getRect(find.byKey(const ValueKey('more')));
      await tester.tap(find.byKey(const ValueKey('more')));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
      expect(
        tester.getRect(find.text('Delete patient')).top,
        greaterThanOrEqualTo(button.bottom),
      );
      await tester.tap(find.text('Delete patient'));
      await tester.pumpAndSettle();
      expect(deleted, 1);
    });
  }

  for (final width in [320.0, 358.0]) {
    testWidgets('five tabs with icons all show at $width', (tester) async {
      const labels = ['Overview', 'Data', 'Labs', 'Medications', 'Report'];
      int? picked;
      await tester.pumpWidget(
        _wrap(
          NLTabs(
            labels: labels,
            icons: const [
              Icons.dashboard_outlined,
              Icons.assignment_outlined,
              Icons.science_outlined,
              Icons.medication_outlined,
              Icons.description_outlined,
            ],
            dense: true,
            height: 60,
            selected: 0,
            onSelect: (i) => picked = i,
          ),
          width: width,
        ),
      );
      final bar = tester.getRect(find.byType(NLTabs));
      for (final l in labels) {
        final r = tester.getRect(find.text(l));
        expect(r.left, greaterThanOrEqualTo(bar.left), reason: l);
        expect(r.right, lessThanOrEqualTo(bar.right + .1), reason: l);
      }
      expect(
        tester.getRect(find.byIcon(Icons.science_outlined)).bottom,
        lessThanOrEqualTo(tester.getRect(find.text('Labs')).top),
      );
      await tester.tap(find.byIcon(Icons.description_outlined));
      expect(picked, 4);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('switches use the app color, not the system green', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => Theme(
            data: Theme.of(context).copyWith(platform: TargetPlatform.iOS),
            child: Switch.adaptive(value: true, onChanged: (_) {}),
          ),
        ),
      ),
    );
    final context = tester.element(find.byType(Switch));
    final theme = Theme.of(context).getAdaptation<SwitchThemeData>()!.adapt(
      Theme.of(context),
      const SwitchThemeData(),
    );
    expect(
      theme.trackColor?.resolve({WidgetState.selected}),
      isNot(const Color(0xFF34C759)),
    );
    expect(theme.trackColor?.resolve({WidgetState.selected}), isNotNull);
  });
}
