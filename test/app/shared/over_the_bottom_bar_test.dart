import 'dart:io';

import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

/// The home's tabs have their own navigators and the floating bar is drawn
/// over them, so what opens from the bottom must use the app's navigator.
void main() {
  Future<void> pump(
    WidgetTester tester,
    void Function(BuildContext context) open,
  ) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: NewLookTheme(
          child: Scaffold(
            body: Stack(
              children: [
                Positioned.fill(
                  child: Navigator(
                    onGenerateRoute: (_) => MaterialPageRoute<void>(
                      builder: (_) => Builder(
                        builder: (context) => TextButton(
                          onPressed: () => open(context),
                          child: const Text('open'),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 90,
                  child: GestureDetector(
                    onTap: () => fail('the bar took the tap'),
                    child: const ColoredBox(color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Widget body(BuildContext context) => SizedBox(
    height: 300,
    child: Align(
      alignment: Alignment.bottomCenter,
      child: TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('I agree'),
      ),
    ),
  );

  Future<void> agree(WidgetTester tester) async {
    await tester.tap(find.text('I agree'));
    await tester.pumpAndSettle();
    expect(find.text('I agree'), findsNothing);
  }

  testWidgets('showNLSheet: its last button is over the bar', (tester) async {
    await pump(tester, (c) => showNLSheet<void>(c, builder: body));
    await agree(tester);
  });

  testWidgets('showAppSheet: its last button is over the bar', (tester) async {
    await pump(tester, (c) => showAppSheet<void>(context: c, builder: body));
    await agree(tester);
  });

  test('every bottom sheet in the app opens over the bar', () {
    final missing = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final source = file.readAsStringSync();
      for (final call in RegExp(
        r'showModalBottomSheet(<[^(]*>)?\(',
      ).allMatches(source)) {
        var end = call.end;
        for (var open = 1; open > 0 && end < source.length; end++) {
          if (source[end] == '(') open++;
          if (source[end] == ')') open--;
        }
        final args = source.substring(call.end, end);
        if (!args.contains('useRootNavigator:')) missing.add(file.path);
      }
    }
    expect(missing, isEmpty, reason: 'pass useRootNavigator: true');
  });
}
