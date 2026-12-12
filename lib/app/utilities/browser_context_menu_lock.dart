import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Turns the browser's own right-click menu off while any screen with its own
/// right-click menu is mounted. Screens can be stacked, so it is counted.
abstract final class BrowserContextMenuLock {
  static int _holders = 0;

  static void acquire() {
    if (kIsWeb && _holders++ == 0) {
      unawaited(BrowserContextMenu.disableContextMenu());
    }
  }

  static void release() {
    if (kIsWeb && --_holders == 0) {
      unawaited(BrowserContextMenu.enableContextMenu());
    }
  }
}
