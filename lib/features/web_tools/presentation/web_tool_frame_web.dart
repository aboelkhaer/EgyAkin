import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import '../web_tool_navigation.dart';
import 'calculator_look.dart';
import 'web_tool_frame.dart' show WebToolHistory;

/// Web app: the page in an iframe inside the content area.
///
/// The page and the app share an origin, so the iframe follows `egyakin://`
/// links by posting `{"egyakin_link": "egyakin://..."}` to the parent; an
/// expired code is reported the same way (`{"egyakin_tool": "expired"}`), and
/// so is Escape pressed on a page with nothing open (`"back"`).
Widget buildWebToolFrame({
  required String url,
  required bool isDark,
  required VoidCallback onLoaded,
  required VoidCallback onLeaving,
  required WebToolHistory history,
  required VoidCallback onCodeExpired,
  required void Function({bool offline}) onFailed,
  required ValueChanged<Uri> onAppLink,
  bool calculatorLook = false,
}) =>
    _WebToolIframe(
      key: ValueKey(url),
      url: url,
      onLoaded: onLoaded,
      onLeaving: onLeaving,
      history: history,
      onCodeExpired: onCodeExpired,
      onAppLink: onAppLink,
    );

class _WebToolIframe extends StatefulWidget {
  const _WebToolIframe({
    super.key,
    required this.url,
    required this.onLoaded,
    required this.onLeaving,
    required this.history,
    required this.onCodeExpired,
    required this.onAppLink,
  });

  final String url;
  final VoidCallback onLoaded;
  final VoidCallback onLeaving;
  final WebToolHistory history;
  final VoidCallback onCodeExpired;
  final ValueChanged<Uri> onAppLink;

  @override
  State<_WebToolIframe> createState() => _WebToolIframeState();
}

class _WebToolIframeState extends State<_WebToolIframe> {
  static int _nextId = 0;
  late final String _viewType = 'egyakin-tool-${_nextId++}';
  late final JSFunction _onMessage = _handleMessage.toJS;
  late final JSFunction _onClick = _handleClick.toJS;
  late final JSFunction _onPageHide =
      ((web.Event _) => _pageHidden()).toJS;
  final WebToolTrail _trail = WebToolTrail();

  /// The page of the last link the doctor clicked.
  String? _clicked;

  @override
  void initState() {
    super.initState();
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int _) {
      final frame = web.HTMLIFrameElement()
        ..src = widget.url
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%';
      frame.addEventListener('load', ((web.Event _) => _loaded(frame)).toJS);
      return frame;
    });
    web.window.addEventListener('message', _onMessage);
  }

  void _loaded(web.HTMLIFrameElement frame) {
    if (!mounted) return;
    try {
      final document = frame.contentWindow?.document;
      if (document != null &&
          document.querySelector('.calc-page') != null &&
          document.getElementById(calculatorLookId) == null) {
        final style = document.createElement('style')
          ..id = calculatorLookId
          ..textContent = calculatorLookCss;
        document.head?.append(style);
      }
    } catch (_) {
      // Another address keeps its own look.
    }
    widget.onLoaded();
    try {
      // The page is of this address, so it can be read. A new page is a new
      // window: listen on each one.
      final page = frame.contentWindow;
      if (page == null) return;
      page.addEventListener('pagehide', _onPageHide);
      page.document.addEventListener('click', _onClick);
      _clicked = null;
      _trail.loaded(page.location.href);
      widget.history.update(
        canGoBack: _trail.canGoBack,
        back: () => page.history.back(),
      );
    } catch (_) {
      // Another address: Back leaves the tool, as before.
    }
  }

  void _handleClick(web.Event event) {
    // No `isA`: the page's elements belong to another window.
    final link = (event.target as web.Element?)?.closest('a[href]');
    _clicked = link == null ? null : (link as web.HTMLAnchorElement).href;
  }

  /// The next page is on its way; a download never gets here. The browser
  /// keeps the old page on screen until then, so a filter of the same page
  /// changes without a cover.
  void _pageHidden() {
    final to = _clicked;
    if (mounted && to != null && isOtherToolPage(_trail.current, to)) {
      widget.onLeaving();
    }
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
    // Escape inside the page, which the app itself does not hear.
    if (data['egyakin_tool'] == 'back' &&
        mounted &&
        (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  void dispose() {
    web.window.removeEventListener('message', _onMessage);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HtmlElementView(viewType: _viewType);
}
