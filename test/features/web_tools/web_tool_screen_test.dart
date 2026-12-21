import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/web_tools/data/web_tool_models.dart';
import 'package:egy_akin/features/web_tools/data/web_tools_repository.dart';
import 'package:egy_akin/features/web_tools/presentation/web_tool_cubit.dart';
import 'package:egy_akin/features/web_tools/presentation/web_tool_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

class _Repo implements WebToolsRepository {
  _Repo(this.failure, {this.code});
  final WebToolFailure? failure;
  final WebToolCode? code;
  int calls = 0;

  @override
  Future<WebToolCode> requestCode({
    String? tool,
    String? path,
    String? theme,
    String? locale,
  }) {
    calls++;
    if (failure != null) throw WebToolException(failure!);
    if (code != null) return Future.value(code);
    // Never completes: the hand-off stays on the skeleton.
    return Completer<WebToolCode>().future;
  }

  @override
  Future<List<SiteTool>> siteTools() async => const [];
}

Future<_Repo> _pump(WidgetTester tester, WebToolFailure? failure,
    {bool dark = false}) async {
  final repo = _Repo(failure);
  await pumpDesktop(
    tester,
    BlocProvider(
      create: (_) => WebToolCubit(repo, tool: 'my-cases-due')..load(),
      child: const WebToolScreen(title: 'My cases due'),
    ),
    dark: dark,
  );
  return repo;
}

void _expectNoWebWording(WidgetTester tester) {
  final texts = tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => (t.data ?? '').toLowerCase())
      .join(' ');
  for (final word in ['website', 'web view', 'webview', 'egyakin.com', 'http']) {
    expect(texts.contains(word), isFalse, reason: 'shows "$word"');
  }
}

void main() {
  testWidgets('a page the browser would leave blank opens in a new tab', (
    tester,
  ) async {
    final repo = _Repo(
      null,
      code: const WebToolCode(
        url: 'https://api.example.org/tools?code=1',
        tool: 'calculators',
        titleEn: 'Calculators',
        titleAr: '',
      ),
    );
    final opened = <String>[];
    await pumpDesktop(
      tester,
      BlocProvider(
        create: (_) => WebToolCubit(repo, tool: 'calculators')..load(),
        child: WebToolScreen(
          title: 'Calculators',
          canShowInside: (_) => false,
          openTab: opened.add,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('web-tool-open-tab')));
    await tester.pumpAndSettle();
    expect(opened, ['https://api.example.org/tools?code=1']);
    // Ready to open again: the code works once.
    expect(repo.calls, 2);
    expect(find.byKey(const ValueKey('web-tool-open-tab')), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('hand-off shows only the app bar and the skeleton', (
    tester,
  ) async {
    await _pump(tester, null);
    expect(find.text('My cases due'), findsOneWidget);
    expect(find.byKey(const ValueKey('web-tool-back')), findsOneWidget);
    expect(find.byKey(const ValueKey('web-tool-skeleton')), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    _expectNoWebWording(tester);
  }, variant: desktopWidths);

  testWidgets('could not load: native message and Try again', (tester) async {
    final repo = await _pump(tester, WebToolFailure.failed, dark: true);
    expect(find.text("Couldn't load this page. Please try again."),
        findsOneWidget);
    _expectNoWebWording(tester);
    await tester.tap(find.byKey(const ValueKey('web-tool-retry')));
    await tester.pump();
    expect(repo.calls, 2);
  }, variant: desktopWidths);

  testWidgets('offline: notice and Retry', (tester) async {
    await _pump(tester, WebToolFailure.offline);
    expect(
      find.text('No internet connection. Check your connection and try again.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('web-tool-retry')), findsOneWidget);
    _expectNoWebWording(tester);
  }, variant: desktopWidths);

  testWidgets('no access: message without Try again', (tester) async {
    await _pump(tester, WebToolFailure.forbidden);
    expect(find.text("You can't open this page."), findsOneWidget);
    expect(find.byKey(const ValueKey('web-tool-retry')), findsNothing);
  }, variant: desktopWidths);
}
