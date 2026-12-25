import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Content widths: a 900px window minus the sidebar, a small laptop, and a
/// wide screen.
final _widths = ValueVariant<double>({652, 1000, 1440});

Future<void> _pumpDesktop(WidgetTester tester, Widget app) =>
    tester.pumpWidget(DesktopShellScope(active: true, child: app));

void main() {
  testWidgets('desktop GFR: equations, result card instead of popup, history', (
    tester,
  ) async {
    tester.view.physicalSize = Size(_widths.currentValue!, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = AppPreferences(await SharedPreferences.getInstance());
    final cubit = GfrCalculatorCubit(prefs);
    addTearDown(cubit.close);

    await _pumpDesktop(tester, 
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          BlocProvider<GfrCalculatorCubit>.value(value: cubit),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, __) => const MaterialApp(
            home: Scaffold(
              body: GfrCalculatorScreen(homeDataModel: HomeModelResponse()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.gfrResultPlaceholder), findsOneWidget);
    expect(find.text(AppStrings.gfrNoHistoryYet), findsOneWidget);

    // Sobh asks for height and weight and not for the sex.
    await tester.tap(find.text('MDRD (2006)'));
    await tester.pump();
    expect(find.byKey(const ValueKey('gfr-equation-use')), findsOneWidget);
    expect(find.text('Older formula, for comparison'), findsOneWidget);
    expect(find.text(AppStrings.male), findsOneWidget);
    expect(find.byKey(const ValueKey('gfr-height')), findsNothing);
    await tester.tap(find.text('Sobh'));
    await tester.pump();
    expect(find.byKey(const ValueKey('gfr-height')), findsOneWidget);
    expect(find.text(AppStrings.male), findsNothing);

    // Back to MDRD and calculate.
    await tester.tap(find.text('MDRD (2006)'));
    await tester.pump();
    await tester.enterText(find.byKey(const ValueKey('gfr-creatinine')), '1.9');
    await tester.pump();
    expect(find.text('Still needed: Age, Gender'), findsOneWidget);
    await tester.tap(find.text(AppStrings.male));
    await tester.pump();
    expect(find.text('Still needed: Age'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('gfr-age')), '54');
    await tester.pump();
    expect(find.textContaining('Still needed'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('gfr-calculate')));
    await tester.pumpAndSettle();

    // No popup: the result is in the card, with the stage.
    expect(find.byType(Dialog), findsNothing);
    expect(find.text(AppStrings.gfrResultPlaceholder), findsNothing);
    expect(find.textContaining('${AppStrings.gfrCategory} G'), findsWidgets);
    expect(find.textContaining('CKD G'), findsNothing);
    expect(find.textContaining('Ann Intern Med 2006'), findsOneWidget);
    expect(cubit.gfrHistory, hasLength(1));
    expect(find.text('Cr 1.9 mg/dL · ${AppStrings.age} 54 · Male'), findsOneWidget);

    // Delete from the table.
    await tester.ensureVisible(find.byTooltip(AppStrings.delete));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(AppStrings.delete));
    await tester.pumpAndSettle();
    expect(cubit.gfrHistory, hasLength(1));
    await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
    await tester.pumpAndSettle();
    expect(cubit.gfrHistory, isEmpty);
    expect(find.text(AppStrings.gfrNoHistoryYet), findsOneWidget);

    // Undo puts it back.
    await tester.tap(find.text(AppStrings.undo));
    await tester.pumpAndSettle();
    expect(cubit.gfrHistory, hasLength(1));
  }, variant: _widths);
}
