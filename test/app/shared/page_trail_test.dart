import 'dart:async';

import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/routes/app_routes.dart';
import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/shared/widgets/app_keys.dart';
import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/theme/new_look/widgets/nl_page.dart';
import 'package:egy_akin/app/utilities/app_theme.dart';
import 'package:egy_akin/exports.dart' show BlocProvider, LocalizationBloc;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

final _navigator = GlobalKey<NavigatorState>();
final _shell = DesktopShellController.instance;

/// Opens [name]; a page without a [title] has no header of its own.
void _open(String name, {String? title, String? address}) {
  final route = MaterialPageRoute<void>(
    builder: (_) => title == null
        ? const Scaffold(body: TextField())
        : NLPageScaffold(title: title, child: const TextField()),
  );
  _navigator.currentState!.push(
    WebAddress.tag(RouteLayout.tag(route, name), address),
  );
}

/// As a choice in the menu does it for a page of the first level.
void _choose(String name) => _shell.leavePages(() {
  if (_shell.homeIsTopPage) {
    _shell.forgetClosedPages();
  } else {
    _shell.rememberOpenPages();
    _navigator.currentState!.popUntil((r) => r.isFirst);
  }
  _shell.openFromMenu(() => _open(name));
  _shell.holdBack((addresses) => addresses.forEach(_open));
});

Future<void> _pump(
  WidgetTester tester, {
  double width = 1440,
  bool rtl = false,
  Widget home = const Text('the home'),
}) async {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    BlocProvider(
      create: (_) => LocalizationBloc(),
      child: ScreenUtilInit(
        designSize: Size(width, 900),
        builder: (_, _) => MaterialApp(
          navigatorKey: _navigator,
          navigatorObservers: [_shell.observer],
          theme: Themes.lightTheme,
          builder: (context, child) => Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: DesktopShellScope(
              active: width >= 900,
              child: AppKeys(navigatorKey: _navigator, child: child!),
            ),
          ),
          onGenerateRoute: (settings) => RouteLayout.tag(
            MaterialPageRoute<void>(
              builder: (_) => Scaffold(body: home),
            ),
            AppRoutes.home,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final _back = find.byKey(const ValueKey('page-trail-back'));

Finder _crumb(String name) =>
    find.descendant(of: find.byType(TextButton), matching: find.text(name));

String? get _top => _shell.topPageName;

Future<void> _esc(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await tester.pumpAndSettle();
}

class _Guard extends PopEntry<Object?> {
  _Guard(this.stops, this.onStop);

  final bool Function() stops;
  final VoidCallback onStop;

  @override
  final ValueNotifier<bool> canPopNotifier = ValueNotifier(false);

  @override
  void onPopInvokedWithResult(bool didPop, Object? result) {
    if (!didPop && stops()) onStop();
  }
}

void main() {
  setUp(_shell.reset);

  testWidgets('a page opened from another says where from and goes back', (
    tester,
  ) async {
    await _pump(tester);
    _choose(AppRoutes.profile);
    await tester.pumpAndSettle();
    expect(_back, findsNothing, reason: 'chosen in the menu, on home');

    _open(AppRoutes.consultation);
    await tester.pumpAndSettle();
    expect(_back, findsOneWidget);
    expect(_crumb('Profile'), findsOneWidget);
    expect(find.text('Consultations'), findsOneWidget);
    expect(_crumb('Consultations'), findsNothing, reason: 'this page');

    await tester.tap(_back);
    await tester.pumpAndSettle();
    expect(_top, AppRoutes.profile);
    expect(_back, findsNothing);
  });

  testWidgets('a page opened from home goes back to home', (tester) async {
    await _pump(tester);
    _open(AppRoutes.notification);
    await tester.pumpAndSettle();
    await tester.tap(_crumb('Home'));
    await tester.pumpAndSettle();
    expect(find.text('the home'), findsOneWidget);
  });

  testWidgets('the menu keeps the page it closed as the step before', (
    tester,
  ) async {
    await _pump(tester);
    _choose(AppRoutes.profile);
    await tester.pumpAndSettle();
    _choose(AppRoutes.patients);
    await tester.pumpAndSettle();
    expect(_crumb('Profile'), findsOneWidget);
    await tester.tap(_back);
    await tester.pumpAndSettle();
    expect(_top, AppRoutes.profile);
    expect(_back, findsNothing, reason: 'the profile was a choice itself');
  });

  testWidgets('a page that stops Back itself is asked first', (tester) async {
    await _pump(tester);
    _choose(AppRoutes.profile);
    await tester.pumpAndSettle();
    _choose(AppRoutes.consultation);
    await tester.pumpAndSettle();
    var stops = true;
    var asked = 0;
    final guard = _Guard(() => stops, () => asked++);
    (_shell.topRoute! as ModalRoute).registerPopEntry(guard);

    await tester.tap(_back);
    await tester.pumpAndSettle();
    expect(asked, 1);
    expect(_top, AppRoutes.consultation, reason: 'the page has its answer');

    // "Leave": the page closes itself, and the step before is there.
    stops = false;
    _navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(_top, AppRoutes.profile);
  });

  testWidgets('a crumb further back closes the pages in between', (
    tester,
  ) async {
    await _pump(tester);
    _choose(AppRoutes.patients);
    await tester.pumpAndSettle();
    _open(AppRoutes.patientSections, title: 'Mona Adel', address: '/patient/7');
    await tester.pumpAndSettle();
    _open(AppRoutes.comments, address: '/patient/7/comments');
    await tester.pumpAndSettle();
    expect(_crumb('Mona Adel'), findsOneWidget, reason: 'its own title');
    await tester.tap(_crumb('Patients'));
    await tester.pumpAndSettle();
    expect(_top, AppRoutes.patients);
  });

  testWidgets('many steps: the ones in between are in a menu', (tester) async {
    await _pump(tester);
    for (var i = 1; i < 7; i++) {
      _open('/p$i', title: 'Page $i');
      await tester.pumpAndSettle();
    }
    expect(_crumb('Page 2'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('page-trail-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Page 2'));
    await tester.pumpAndSettle();
    expect(_top, '/p2');
  });

  testWidgets('the header has no second back button', (tester) async {
    await _pump(tester);
    _open('/p1', title: 'Page 1');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('nl-page-back')), findsNothing);
  });

  testWidgets('a page opened by its link goes to the page it belongs to', (
    tester,
  ) async {
    await _pump(tester);
    _open(
      AppRoutes.consultationDetails,
      title: 'Mona Adel',
      address: '/consultation/4',
    );
    _shell.comeFrom(
      [WebAddress.parentOf('/consultation/4')!],
      (pages) => pages.forEach(_open),
      address: '/consultation/4',
    );
    await tester.pumpAndSettle();
    expect(_crumb('Consultations'), findsOneWidget);
    await tester.tap(_back);
    await tester.pumpAndSettle();
    expect(_top, AppRoutes.consultation);
  });

  test('after a refresh the steps before are those of the tab', () {
    const kept = ['/profile', '/consultation', '/consultation/4'];
    expect(_shell.takeStepsBefore('/consultation/4?received=1', kept: kept), [
      '/profile',
      '/consultation',
    ]);
    expect(_shell.takeStepsBefore('/patient/1', kept: kept), isEmpty);
    expect(_shell.takeStepsBefore('/patient/1', kept: ['/patient/1']), isEmpty);
  });

  testWidgets('Escape leaves the field, then the page', (tester) async {
    await _pump(tester);
    _open('/p1', title: 'Page 1');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await _esc(tester);
    expect(_top, '/p1');
    await _esc(tester);
    expect(_top, AppRoutes.home);
    await _esc(tester);
    expect(_top, AppRoutes.home);
  });

  testWidgets('Escape on a page chosen in the menu stays', (tester) async {
    await _pump(tester);
    _choose(AppRoutes.patients);
    await tester.pumpAndSettle();
    await _esc(tester);
    expect(_top, AppRoutes.patients);
  });

  testWidgets('phone: the header names the page before, no bar', (
    tester,
  ) async {
    await _pump(tester, width: 390);
    _open('/p1', title: 'Page 1');
    await tester.pumpAndSettle();
    _open('/p2', title: 'Page 2');
    await tester.pumpAndSettle();
    expect(_back, findsNothing);
    final from = find.byKey(const ValueKey('page-from'));
    expect(tester.widget<Text>(from).data, 'Page 1');
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('nl-page-back')));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(from).data, 'Home');
  });

  testWidgets('a page opened inside a tab of home is the step before', (
    tester,
  ) async {
    final tab = GlobalKey<NavigatorState>();
    await _pump(
      tester,
      width: 390,
      home: Navigator(
        key: tab,
        onGenerateRoute: (_) =>
            MaterialPageRoute<void>(builder: (_) => const Text('the tab')),
      ),
    );
    unawaited(tab.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const PageFromLine(
          name: 'Settings & more',
          child: Text('the settings'),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    final from = find.byKey(const ValueKey('page-from'));
    expect(tester.widget<Text>(from).data, 'Home');

    _open('/p1', title: 'Page 1');
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(from).data, 'Settings & more');
    await _esc(tester);
    expect(find.text('the settings'), findsOneWidget);
    await _esc(tester);
    expect(find.text('the tab'), findsOneWidget);
    _open('/p2', title: 'Page 2');
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(from).data, 'Home');
  });

  testWidgets('Arabic: Back is on the right', (tester) async {
    await _pump(tester, rtl: true);
    _open('/p1', title: 'Page 1');
    await tester.pumpAndSettle();
    expect(tester.getCenter(_back).dx, greaterThan(1200));
  });

  testWidgets('what is typed stays when the bar appears', (tester) async {
    await _pump(tester);
    _shell.openFromMenu(() => _open('/p1', title: 'Page 1'));
    await tester.pumpAndSettle();
    expect(_back, findsNothing);
    await tester.enterText(find.byType(TextField), 'half a word');
    _shell.comeFrom(['/profile'], (_) {}, address: '/p1');
    await tester.pumpAndSettle();
    expect(_back, findsOneWidget);
    expect(find.text('half a word'), findsOneWidget);
  });
}
