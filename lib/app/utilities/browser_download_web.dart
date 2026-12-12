import 'package:web/web.dart' as web;

void downloadInBrowser(String url, {required String fileName}) {
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = fileName
    ..style.display = 'none';
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
}

void openInNewTab(String url) {
  web.window.open(url, '_blank', 'noopener');
}
