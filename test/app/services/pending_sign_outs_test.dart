import 'dart:convert';

import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/app/services/pending_sign_outs.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SignOut extends Fake implements SignOutUsecase {
  _SignOut(this.answer);

  final Either<Failure, SignOutModelResponse> answer;

  @override
  Future<Either<Failure, SignOutModelResponse>> execute(NoParams input) async =>
      answer;
}

class _Connection extends NetworkInfo {
  final changes = StreamController<bool>.broadcast();

  @override
  Future<bool> get isConnected async => false;

  @override
  Stream<bool> get onConnectivityChanged => changes.stream;
}

void main() {
  late SharedPreferences storage;
  late AppPreferences prefs;
  late _Connection connection;
  late List<String> sent;
  int? status;

  PendingSignOuts build() => PendingSignOuts(
    preferences: prefs,
    connection: connection,
    send: (token) async {
      sent.add(token);
      return status;
    },
  );

  _SignOut fails(int code) => _SignOut(Left(Failure(code, 'x')));
  List<dynamic>? kept() {
    final stored = storage.getString(AppLocalStrings.pendingSignOuts);
    return stored == null ? null : jsonDecode(stored) as List;
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      AppLocalStrings.keyToken: 'old-session',
    });
    storage = await SharedPreferences.getInstance();
    prefs = AppPreferences(storage);
    connection = _Connection();
    sent = [];
    status = 200;
  });

  test('a sign-out the server answered is not kept', () async {
    await build().signOut(_SignOut(const Right(SignOutModelResponse())));
    expect(kept(), isNull);
    await build().signOut(fails(403));
    expect(kept(), isNull);
  });

  test('an offline sign-out is sent with the old session later', () async {
    await build().signOut(fails(ResponseCode.noInternetConnection));
    await prefs.removeDoctorData();
    expect(kept(), ['old-session']);

    // The next app start.
    await build().flush();
    expect(sent, ['old-session']);
    expect(kept(), isNull);
  });

  test('it stays until the server answers', () async {
    final pending = build();
    await pending.signOut(fails(500));
    status = null;
    await pending.flush();
    status = 503;
    await pending.flush();
    expect(kept(), ['old-session']);
    status = 401;
    await pending.flush();
    expect(kept(), isNull);
  });

  test('it goes out when the connection is back', () async {
    await build().signOut(fails(ResponseCode.connectTimeout));
    connection.changes.add(false);
    await pumpEventQueue();
    expect(sent, isEmpty);
    connection.changes.add(true);
    await pumpEventQueue();
    expect(sent, ['old-session']);
    expect(connection.changes.hasListener, isFalse);
  });
}
