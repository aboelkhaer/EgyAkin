import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:egy_akin/app/routes/web_url_observer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<String> reported;

  setUp(() {
    reported = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.navigation, (call) async {
      if (call.method == 'routeInformationUpdated') {
        final args = call.arguments as Map;
        reported.add((args['uri'] ?? args['location']).toString());
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.navigation, null);
  });

  Route<dynamic> page(String name) => RouteLayout.tag(
        MaterialPageRoute<void>(builder: (_) => const SizedBox()),
        name,
      );

  testWidgets('reports routes built without settings, skips dialogs',
      (tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(MaterialApp(
      navigatorKey: navigatorKey,
      navigatorObservers: [WebUrlRouteObserver(enabled: true)],
      onGenerateRoute: (settings) => page(settings.name!),
      initialRoute: '/home',
    ));
    reported.clear();

    navigatorKey.currentState!.push(page('/aboutUs'));
    await tester.pumpAndSettle();
    expect(reported.last, '/aboutUs');

    showDialog<void>(
      context: navigatorKey.currentContext!,
      builder: (_) => const SizedBox(),
    );
    await tester.pumpAndSettle();
    expect(reported.last, '/aboutUs');

    navigatorKey.currentState!.pop();
    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    expect(reported.last, '/home');

    navigatorKey.currentState!.pushReplacement(page('/welcome'));
    await tester.pumpAndSettle();
    expect(reported.last, '/welcome');
  });

  testWidgets('does nothing when disabled (mobile)', (tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(MaterialApp(
      navigatorKey: navigatorKey,
      navigatorObservers: [WebUrlRouteObserver(enabled: false)],
      onGenerateRoute: (settings) => page(settings.name!),
      initialRoute: '/home',
    ));
    reported.clear();
    navigatorKey.currentState!.push(page('/aboutUs'));
    await tester.pumpAndSettle();
    expect(reported, isEmpty);
  });
}
