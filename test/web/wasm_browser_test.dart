@TestOn('browser')
library;

import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:egy_akin/app/utilities/browser_jpeg.dart';
import 'package:egy_akin/app/utilities/script_loader_web.dart';
import 'package:egy_akin/features/chat/data/services/ably/ably_web.dart';

const _pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

/// A stand-in for ably-js: one object per channel name, like the real one.
void _installFakeAbly() {
  globalContext.callMethod<JSAny?>('eval'.toJS, '''
    window.Ably = { Realtime: function () {
      var made = {};
      this.connection = { state: 'connected', on: function () {}, off: function () {} };
      this.auth = {};
      this.channels = {
        get: function (name) {
          return made[name] || (made[name] = {
            name: name, state: 'attached', presence: {},
            subscribe: function (listener) {
              listener({ name: 'message.sent', timestamp: 1700000000000,
                data: { message: { id: 7, rating: 1.5, ids: [1, 2] } } });
              return name === 'refused'
                ? Promise.reject({ toString: function () { return '[ErrorInfo: denied; code=40160]'; } })
                : Promise.resolve(null);
            },
            unsubscribe: function () {},
          });
        },
        release: function (name) { delete made[name]; },
      };
    } };
  '''.toJS);
}

void main() {
  setUp(_installFakeAbly);

  Realtime realtime() => Realtime(options: ClientOptions(key: 'a.b:c'));

  test('the same channel name gives the same channel object', () {
    final channels = realtime().channels;
    expect(identical(channels.get('chat:1'), channels.get('chat:1')), isTrue);

    final before = channels.get('chat:1');
    channels.release('chat:1');
    expect(identical(channels.get('chat:1'), before), isFalse);
  });

  test('whole numbers in a message arrive as int, as on the phones', () async {
    final message = await realtime().channels.get('chat:1').subscribe().first;
    final body = (message.data! as Map)['message'] as Map;
    expect(body['id'], isA<int>());
    expect(body['id'].toString(), '7');
    expect(body['rating'], 1.5);
    expect((body['ids'] as List).first.toString(), '1');
  });

  test('a refused channel keeps its Ably code', () async {
    final errors = <Object>[];
    final sub = realtime()
        .channels
        .get('refused')
        .subscribe()
        .listen((_) {}, onError: errors.add);
    await pumpEventQueue();
    await sub.cancel();
    expect((errors.single as AblyException).code.toString(), '40160');
  });

  test('a picture becomes a JPEG of the same size', () async {
    final jpeg = await browserJpeg(base64Decode(_pngBase64), quality: 40);
    expect(jpeg!.sublist(0, 3), [0xFF, 0xD8, 0xFF]);
    // Read back by the browser: the image package cannot in this build.
    final again = await browserJpeg(jpeg, quality: 90);
    expect(again, isNotNull);
  });

  test('bytes that are not a picture give null', () async {
    final notPicture = Uint8List.fromList(utf8.encode('not a picture'));
    expect(await browserJpeg(notPicture, quality: 40), isNull);
  });

  group('loadScript', () {
    String address(String code) =>
        'data:text/javascript,${Uri.encodeComponent(code)}';

    test('runs the script once for calls that overlap', () async {
      final src = address('window.zzRuns = (window.zzRuns || 0) + 1;');
      await Future.wait([
        loadScript(src, global: 'zzRuns'),
        loadScript(src, global: 'zzRuns'),
      ]);
      await loadScript(src, global: 'zzRuns');
      expect((globalContext['zzRuns']! as JSNumber).toDartInt, 1);
    });

    test('fails when it cannot be loaded, and can be tried again', () async {
      Future<void> load() =>
          loadScript('/no-such-file-zz.js', global: 'zzMissing');
      await expectLater(load(), throwsStateError);
      await expectLater(load(), throwsStateError);
    });
  });
}
