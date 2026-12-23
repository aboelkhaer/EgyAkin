import 'package:egy_akin/app/services/idle_session.dart';
import 'package:egy_akin/app/services/idle_sign_out.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DateTime now;
  String? stored;
  late int writes;
  late int signOuts;
  bool signedIn = true;

  /// Each tab has its own; the browser's storage is one.
  IdleSession tab() => IdleSession(
    read: () => stored,
    write: (value) {
      writes++;
      stored = value;
    },
    now: () => now,
  );

  IdleSignOut watcher(IdleSession session) => IdleSignOut(
    session: session,
    isSignedIn: () async => signedIn,
    signOut: () async => signOuts++,
  );

  setUp(() {
    now = DateTime(2026, 12, 23, 9);
    stored = null;
    writes = 0;
    signOuts = 0;
    signedIn = true;
  });

  test('a session from before this version counts as used now', () {
    expect(tab().isOver, isFalse);
  });

  test('it ends after 12 hours, also over a restart', () {
    tab().touch();
    now = now.add(const Duration(hours: 11, minutes: 59));
    expect(tab().isOver, isFalse);
    now = now.add(const Duration(minutes: 1));
    expect(tab().isOver, isTrue);
  });

  test('use in one tab keeps the other, written once a minute', () {
    final a = tab();
    final b = tab()..touch();
    now = now.add(const Duration(hours: 11));
    a
      ..touch()
      ..touch();
    expect(writes, 2);
    now = now.add(const Duration(hours: 11));
    expect(b.isOver, isFalse);
  });

  test('the click after the night signs out, once', () async {
    final session = tab()..touch();
    final watch = watcher(session);
    now = now.add(const Duration(hours: 13));
    watch
      ..used()
      ..used();
    await pumpEventQueue();
    expect(signOuts, 1);
    await watch.check();
    expect(signOuts, 1);
  });

  test('on the sign-in screen there is nothing to end', () async {
    final session = tab()..touch();
    signedIn = false;
    now = now.add(const Duration(hours: 13));
    watcher(session).used();
    await pumpEventQueue();
    expect(signOuts, 0);
    expect(session.isOver, isFalse);
  });

  test('a browser that blocks storage never signs out', () {
    final session = IdleSession(
      read: () => throw Exception('blocked'),
      write: (_) => throw Exception('blocked'),
      now: () => now,
    )..touch();
    expect(session.isOver, isFalse);
  });
}
