import 'package:egy_akin/app/responsive/desktop_app_shell.dart';
import 'package:egy_akin/app/utilities/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('pages without a Scaffold get the app text style', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: Themes.lightTheme,
        builder: (context, child) => DesktopAppShell(child: child!),
        home: const Center(child: Text('AI Opinions')),
      ),
    );
    final style = DefaultTextStyle.of(tester.element(find.text('AI Opinions')))
        .style;
    // No yellow debug underline; the theme's font.
    expect(style.decoration, isNot(TextDecoration.underline));
    expect(style.fontFamily, Themes.lightTheme.textTheme.bodyMedium?.fontFamily);
  });
}
