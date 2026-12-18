import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// Web app: the page in an iframe inside the content area.
///
/// The page and the app share an origin, so the iframe follows `egyakin://`
/// links by posting `{"egyakin_link": "egyakin://..."}` to the parent; an
/// expired code is reported the same way (`{"egyakin_tool": "expired"}`).
Widget buildWebToolFrame({
  required String url,
  required bool isDark,
  required VoidCallback onLoaded,
  required VoidCallback onCodeExpired,
  required void Function({bool offline}) onFailed,
  required ValueChanged<Uri> onAppLink,
}) =>
    _WebToolIframe(
      key: ValueKey(url),
      url: url,
      onLoaded: onLoaded,
      onCodeExpired: onCodeExpired,
      onAppLink: onAppLink,
    );

class _WebToolIframe extends StatefulWidget {
  const _WebToolIframe({
    super.key,
    required this.url,
    required this.onLoaded,
    required this.onCodeExpired,
    required this.onAppLink,
  });

  final String url;
  final VoidCallback onLoaded;
  final VoidCallback onCodeExpired;
  final ValueChanged<Uri> onAppLink;

  @override
  State<_WebToolIframe> createState() => _WebToolIframeState();
}

class _WebToolIframeState extends State<_WebToolIframe> {
  static int _nextId = 0;
  late final String _viewType = 'egyakin-tool-${_nextId++}';
  late final JSFunction _onMessage = _handleMessage.toJS;

  @override
  void initState() {
    super.initState();
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int _) {
      final frame = web.HTMLIFrameElement()
        ..src = widget.url
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%';
      frame.addEventListener('load', ((web.Event _) => widget.onLoaded()).toJS);
      return frame;
    });
    web.window.addEventListener('message', _onMessage);
  }

  void _handleMessage(web.Event event) {
    if (event is! web.MessageEvent) return;
    if (event.origin != Uri.parse(widget.url).origin) return;
    final data = event.data.dartify();
    if (data is! Map) return;
    final link = data['egyakin_link'];
    if (link is String) {
      final uri = Uri.tryParse(link);
      if (uri != null && uri.scheme == 'egyakin') widget.onAppLink(uri);
    }
    if (data['egyakin_tool'] == 'expired') widget.onCodeExpired();
  }

  @override
  void dispose() {
    web.window.removeEventListener('message', _onMessage);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HtmlElementView(viewType: _viewType);
}
