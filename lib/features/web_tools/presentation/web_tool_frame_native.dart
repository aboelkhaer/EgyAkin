import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../web_tool_navigation.dart';

Widget buildWebToolFrame({
  required String url,
  required bool isDark,
  required VoidCallback onLoaded,
  required VoidCallback onCodeExpired,
  required void Function({bool offline}) onFailed,
  required ValueChanged<Uri> onAppLink,
}) =>
    _NativeWebToolFrame(
      key: ValueKey(url),
      url: url,
      isDark: isDark,
      onLoaded: onLoaded,
      onCodeExpired: onCodeExpired,
      onFailed: onFailed,
      onAppLink: onAppLink,
    );

class _NativeWebToolFrame extends StatefulWidget {
  const _NativeWebToolFrame({
    super.key,
    required this.url,
    required this.isDark,
    required this.onLoaded,
    required this.onCodeExpired,
    required this.onFailed,
    required this.onAppLink,
  });

  final String url;
  final bool isDark;
  final VoidCallback onLoaded;
  final VoidCallback onCodeExpired;
  final void Function({bool offline}) onFailed;
  final ValueChanged<Uri> onAppLink;

  @override
  State<_NativeWebToolFrame> createState() => _NativeWebToolFrameState();
}

class _NativeWebToolFrameState extends State<_NativeWebToolFrame> {
  late final WebViewController _controller;
  bool _reported = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final uri = Uri.tryParse(request.url);
            switch (webToolNavigation(
              uri,
              tool: Uri.parse(widget.url),
              isMainFrame: request.isMainFrame,
              isIOS: defaultTargetPlatform == TargetPlatform.iOS,
            )) {
              case WebToolNavigation.stay:
                return NavigationDecision.navigate;
              case WebToolNavigation.appLink:
                widget.onAppLink(uri!);
              case WebToolNavigation.external:
                unawaited(_openOutside(uri!));
              case WebToolNavigation.block:
                break;
            }
            return NavigationDecision.prevent;
          },
          onHttpError: (error) {
            if (!_isMainPage(error.request?.uri)) return;
            final status = error.response?.statusCode;
            if (status == 410) {
              _report(widget.onCodeExpired);
            } else if (status != null && status >= 500) {
              _report(() => widget.onFailed());
            }
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == false) return;
            final offline = error.errorType == WebResourceErrorType.hostLookup ||
                error.errorType == WebResourceErrorType.connect ||
                error.errorType == WebResourceErrorType.timeout;
            _report(() => widget.onFailed(offline: offline));
          },
          onPageFinished: (_) {
            if (!_reported) widget.onLoaded();
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  Future<void> _openOutside(Uri uri) async {
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // No app for this link: the tool page stays as it is.
    }
  }

  bool _isMainPage(Uri? uri) {
    if (uri == null) return true;
    final first = Uri.parse(widget.url);
    return uri.host == first.host && uri.path == first.path;
  }

  void _report(VoidCallback callback) {
    if (_reported) return;
    _reported = true;
    callback();
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _controller);
}
