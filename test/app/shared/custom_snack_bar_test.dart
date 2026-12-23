import 'package:egy_akin/app/shared/functions/permission_refused.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    void Function(BuildContext context) action,
  ) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => action(context),
                child: const Text('go'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
  }

  testWidgets('the message goes away by itself', (tester) async {
    await show(
      tester,
      (context) => customSnackBar(context: context, message: 'Saved here'),
    );
    expect(find.text('Saved here'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Saved here'), findsNothing);
  });

  testWidgets('a refused permission on an iPhone offers the settings', (
    tester,
  ) async {
    await show(tester, (c) => showPermissionRefused(c, 'No microphone'));
    expect(find.text('No microphone'), findsOneWidget);
    expect(find.text('Open settings'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('on Android the message has no such button', (tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(
        const Duration(seconds: AppStrings.snackBarDelay, milliseconds: 100),
      ),
    );
    await show(tester, (c) => showPermissionRefused(c, 'No microphone'));
    expect(find.text('No microphone'), findsOneWidget);
    expect(find.text('Open settings'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
