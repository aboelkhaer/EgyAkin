import 'package:egy_akin/app/services/session_vault.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A phone's secure storage that can be broken in the ways real ones are.
class FakeSecretStore implements SecretStore {
  final values = <String, String>{};
  bool readsFail = false;
  bool writesFail = false;
  bool deletesFail = false;

  /// A reset makes it work again, as with a lost Android key.
  bool resetHelps = false;

  @override
  Future<String?> read(String key) async {
    if (readsFail) throw Exception('read');
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    if (writesFail) throw Exception('write');
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    if (deletesFail) throw Exception('delete');
    values.remove(key);
  }

  @override
  Future<Map<String, String>> readAll() async => {...values};

  @override
  Future<void> reset() async {
    values.clear();
    if (resetHelps) readsFail = writesFail = deletesFail = false;
  }
}

void main() {
  const token = AppLocalStrings.keyToken;
  const profile = '{"id":7,"name":"Mona"}';

  late SharedPreferences settings;
  late FakeSecretStore store;
  late int freshInstalls;

  /// What the phone does at every start of the app.
  AppPreferences start() => AppPreferences(
    settings,
    vault: SessionVault(settings, store, onFreshInstall: () => freshInstalls++),
  );

  /// The session [app] finds, and then the time to finish what a start does
  /// beside it.
  Future<String?> session(AppPreferences app) async {
    final found = await app.getString(token);
    await pumpEventQueue();
    return found;
  }

  Future<void> phoneWith(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    settings = await SharedPreferences.getInstance();
  }

  setUp(() async {
    store = FakeSecretStore();
    freshInstalls = 0;
    // As the version in the stores leaves it.
    await phoneWith({token: 'session-1', AppLocalStrings.doctorData: profile});
  });

  test(
    'an update keeps the doctor signed in and ends the plain copy',
    () async {
      var app = start();
      expect(await session(app), 'session-1');
      expect((await app.getDoctorData())!.id, 7);
      // Not removed yet: this start cannot know the phone kept the copy.
      expect(settings.getString(token), 'session-1');

      app = start();
      expect(await session(app), 'session-1');
      expect((await app.getDoctorData())!.id, 7);
      expect(settings.containsKey(token), isFalse);
      expect(settings.containsKey(AppLocalStrings.doctorData), isFalse);

      expect(await session(start()), 'session-1');
      expect(freshInstalls, 0);
    },
  );

  test('a phone that loses what it was given keeps the plain copy', () async {
    expect(await session(start()), 'session-1');
    for (var i = 0; i < 3; i++) {
      store.values.clear();
      expect(await session(start()), 'session-1');
      expect(settings.getString(token), 'session-1');
    }
  });

  test('secure storage that never works leaves everything as it was', () async {
    store.readsFail = store.writesFail = store.deletesFail = true;
    for (var i = 0; i < 3; i++) {
      final app = start();
      expect(await session(app), 'session-1');
      expect((await app.getDoctorData())!.id, 7);
    }
    final app = start();
    await app.setData(token, 'session-2');
    expect(await session(start()), 'session-2');
    await start().removeDoctorData();
    expect(await session(start()), '');
  });

  test('a new sign-in and a sign-out survive a restart', () async {
    await session(start());
    var app = start();
    await app.setData(token, 'session-2');
    expect(settings.containsKey(token), isFalse);
    expect(await session(app), 'session-2');
    app = start();
    expect(await session(app), 'session-2');
    await app.removeDoctorData();
    expect(await session(app), '');
    expect(await session(start()), '');
    expect(await start().getDoctorData(), isNull);
  });

  test('a sign-in during the first start wins over the old copy', () async {
    final app = start();
    await app.setData(token, 'session-2');
    expect(await session(start()), 'session-2');
    expect(await session(start()), 'session-2');
  });

  test('a delete the phone refuses does not bring the session back', () async {
    await session(start());
    final app = start();
    await session(app);
    store.deletesFail = true;
    await app.removeDoctorData();
    expect(store.values[token], 'session-1');
    expect(await session(start()), '');
    store.deletesFail = false;
    expect(await session(start()), '');
    expect(store.values.containsKey(token), isFalse);
  });

  test('a sign-in after a refused delete is not hidden by it', () async {
    await session(start());
    store.deletesFail = true;
    await start().removeDoctorData();
    store.writesFail = true;
    await start().setData(token, 'session-2');
    store.writesFail = false;
    expect(await session(start()), 'session-2');
    expect(await session(start()), 'session-2');
  });

  test('a read that fails is asked again, not taken as signed out', () async {
    await session(start());
    await session(start());
    final app = start();
    store.readsFail = true;
    expect(await session(app), '');
    store.readsFail = false;
    expect(await session(app), 'session-1');
  });

  test('a lost Android key: the next sign-in works and is encrypted', () async {
    await session(start());
    await session(start());
    store
      ..readsFail = true
      ..writesFail = true
      ..deletesFail = true
      ..resetHelps = true;
    await start().setData(token, 'session-2');
    expect(await session(start()), 'session-2');
    expect(settings.containsKey(token), isFalse);
    expect(store.values[token], 'session-2');
  });

  test('deleting and installing the app again signs out', () async {
    store.values.addAll({token: 'someone-else', 'other': 'x'});
    await phoneWith({});
    expect(await session(start()), '');
    expect(store.values.containsKey(token), isFalse);
    expect(freshInstalls, 1);
    expect(await session(start()), '');
    expect(freshInstalls, 1);
  });

  test('calls at the same time do not overtake each other', () async {
    final app = start();
    final calls = [
      app.setData(token, 'a'),
      app.removeData(token),
      app.setData(token, 'b'),
      app.removeData(token),
    ];
    final last = app.getString(token);
    await Future.wait(calls);
    expect(await last, '');
    expect(await session(start()), '');
  });

  test('the background isolate reads, and moves nothing', () async {
    Future<String?> peek() => SessionVault.peek(settings, token, store: store);
    // A push before the updated app was opened for the first time.
    expect(await peek(), 'session-1');
    expect(store.values, isEmpty);
    await session(start());
    expect(await peek(), 'session-1');
    final app = start();
    await session(app);
    expect(await peek(), 'session-1');
    store.readsFail = true;
    expect(await peek(), isNull);
    store.readsFail = false;
    await app.removeDoctorData();
    expect(await peek(), isNull);
  });
}
