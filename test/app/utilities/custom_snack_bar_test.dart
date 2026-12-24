import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'desktop: a message sent with the navigator’s own context shows',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
            BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          ],
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (_, __) => MaterialApp(
              navigatorKey: navigatorKey,
              home: const Scaffold(body: SizedBox()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // The sidebar stands above the pages and has only this context.
      customSnackBar(
        context: navigatorKey.currentContext!,
        message: 'Told from the sidebar',
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Told from the sidebar'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Told from the sidebar'), findsNothing);
    },
  );
}
