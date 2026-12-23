import 'dart:convert';

import 'package:dartz/dartz.dart' show Either, Right;
import 'package:egy_akin/app/services/doctor_leftovers.dart';
import 'package:egy_akin/app/services/session_vault.dart';
import 'package:egy_akin/app/shared/functions/store_version_lookup.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The phone's secure storage. [wait] is how long each call takes; null means
/// that it never answers, which the vault cuts off as on a real phone.
class _SecureStorage implements SecretStore {
  final values = <String, String>{};
  Duration? wait = const Duration(milliseconds: 60);

  Future<T> _answer<T>(T Function() work) async {
    final wait = this.wait;
    if (wait == null) {
      await Future<void>.delayed(const Duration(seconds: 4));
      throw TimeoutException('secure storage');
    }
    await Future<void>.delayed(wait);
    return work();
  }

  @override
  Future<String?> read(String key) => _answer(() => values[key]);

  @override
  Future<void> write(String key, String value) =>
      _answer(() => values[key] = value);

  @override
  Future<void> delete(String key) => _answer(() => values.remove(key));

  @override
  Future<Map<String, String>> readAll() => _answer(() => {...values});

  @override
  Future<void> reset() => _answer(values.clear);
}

class _Settings implements SplashRepository {
  @override
  Future<Either<Failure, GetAppSettingsModelResponse>> getAppSettings() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return const Right(
      GetAppSettingsModelResponse(appFreeze: false, forceUpdate: false),
    );
  }
}

class _Network implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

/// The first starts after the app was updated from the version in the stores:
/// the session it left in plain text, the encrypted store of this version and
/// the short start-up, together.
void main() {
  const token = AppLocalStrings.keyToken;
  const android = TargetPlatformVariant({TargetPlatform.android});

  /// What else it may have left, none of it for the encrypted store.
  const others = {
    'selected_language': 'ar',
    AppLocalStrings.gfrCalculatorHistory: '[]',
    AppLocalStrings.permissions: '["a"]',
    'chat_pending_sends_v1': '{}',
    'v4_ai_draft_45': '9',
  };

  late SharedPreferences settings;
  late _SecureStorage storage;

  setUp(() async {
    storage = _SecureStorage();
    // As that version writes it.
    SharedPreferences.setMockInitialValues({
      AppLocalStrings.isWelcomed: true,
      token: 'session-1',
      AppLocalStrings.doctorData: jsonEncode(
        const DoctorModel(id: 7, firstName: 'Mona').toJson(),
      ),
      ...others,
    });
    settings = await SharedPreferences.getInstance();
    PackageInfo.setMockInitialValues(
      appName: 'EGYAKIN',
      packageName: 'com.example',
      version: '2.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    StoreVersionLookup.testAnswer = () async =>
        const StoreVersionInfo(version: '2.0.0', storeUrl: 'https://store');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.llfbandit.app_links/messages'),
          (_) async => null,
        );
  });
  tearDown(() => StoreVersionLookup.testAnswer = null);

  /// One start of the app; answers with the page it opened and after how long.
  Future<(String, int)> start(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await sl.reset();
    addTearDown(sl.reset);
    sl.registerSingleton<AppPreferences>(
      AppPreferences(settings, vault: SessionVault(settings, storage)),
    );
    sl.registerSingleton<NetworkInfo>(_Network());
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
                  SplashCubit(GetAppSettingsUsecase(_Settings()))..loadData(),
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
    final page = find.textContaining('page /');
    var ms = 0;
    while (page.evaluate().isEmpty && ms < 30000) {
      await tester.pump(const Duration(milliseconds: 50));
      ms += 50;
    }
    final name = page.evaluate().isEmpty
        ? 'splash'
        : (page.evaluate().single.widget as Text).data!.substring(5);
    // What was started beside the splash screen ends here.
    for (var i = 0; i < 600; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    return (name, ms);
  }

  Future<int?> doctor(WidgetTester tester) async {
    int? id;
    unawaited(sl<AppPreferences>().getDoctorData().then((d) => id = d?.id));
    for (var i = 0; i < 200; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    return id;
  }

  testWidgets('the doctor stays signed in, start after start, and the plain '
      'copy goes', (tester) async {
    for (var i = 1; i <= 4; i++) {
      final (page, ms) = await start(tester);
      debugPrint('start $i: $page after $ms ms');
      expect(page, AppRoutes.home, reason: 'start $i');
      expect(ms, lessThan(3000), reason: 'start $i');
      expect(await doctor(tester), 7, reason: 'start $i');
    }
    expect(storage.values[token], 'session-1');
    expect(settings.containsKey(token), isFalse);
    expect(settings.containsKey(AppLocalStrings.doctorData), isFalse);
    // The first check of whose they are takes them for this doctor's.
    await DoctorLeftovers.claim(settings, 7);
    for (final e in others.entries) {
      expect(settings.get(e.key), e.value, reason: e.key);
    }
  }, variant: android);

  testWidgets('secure storage that never answers neither signs out nor holds '
      'the start', (tester) async {
    storage.wait = null;
    for (var i = 1; i <= 3; i++) {
      final (page, ms) = await start(tester);
      debugPrint('start $i: $page after $ms ms');
      expect(page, AppRoutes.home, reason: 'start $i');
      expect(ms, lessThan(3000), reason: 'start $i');
      expect(await doctor(tester), 7, reason: 'start $i');
    }
    expect(settings.getString(token), 'session-1');
  }, variant: android);

  testWidgets('storage that starts to work later takes the session over', (
    tester,
  ) async {
    storage.wait = null;
    await start(tester);
    storage.wait = const Duration(milliseconds: 60);
    for (var i = 1; i <= 3; i++) {
      expect((await start(tester)).$1, AppRoutes.home, reason: 'start $i');
    }
    expect(storage.values[token], 'session-1');
    expect(settings.containsKey(token), isFalse);
  }, variant: android);
}
