import 'browser_download_stub.dart'
    if (dart.library.js_interop) 'browser_download_web.dart' as impl;

/// Web only: saves [url] (a blob or same-origin URL) through the browser's
/// downloads, named [fileName].
void downloadInBrowser(String url, {required String fileName}) =>
    impl.downloadInBrowser(url, fileName: fileName);

/// Web only: opens [url] in a new browser tab.
void openInNewTab(String url) => impl.openInNewTab(url);

/// Web only: shows [url] in a new tab when the browser can display it (PDF,
/// images, text) and downloads it otherwise.
void openOrDownloadInBrowser(
  String url, {
  required String fileName,
  String? mimeType,
}) {
  final type = (mimeType ?? '').toLowerCase();
  final name = fileName.toLowerCase();
  final viewable = type.contains('pdf') ||
      type.startsWith('image/') ||
      type.startsWith('text/') ||
      name.endsWith('.pdf');
  if (viewable) {
    openInNewTab(url);
  } else {
    downloadInBrowser(url, fileName: fileName);
  }
}
