import 'package:flutter/widgets.dart';

import 'web_tool_frame_native.dart'
    if (dart.library.js_interop) 'web_tool_frame_web.dart' as impl;

/// The page itself, under the app's own bar. Phones and desktop builds use a
/// web view; the web app uses an iframe inside the content area (same
/// origin), so the sidebar stays and nothing opens in a new tab.
class WebToolFrame extends StatelessWidget {
  const WebToolFrame({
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

  /// An `egyakin://` link the page asked to open.
  final ValueChanged<Uri> onAppLink;

  @override
  Widget build(BuildContext context) => impl.buildWebToolFrame(
        url: url,
        isDark: isDark,
        onLoaded: onLoaded,
        onCodeExpired: onCodeExpired,
        onFailed: onFailed,
        onAppLink: onAppLink,
      );
}
