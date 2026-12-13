import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  testWidgets('regular button is 44px tall and as wide as its label', (
    tester,
  ) async {
    await tester.pumpWidget(_host(AppButton(label: 'Save', onPressed: () {})));
    final size = tester.getSize(find.byType(AppButton));
    expect(size.height, AppSize.control);
    expect(size.width, lessThan(200));
  });

  testWidgets('small button is 36px tall', (tester) async {
    await tester.pumpWidget(
      _host(
        AppButton.tinted(
          label: 'Add outcome',
          size: AppButtonSize.small,
          onPressed: () {},
        ),
      ),
    );
    expect(tester.getSize(find.byType(AppButton)).height, AppSize.controlSmall);
  });

  testWidgets('expand fills the available width', (tester) async {
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 400,
          child: AppButton(label: 'Save', expand: true, onPressed: () {}),
        ),
      ),
    );
    expect(tester.getSize(find.byType(AppButton)).width, 400);
  });

  testWidgets('taps call onPressed; disabled and loading ignore taps', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(AppButton(label: 'Go', onPressed: () => taps++)),
    );
    await tester.tap(find.text('Go'));
    expect(taps, 1);

    await tester.pumpWidget(
      _host(const AppButton(label: 'Go', onPressed: null)),
    );
    await tester.tap(find.text('Go'));
    expect(taps, 1);

    await tester.pumpWidget(
      _host(AppButton(label: 'Go', isLoading: true, onPressed: () => taps++)),
    );
    await tester.tap(find.text('Go'));
    expect(taps, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('primary uses the dark palette in dark mode', (tester) async {
    await tester.pumpWidget(
      _host(
        AppButton(label: 'Go', onPressed: () {}),
        brightness: Brightness.dark,
      ),
    );
    final button = tester.widget<TextButton>(find.byType(TextButton));
    expect(button.style!.backgroundColor!.resolve({}), AppPalette.dark.primary);
  });
}
