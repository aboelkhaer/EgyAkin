import 'package:flutter/widgets.dart';

import 'web_tool_frame_native.dart'
    if (dart.library.js_interop) 'web_tool_frame_web.dart' as impl;

/// Goes back inside the tool: from a calculator to the list of calculators.
/// The frame fills it in; the screen's back button uses it.
class WebToolHistory extends ChangeNotifier {
  VoidCallback? _back;
  bool _canGoBack = false;

  /// Closes the keyboard of the page on screen.
  VoidCallback? closeKeyboard;

  bool get canGoBack => _canGoBack;

  /// The frame, when it is ready and each time its page changes.
  void update({required bool canGoBack, required VoidCallback back}) {
    _back = back;
    if (_canGoBack == canGoBack) return;
    _canGoBack = canGoBack;
    notifyListeners();
  }

  /// The frame is gone (another try, an error): there is nothing to go back
  /// in.
  void clear() {
    _back = null;
    closeKeyboard = null;
    _canGoBack = false;
  }

  void goBack() {
    if (_canGoBack) _back?.call();
  }
}

/// The page itself, under the app's own bar. Phones and desktop builds use a
/// web view; the web app uses an iframe inside the content area (same
/// origin), so the sidebar stays and nothing opens in a new tab.
class WebToolFrame extends StatelessWidget {
  const WebToolFrame({
    super.key,
    required this.url,
    required this.isDark,
    required this.onLoaded,
    required this.onLeaving,
    required this.history,
    required this.onCodeExpired,
    required this.onFailed,
    required this.onAppLink,
    this.calculatorLook = false,
  });

  final String url;
  final bool isDark;

  /// A page of the tool is there, the first one or a later one.
  final VoidCallback onLoaded;

  /// The tool goes from the page on screen to another of its pages, e.g.
  /// from the list to a calculator; [onLoaded] follows.
  final VoidCallback onLeaving;
  final WebToolHistory history;
  final VoidCallback onCodeExpired;
  final void Function({bool offline}) onFailed;

  /// An `egyakin://` link the page asked to open.
  final ValueChanged<Uri> onAppLink;

  /// The page is a calculator, drawn in the app's look.
  final bool calculatorLook;

  @override
  Widget build(BuildContext context) => impl.buildWebToolFrame(
        url: url,
        isDark: isDark,
        onLoaded: onLoaded,
        onLeaving: onLeaving,
        history: history,
        onCodeExpired: onCodeExpired,
        onFailed: onFailed,
        onAppLink: onAppLink,
        calculatorLook: calculatorLook,
      );
}
