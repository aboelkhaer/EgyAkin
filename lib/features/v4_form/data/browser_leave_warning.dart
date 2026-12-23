import 'browser_leave_warning_stub.dart'
    if (dart.library.js_interop) 'browser_leave_warning_web.dart' as impl;

/// Web only: the browser asks "Leave site?" before the tab closes, refreshes
/// or goes to another site while [ask] says there is something to lose. Does
/// nothing in the iOS and Android apps.
class BrowserLeaveWarning {
  BrowserLeaveWarning(bool Function() ask) : _remove = impl.warnOnLeave(ask);

  final void Function() _remove;

  void dispose() => _remove();
}
