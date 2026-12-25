import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/routes/web_url_observer.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    WebStartPage.takeSignedOutPage();
    WebStartPage.take();
  });

  test('a patient file, a post and a doctor have their own address', () {
    String? address(String name, Map<String, dynamic> args) =>
        WebAddress.forSettings(RouteSettings(name: name, arguments: args));
    expect(
      address(AppRoutes.patientSections, {'patientId': '12'}),
      '/patient/12',
    );
    expect(
      address(AppRoutes.patientSections, {
        'patientId': '12',
        'openTab': 'labs',
      }),
      '/patient/12?tab=labs',
    );
    expect(address(AppRoutes.showSingleFeed, {'feedId': '9'}), '/post/9');
    expect(address(AppRoutes.doctorInfoView, {'doctorId': '7'}), '/doctor/7');
    expect(
      address(AppRoutes.groupDetailsInCommunity, {'groupId': '8'}),
      '/group/8',
    );
    expect(address(AppRoutes.patientSections, {'patientId': 'x'}), isNull);
    expect(address(AppRoutes.search, const {}), isNull);
  });

  test('a refreshed page is kept for home, once', () {
    WebStartPage.remember('/patient/12?tab=data', web: true);
    expect(WebStartPage.takeSignedOutPage(), isNull);
    expect(WebStartPage.take().toString(), '/patient/12?tab=data');
    expect(WebStartPage.take(), isNull);
  });

  test('a group opened from a shared link is kept for home, on the web only',
      () {
    WebStartPage.remember('/group/8?fbclid=1', web: false);
    expect(WebStartPage.isSet, isFalse);
    WebStartPage.remember('/group/8?fbclid=1', web: true);
    expect(WebStartPage.takeSignedOutPage(), isNull);
    expect(WebStartPage.take()?.pathSegments, ['group', '8']);
  });

  test('home, the first-run pages and phones start as before', () {
    for (final start in ['/', '/home', '/welcome', '/onboarding', '/?a=1']) {
      WebStartPage.remember(start, web: true);
      expect(WebStartPage.isSet, isFalse, reason: start);
    }
    WebStartPage.remember('/patient/12', web: false);
    expect(WebStartPage.isSet, isFalse);
  });

  test('register opens signed out, never over home', () {
    WebStartPage.remember('/register?x=1', web: true);
    expect(WebStartPage.takeSignedOutPage(), AppRoutes.register);
    WebStartPage.remember('/register', web: true);
    expect(WebStartPage.take(), isNull);
  });

  testWidgets('the address bar follows pages, tabs and going back', (
    tester,
  ) async {
    final reported = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.navigation,
      (call) async {
        if (call.method == 'routeInformationUpdated') {
          reported.add('${(call.arguments as Map)['uri']}');
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.navigation,
        null,
      ),
    );
    final nav = GlobalKey<NavigatorState>();
    late BuildContext file;
    Route<void> page(String address, {bool isFile = false}) => WebAddress.tag(
          MaterialPageRoute<void>(
            builder: (context) {
              if (isFile) file = context;
              return const SizedBox();
            },
          ),
          address,
        );
    WebStartPage.remember('/patient/12', web: true);
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        navigatorObservers: [WebUrlRouteObserver(enabled: true)],
        onGenerateRoute: (_) => page('/home'),
        initialRoute: '/home',
      ),
    );
    await tester.pumpAndSettle();
    expect(reported.last, '/patient/12', reason: 'still starting');
    WebStartPage.take();

    nav.currentState!.push(page('/patient/12', isFile: true));
    await tester.pumpAndSettle();
    expect(reported.last, '/patient/12');
    WebAddress.update(file, '/patient/12?tab=labs', web: true);
    await tester.pump();
    expect(reported.last, '/patient/12?tab=labs');
    nav.currentState!.push(page('/patient/12/labs'));
    await tester.pumpAndSettle();
    nav.currentState!.pop();
    await tester.pumpAndSettle();
    expect(reported.last, '/patient/12?tab=labs');
    nav.currentState!.pop();
    await tester.pumpAndSettle();
    expect(reported.last, '/home');
  });

  testWidgets('a route with its own name still shows its address', (
    tester,
  ) async {
    final reported = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.navigation,
      (call) async {
        if (call.method == 'routeInformationUpdated') {
          reported.add('${(call.arguments as Map)['uri']}');
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.navigation,
        null,
      ),
    );
    final nav = GlobalKey<NavigatorState>();
    // As the real patient route: the navigator reports its name itself.
    Route<void> named(String name, String? address) => WebAddress.tag(
          MaterialPageRoute<void>(
            settings: RouteSettings(name: name),
            builder: (_) => const SizedBox(),
          ),
          address,
        );
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        navigatorObservers: [WebUrlRouteObserver(enabled: true)],
        onGenerateRoute: (_) => named('/home', null),
        initialRoute: '/home',
      ),
    );
    await tester.pumpAndSettle();
    nav.currentState!.push(named(AppRoutes.patientSections, '/patient/19'));
    await tester.pumpAndSettle();
    expect(reported, contains(AppRoutes.patientSections));
    expect(reported.last, '/patient/19');

    // A page without a name (Review) keeps the file's address, and so does
    // coming back.
    nav.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const SizedBox()),
    );
    await tester.pumpAndSettle();
    expect(reported.last, '/patient/19');
    nav.currentState!.pop();
    await tester.pumpAndSettle();
    expect(reported.last, '/patient/19');
    nav.currentState!.pop();
    await tester.pumpAndSettle();
    expect(reported.last, '/home');
  });

  test('a page opened by its link belongs under a page of the app', () {
    const parents = {
      '/patient/12': AppRoutes.patients,
      '/patient/12/comments': AppRoutes.patients,
      '/consultation/3': AppRoutes.consultation,
      '/post/5': AppRoutes.community,
      '/doctor/3': AppRoutes.community,
      '/tool/calculators': WebAddress.calculators,
      '/tool/research-feed': AppRoutes.profile,
      '/changePassword': AppRoutes.profile,
      '/gfrCalculator': WebAddress.calculators,
    };
    for (final MapEntry(key: address, value: parent) in parents.entries) {
      expect(WebAddress.parentOf(address), parent, reason: address);
    }
    for (final address in ['/home', '/patients', '/tool/my-cases-due', '']) {
      expect(WebAddress.parentOf(address), isNull, reason: address);
    }
  });

  test('a page that opens with the one under it is not opened twice', () {
    expect(HomeActions.opensUnder('/patient/12/comments', '/patient/12'), true);
    expect(HomeActions.opensUnder('/study/4', '/myResearch?tab=1'), true);
    expect(HomeActions.opensUnder('/patient/12', '/profile'), false);
  });
}
