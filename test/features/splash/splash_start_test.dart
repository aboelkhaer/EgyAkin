import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:egy_akin/app/services/site_arrival.dart';
import 'package:egy_akin/app/shared/functions/store_version_lookup.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Settings implements SplashRepository {
  _Settings(this.answer);

  final GetAppSettingsModelResponse? answer;
  int calls = 0;

  @override
  Future<Either<Failure, GetAppSettingsModelResponse>> getAppSettings() async {
    calls++;
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return answer == null
        ? Left(Failure(ResponseCode.internalServerError, 'down'))
        : Right(answer!);
  }
}

class _Network implements NetworkInfo {
  _Network(this.online);

  bool online;

  @override
  Future<bool> get isConnected async => online;

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

const _open = GetAppSettingsModelResponse(appFreeze: false, forceUpdate: false);

/// The store has [version]; it answers after [after].
void _store(String? version, Duration after) {
  StoreVersionLookup.testAnswer = () async {
    await Future<void>.delayed(after);
    return version == null
        ? null
        : StoreVersionInfo(version: version, storeUrl: 'https://store');
  };
}

/// Opens the app on the splash screen; every other route is a page that shows
/// its own name.
Future<void> _start(
  WidgetTester tester,
  _Settings settings, {
  bool online = true,
}) async {
  await sl.reset();
  sl.registerSingleton<AppPreferences>(
    AppPreferences(await SharedPreferences.getInstance()),
  );
  sl.registerSingleton<NetworkInfo>(_Network(online));
  addTearDown(sl.reset);
  addTearDown(() => StoreVersionLookup.testAnswer = null);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          navigatorKey: navigatorKey,
          home: BlocProvider(
            create: (_) =>
                SplashCubit(GetAppSettingsUsecase(settings))..loadData(),
            child: const SplashScreen(),
          ),
          onGenerateRoute: (route) => MaterialPageRoute<void>(
            settings: route,
            builder: (_) => Scaffold(body: Text('page ${route.name}')),
          ),
        ),
      ),
    ),
  );
}

/// Lets the app run for [ms], in small steps so chained waits can follow.
Future<void> _run(WidgetTester tester, int ms) async {
  for (var i = 0; i < ms; i += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

final _page = find.textContaining('page /');
final _dialog = find.byKey(const ValueKey('force-update-dialog'));

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      AppLocalStrings.isWelcomed: true,
      AppLocalStrings.keyToken: 't',
    });
    PackageInfo.setMockInitialValues(
      appName: 'EGYAKIN',
      packageName: 'com.example',
      version: '2.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    // No link opened the app.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.llfbandit.app_links/messages'),
          (_) async => null,
        );
  });

  const android = TargetPlatformVariant({TargetPlatform.android});

  testWidgets('opens as soon as settings and store answer', (tester) async {
    _store('2.0.0', const Duration(milliseconds: 500));
    await _start(tester, _Settings(_open));
    await _run(tester, 400);
    expect(_page, findsNothing);
    // The link the app was opened with is read by the app, not by this test:
    // that wait ends by itself after two seconds.
    await _run(tester, 2400);
    expect(_page, findsOneWidget);
    expect(_dialog, findsNothing);
  }, variant: android);

  testWidgets('a silent store holds the app three seconds, and still asks '
      'for the update when it answers', (tester) async {
    _store('3.0.0', const Duration(seconds: 8));
    await _start(tester, _Settings(_open));
    await _run(tester, 2900);
    expect(_page, findsNothing);
    await _run(tester, 2800);
    expect(_page, findsOneWidget);
    expect(_dialog, findsNothing);
    await _run(tester, 3000);
    expect(_dialog, findsOneWidget);
  }, variant: android);

  testWidgets('a newer store version stops the app at once', (tester) async {
    _store('3.0.0', const Duration(seconds: 1));
    await _start(tester, _Settings(_open));
    await _run(tester, 1500);
    expect(_dialog, findsOneWidget);
    await _run(tester, 6000);
    expect(_page, findsNothing);
  }, variant: android);

  testWidgets('forced by the server: waits for the store, however long', (
    tester,
  ) async {
    _store('3.0.0', const Duration(seconds: 8));
    await _start(tester, _Settings(_open.copyWith(forceUpdate: true)));
    await _run(tester, 7000);
    expect(_page, findsNothing);
    await _run(tester, 2000);
    expect(_dialog, findsOneWidget);
    expect(_page, findsNothing);
  }, variant: android);

  testWidgets('forced by the server but the store never says: opens', (
    tester,
  ) async {
    _store(null, const Duration(seconds: 4));
    await _start(tester, _Settings(_open.copyWith(forceUpdate: true)));
    await _run(tester, 12000);
    expect(_page, findsOneWidget);
    expect(_dialog, findsNothing);
  }, variant: android);

  testWidgets('no answer about the settings: opens', (tester) async {
    _store('2.0.0', Duration.zero);
    await _start(tester, _Settings(null));
    await _run(tester, 3000);
    expect(_page, findsOneWidget);
  }, variant: android);

  testWidgets('a closed app stays closed', (tester) async {
    _store('2.0.0', Duration.zero);
    await _start(tester, _Settings(_open.copyWith(appFreeze: true)));
    await _run(tester, 6000);
    expect(_page, findsNothing);
  }, variant: android);

  testWidgets('no connection: stays on the splash screen', (tester) async {
    _store(null, Duration.zero);
    await _start(tester, _Settings(null), online: false);
    await _run(tester, 6000);
    expect(_page, findsNothing);
    // Back online: it goes on by itself.
    (sl<NetworkInfo>() as _Network).online = true;
    await _run(tester, 5000);
    expect(_page, findsOneWidget);
  }, variant: android);

  testWidgets('asks for the settings once', (tester) async {
    _store('2.0.0', Duration.zero);
    final settings = _Settings(_open);
    await _start(tester, settings);
    expect(settings.calls, 1);
    await _run(tester, 4000);
    expect(settings.calls, 1);
  }, variant: android);

  testWidgets('a visitor from the website goes to sign-in, without the slides', (
    tester,
  ) async {
    _store('2.0.0', Duration.zero);
    SharedPreferences.setMockInitialValues({});
    await _start(tester, _Settings(_open));
    await _run(tester, 4000);
    expect(find.text('page ${AppRoutes.welcome}'), findsOneWidget);

    SiteArrival.read(
      Uri.parse('https://egyakin.com/app/?lang=ar&from=site'),
      web: true,
    );
    addTearDown(() => SiteArrival.read(Uri(), web: true));
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SizedBox());
    await _start(tester, _Settings(_open));
    await _run(tester, 4000);
    expect(find.text('page ${AppRoutes.signIn}'), findsOneWidget);
  }, variant: android);
}
