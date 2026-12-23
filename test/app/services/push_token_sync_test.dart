import 'package:egy_akin/app/services/push_token_sync.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppPreferences prefs;
  late List<String> sent;
  late String? phoneToken;
  late DateTime now;
  Future<void> Function(String)? onSend;

  PushTokenSync build({bool enabled = true}) => PushTokenSync(
    preferences: prefs,
    readToken: () async => phoneToken,
    send: (token) async {
      sent.add(token);
      await onSend?.call(token);
    },
    enabled: enabled,
    now: () => now,
  );

  Future<void> signIn(int id, String session) async {
    await prefs.setData(AppLocalStrings.keyToken, session);
    await prefs.setDoctorData(DoctorModel(id: id));
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = AppPreferences(await SharedPreferences.getInstance());
    sent = [];
    phoneToken = 'push-a';
    now = DateTime(2026, 12, 23);
    onSend = null;
  });

  test('sends once, then only a changed token', () async {
    await signIn(5, 'session');
    final sync = build();
    await sync.sync();
    await sync.sync();
    expect(sent, ['push-a']);

    await sync.sync(changedTo: 'push-b');
    phoneToken = 'push-b';
    await sync.sync();
    expect(sent, ['push-a', 'push-b']);
  });

  test('sends the same token again after a week', () async {
    await signIn(5, 'session');
    final sync = build();
    await sync.sync();
    now = now.add(const Duration(days: 6));
    await sync.sync();
    expect(sent, hasLength(1));
    now = now.add(const Duration(days: 1));
    await sync.sync();
    expect(sent, hasLength(2));
  });

  test('a failed send is tried again', () async {
    await signIn(5, 'session');
    final sync = build();
    onSend = (_) async => throw Exception('offline');
    await sync.sync();
    onSend = null;
    await sync.sync();
    expect(sent, hasLength(2));
  });

  test('the next doctor on the phone sends it for themselves', () async {
    await signIn(5, 'session');
    await build().sync();
    await prefs.removeDoctorData();
    await signIn(6, 'other');
    await build().sync();
    expect(sent, hasLength(2));
  });

  test('a sign-out while sending is not recorded as sent', () async {
    await signIn(5, 'session');
    onSend = (_) => prefs.removeDoctorData();
    await build().sync();
    expect(await prefs.getString(AppLocalStrings.lastSentPushToken), '');
  });

  test('two at once send one', () async {
    await signIn(5, 'session');
    final gate = Completer<void>();
    onSend = (_) => gate.future;
    final sync = build();
    final first = sync.sync();
    await sync.sync();
    gate.complete();
    await first;
    expect(sent, hasLength(1));
  });

  test('sends nothing signed out, without a token, or on web', () async {
    await build().sync();
    await signIn(5, 'session');
    phoneToken = 'No fcmToken';
    await build().sync();
    phoneToken = null;
    await build().sync();
    phoneToken = 'push-a';
    await build(enabled: false).sync();
    expect(sent, isEmpty);
  });
}
