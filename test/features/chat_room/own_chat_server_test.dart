import 'package:egy_akin/features/chat_room/presentation/widgets/chat_attachment_image.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const production = 'https://api.egyakin.com';
  const staging = 'https://test.egyakin.com';

  test('the session goes to the server the app talks to', () {
    for (final (url, server, own) in [
      ('https://api.egyakin.com/api/v3/chat/files/1?s=x', production, true),
      ('https://egyakin.com/api/v3/chat/files/1?s=x', production, true),
      ('https://test.egyakin.com/api/v3/chat/files/1', staging, true),
      ('http://127.0.0.1:8000/a', 'http://127.0.0.1:8000', true),
      // Another environment, no encryption, other servers, look-alikes.
      ('https://test.egyakin.com/a', production, false),
      ('https://api.egyakin.com/a', staging, false),
      ('http://api.egyakin.com/a', production, false),
      ('http://127.0.0.1:9000/a', 'http://127.0.0.1:8000', false),
      ('https://example.com/a.jpg', production, false),
      ('https://api.egyakin.com.example.com/a', production, false),
      ('https://notegyakin.com/a', production, false),
      ('https://api.egyakin.com@example.com/a', production, false),
      ('https://api.egyakin.com:444/a', production, false),
      ('/storage/a.jpg', production, false),
      ('', production, false),
    ]) {
      expect(isOwnChatServer(url, server: server), own, reason: '$url $server');
    }
  });

  test('one foreign picture in a gallery leaves the session out', () {
    const headers = {'Authorization': 'Bearer x', 'Accept': '*/*'};
    const own = 'https://test.egyakin.com/a';
    expect(chatHeadersFor([own], headers), headers);
    expect(chatHeadersFor([own, 'https://example.com/b'], headers), {
      'Accept': '*/*',
    });
  });
}
