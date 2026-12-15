import 'package:egy_akin/app/responsive/responsive_design_size.dart';
import 'package:egy_akin/app/routes/desktop_route_overlay.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat_room/presentation/pages/chat_search_screen.dart';
import 'package:egy_akin/features/inbox/presentation/desktop_chat_pane.dart';
import 'package:flutter_test/flutter_test.dart';

const _args = {
  'currentDoctorModel': DoctorModel(id: 7),
  'homeDataModel': HomeModelResponse(verified: true),
  'peerDisplayName': 'Dr. Sara',
};

Future<BuildContext> _pump(WidgetTester tester, {required bool desktop}) async {
  final size = Size(desktop ? 1440 : 400, 900);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  late BuildContext pageContext;
  await tester.pumpWidget(
    DesktopShellScope(
      active: desktop,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: ScreenUtilInit(
          designSize: responsiveDesignSize(size),
          builder: (_, __) => MaterialApp(
            navigatorKey: navigatorKey,
            onGenerateRoute: RouteGenerator.getRoute,
            home: Builder(
              builder: (context) {
                pageContext = context;
                return const Scaffold(body: SizedBox());
              },
            ),
          ),
        ),
      ),
    ),
  );
  return pageContext;
}

void main() {
  testWidgets('desktop: the page opens in a side panel and returns its result',
      (tester) async {
    final context = await _pump(tester, desktop: true);
    Object? result = 'none';
    pushNamedOrOverlay<Object?>(
      context,
      AppRoutes.chatSearch,
      arguments: _args,
      overlay: DesktopRouteOverlay.sidePanel,
      width: 400,
    ).then((value) => result = value);
    await tester.pumpAndSettle();

    final page = find.byType(ChatSearchScreen);
    expect(page, findsOneWidget);
    expect(tester.getSize(page).width, 400);
    expect(tester.getTopRight(page).dx, 1440);

    Navigator.of(tester.element(page)).pop('42');
    await tester.pumpAndSettle();
    expect(result, '42');
    expect(page, findsNothing);
  });

  testWidgets('phone: the page is pushed as before', (tester) async {
    final context = await _pump(tester, desktop: false);
    pushNamedOrOverlay<Object?>(
      context,
      AppRoutes.chatSearch,
      arguments: _args,
      overlay: DesktopRouteOverlay.sidePanel,
    );
    await tester.pumpAndSettle();
    expect(find.byType(ChatSearchScreen), findsOneWidget);
    expect(tester.getSize(find.byType(ChatSearchScreen)).width, 400);
    expect(find.byType(PopupRoute), findsNothing);
  });

  testWidgets('a chat chosen in a dialog closes it and opens in the pane',
      (tester) async {
    final context = await _pump(tester, desktop: true);
    Map<String, dynamic>? opened;
    bool open(Map<String, dynamic> args) {
      opened = args;
      return true;
    }

    expect(DesktopChatPane.open(const {'contextId': 1}), isFalse);
    DesktopChatPane.attach(open);
    addTearDown(() => DesktopChatPane.detach(open));

    pushNamedOrOverlay<void>(
      context,
      AppRoutes.chatSearch,
      arguments: _args,
      overlay: DesktopRouteOverlay.dialog,
    );
    await tester.pumpAndSettle();
    expect(find.byType(ChatSearchScreen), findsOneWidget);

    expect(DesktopChatPane.open(const {'contextId': 3}), isTrue);
    await tester.pumpAndSettle();
    expect(opened, {'contextId': 3});
    expect(find.byType(ChatSearchScreen), findsNothing);
  });

  for (final desktop in [true, false]) {
    testWidgets(
        'a page built in place opens as a dialog on desktop '
        '(desktop: $desktop) and returns its result', (tester) async {
      final context = await _pump(tester, desktop: desktop);
      Object? result;
      pushPageOrDialog<Object?>(
        context,
        name: AppRoutes.voiceRecord,
        width: 520,
        builder: (pageContext) => Scaffold(
          key: const ValueKey('voice-page'),
          body: TextButton(
            onPressed: () => Navigator.of(pageContext).pop({'q1': 'yes'}),
            child: const Text('Done'),
          ),
        ),
      ).then((value) => result = value);
      await tester.pumpAndSettle();

      final page = find.byKey(const ValueKey('voice-page'));
      expect(tester.getSize(page).width, desktop ? 520 : 400);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(result, {'q1': 'yes'});
      expect(page, findsNothing);
    });
  }
}
