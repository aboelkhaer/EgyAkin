import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/web_tools/data/web_tool_models.dart';
import 'package:egy_akin/features/web_tools/data/web_tools_repository.dart';
import 'package:egy_akin/features/web_tools/presentation/web_tool_cubit.dart';
import 'package:egy_akin/features/web_tools/presentation/web_tool_frame.dart';
import 'package:egy_akin/features/web_tools/presentation/web_tool_screen.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements WebToolsRepository {
  @override
  Future<WebToolCode> requestCode({
    String? tool,
    String? path,
    String? theme,
    String? locale,
  }) async => const WebToolCode(
    url: 'https://egyakin.com/tools/enter?code=1',
    tool: 'calculators',
    titleEn: 'Calculators',
    titleAr: '',
  );

  @override
  Future<List<SiteTool>> siteTools() async => const [];
}

/// The home as the app builds it: each tab has its own navigator and the
/// floating bar lies over it.
Widget _home({required Widget tab}) => Stack(
  children: [
    Positioned.fill(
      child: Navigator(
        onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => tab),
      ),
    ),
    const Positioned(
      left: 12,
      right: 12,
      bottom: 12,
      height: 64,
      child: ColoredBox(key: ValueKey('bar'), color: Colors.black),
    ),
  ],
);

late WebToolHistory _history;
late VoidCallback _loaded;
late VoidCallback _leaving;

Future<void> _pump(
  WidgetTester tester, {
  required double width,
  bool still = false,
}) async {
  if (!sl.isRegistered<WebToolsRepository>()) {
    sl.registerSingleton<WebToolsRepository>(_Repo());
    addTearDown(() => sl.unregister<WebToolsRepository>());
  }
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final desktop = width >= 900;
  await tester.pumpWidget(
    DesktopShellScope(
      active: desktop,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: still),
            child: child!,
          ),
          home: Scaffold(
            body: _home(
              tab: Builder(
                builder: (context) => TextButton(
                  onPressed: () => Navigator.of(
                    context,
                    rootNavigator: !context.isDesktopLayout,
                  ).push<void>(
                    MaterialPageRoute(
                      builder: (_) => BlocProvider(
                        create: (_) =>
                            WebToolCubit(sl<WebToolsRepository>(), tool: 'x')
                              ..load(),
                        child: WebToolScreen(
                          title: 'Calculators',
                          canShowInside: (_) => true,
                          frame: (history, loaded, leaving) {
                            _history = history;
                            _loaded = loaded;
                            _leaving = leaving;
                            return const ColoredBox(
                              key: ValueKey('page'),
                              color: Colors.white,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await _settleLoading(tester);
}

/// The loading blocks shimmer on, so the tree never settles under them.
Future<void> _settleLoading(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

final _skeleton = find.byKey(const ValueKey('web-tool-skeleton'));

void main() {
  testWidgets('openWebTool: phones over the bottom bar, wider windows '
      'beside the rail or the sidebar', (tester) async {
    for (final (width, over) in [
      (390.0, true),
      (700.0, false),
      (1300.0, false),
    ]) {
      final root = GlobalKey<NavigatorState>();
      final tab = GlobalKey<NavigatorState>();
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      if (!sl.isRegistered<WebToolsRepository>()) {
        sl.registerSingleton<WebToolsRepository>(_NeverRepo());
        addTearDown(() => sl.unregister<WebToolsRepository>());
      }
      await tester.pumpWidget(
        DesktopShellScope(
          key: ValueKey(width),
          active: width >= 900,
          child: MultiBlocProvider(
            providers: [
              BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
              BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
            ],
            child: MaterialApp(
              navigatorKey: root,
              home: Navigator(
                key: tab,
                onGenerateRoute: (_) => MaterialPageRoute<void>(
                  builder: (_) => Builder(
                    builder: (context) => TextButton(
                      onPressed: () => openWebTool(
                        context,
                        tool: 'calculators',
                        title: 'Calculators',
                      ),
                      child: const Text('open'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(WebToolScreen), findsOneWidget);
      expect(root.currentState!.canPop(), over);
      expect(tab.currentState!.canPop(), !over);
    }
  });

  testWidgets('a calculator slides in under the loading blocks', (
    tester,
  ) async {
    await _pump(tester, width: 390);
    expect(_skeleton, findsOneWidget);
    _loaded();
    await tester.pumpAndSettle();
    expect(_skeleton, findsNothing);

    _leaving();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final early = tester.getTopLeft(_skeleton).dx;
    expect(early, inExclusiveRange(0, 390));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.getTopLeft(_skeleton).dx, 0);
    _loaded();
    await tester.pumpAndSettle();
    expect(_skeleton, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop only fades', (tester) async {
    await _pump(tester, width: 1300);
    _loaded();
    await tester.pumpAndSettle();
    _leaving();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(
      tester.getTopLeft(_skeleton).dx,
      tester.getTopLeft(find.byKey(const ValueKey('page'))).dx,
    );
    _loaded();
    await tester.pumpAndSettle();
    expect(_skeleton, findsNothing);
  });

  testWidgets('reduced motion: no slide', (tester) async {
    await _pump(tester, width: 390, still: true);
    _loaded();
    await tester.pump();
    _leaving();
    await tester.pump();
    expect(tester.getTopLeft(_skeleton).dx, 0);
    _loaded();
    await tester.pump();
    await tester.pump();
    expect(_skeleton, findsNothing);
  });

  testWidgets('a page that never reports itself is uncovered in the end', (
    tester,
  ) async {
    await _pump(tester, width: 390);
    _loaded();
    await tester.pumpAndSettle();
    _leaving();
    await _settleLoading(tester);
    expect(_skeleton, findsOneWidget);
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(_skeleton, findsNothing);
  });

  testWidgets('back: the tool\'s list first, then out of the tool', (
    tester,
  ) async {
    await _pump(tester, width: 390);
    _loaded();
    var backs = 0;
    _history.update(canGoBack: true, back: () => backs++);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('web-tool-back')));
    await tester.pumpAndSettle();
    expect(backs, 1);
    expect(find.byType(WebToolScreen), findsOneWidget);

    _history.update(canGoBack: false, back: () => backs++);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('web-tool-back')));
    await tester.pumpAndSettle();
    expect(backs, 1);
    expect(find.byType(WebToolScreen), findsNothing);
  });

  testWidgets('iOS: a swipe from the edge goes back in the tool', (
    tester,
  ) async {
    await _pump(tester, width: 390);
    _loaded();
    var backs = 0;
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('web-tool-back-swipe')), findsNothing);
    _history.update(canGoBack: true, back: () => backs++);
    await tester.pumpAndSettle();
    await tester.flingFrom(const Offset(5, 400), const Offset(200, 0), 900);
    await tester.pumpAndSettle();
    expect(backs, 1);
    expect(find.byType(WebToolScreen), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}

class _NeverRepo implements WebToolsRepository {
  @override
  Future<WebToolCode> requestCode({
    String? tool,
    String? path,
    String? theme,
    String? locale,
  }) => Completer<WebToolCode>().future;

  @override
  Future<List<SiteTool>> siteTools() async => const [];
}
