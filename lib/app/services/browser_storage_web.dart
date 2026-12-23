import 'package:web/web.dart' as web;

String? readBrowser(String key) => web.window.localStorage.getItem(key);

void writeBrowser(String key, String value) =>
    web.window.localStorage.setItem(key, value);

Map<String, String> readTab(String prefix) {
  final storage = web.window.sessionStorage;
  return {
    for (var i = 0; i < storage.length; i++)
      if (storage.key(i) case final key? when key.startsWith(prefix))
        key: ?storage.getItem(key),
  };
}

void writeTab(String key, String value) =>
    web.window.sessionStorage.setItem(key, value);

void removeTab(String key) => web.window.sessionStorage.removeItem(key);
