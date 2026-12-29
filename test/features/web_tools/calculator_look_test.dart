import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/web_tools/data/web_tool_models.dart';
import 'package:egy_akin/features/web_tools/data/web_tools_repository.dart';
import 'package:egy_akin/features/web_tools/presentation/calculator_look.dart';
import 'package:egy_akin/features/web_tools/presentation/calculators_page.dart';
import 'package:egy_akin/features/web_tools/presentation/web_tool_cubit.dart';
import 'package:egy_akin/features/web_tools/presentation/web_tool_screen.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo extends Fake implements WebToolsRepository {
  _Repo([this.tools]);

  final List<SiteTool>? tools;

  @override
  Future<List<SiteTool>> siteTools() =>
      tools == null ? Completer<List<SiteTool>>().future : Future.value(tools);

  @override
  Future<WebToolCode> requestCode({
    String? tool,
    String? path,
    String? theme,
    String? locale,
  }) => Completer<WebToolCode>().future;
}

final _tools = SiteTool.listFromResponse(
  jsonDecode(
    File('test/fixtures/api/v4/site-tools-calculators.json').readAsStringSync(),
  ),
);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool dark = false,
}) async {
  tester.view.physicalSize = const Size(360, 800);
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
        builder: (_, _) => MaterialApp(
          home: NewLookTheme(isDark: dark, child: child),
        ),
      ),
    ),
  );
}

void main() {
  test('only calculator pages take the calculator look', () {
    expect(isCalculatorTool(tool: 'calculators'), isTrue);
    expect(isCalculatorTool(path: '/tools/calculators/kfre'), isTrue);
    expect(
      isCalculatorTool(path: 'https://x.org/tools/calculators/kfre?inapp=1'),
      isTrue,
    );
    expect(isCalculatorTool(tool: 'my-cases-due'), isFalse);
    expect(isCalculatorTool(path: '/tools/research'), isFalse);
    expect(calculatorLookScript, contains("querySelector('.calc-page')"));
  });

  testWidgets('a calculator page has the wine bar on a phone', (tester) async {
    await _pump(
      tester,
      BlocProvider(
        create: (_) =>
            WebToolCubit(_Repo(), path: '/tools/calculators/kfre')..load(),
        child: const WebToolScreen(title: 'KFRE'),
      ),
    );
    expect(tester.widget<WebToolBar>(find.byType(WebToolBar)).panel, isTrue);
    expect(find.byKey(const ValueKey('web-tool-back')), findsOneWidget);
  });

  testWidgets('the list shows a skeleton while it loads', (tester) async {
    await _pump(
      tester,
      CalculatorsPage(onOpenGfr: () {}, onOpen: (_, _) {}, repository: _Repo()),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('calculator-gfr')), findsOneWidget);
    expect(find.byType(Shimmer), findsOneWidget);
  });

  testWidgets('the list fits a narrow phone in dark mode', (tester) async {
    await _pump(
      tester,
      CalculatorsPage(
        onOpenGfr: () {},
        onOpen: (_, _) {},
        repository: _Repo(_tools),
      ),
      dark: true,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('calculator-gfr')), findsOneWidget);
  });
}
