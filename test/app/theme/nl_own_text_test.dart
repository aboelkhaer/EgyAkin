import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<Text> pump(
    WidgetTester tester,
    String text,
    TextDirection page,
  ) async {
    await tester.pumpWidget(
      Directionality(textDirection: page, child: NLOwnText(text)),
    );
    return tester.widget<Text>(find.byType(Text));
  }

  testWidgets('English on an Arabic page keeps its own direction', (
    tester,
  ) async {
    final t = await pump(tester, 'Confirm the stage?', TextDirection.rtl);
    expect(t.textDirection, TextDirection.ltr);
    expect(t.textAlign, TextAlign.right);
  });

  testWidgets('an Arabic name on an English page is cut at its end', (
    tester,
  ) async {
    final t = await pump(tester, 'محمد أحمد', TextDirection.ltr);
    expect(t.textDirection, TextDirection.rtl);
    expect(t.textAlign, TextAlign.left);
  });

  testWidgets('same language and plain numbers stay as before', (tester) async {
    for (final s in ['Albumin', '12.5']) {
      final t = await pump(tester, s, TextDirection.ltr);
      expect(t.textDirection, isNull);
      expect(t.textAlign, isNull);
    }
    expect(
      (await pump(tester, '12.5', TextDirection.rtl)).textDirection,
      isNull,
    );
  });

  testWidgets('a date keeps its order inside Arabic text', (tester) async {
    final out = <String>[];
    for (final d in TextDirection.values) {
      await tester.pumpWidget(
        Directionality(
          textDirection: d,
          child: Builder(
            builder: (context) {
              out.add(context.nlDates().format(DateTime(2026, 12, 20)));
              return const SizedBox();
            },
          ),
        ),
      );
    }
    expect(out, ['\u206720 ديسمبر 2026\u2069', '20 Dec 2026']);
  });
}
