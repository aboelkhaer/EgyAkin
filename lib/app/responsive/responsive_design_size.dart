import 'dart:math' as math;

import 'package:flutter/widgets.dart';

const Size _phoneDesignSize = Size(360, 640);

/// Largest ScreenUtil scale. The widest phones (430pt) scale ~1.19, so every
/// phone keeps the original 360x640 design.
const double _maxScale = 1.2;

/// ScreenUtil's `splitScreenMode` treats shorter windows as this tall.
const double _minDesignHeight = 700;

/// The ScreenUtil design size for a [window]. Phones use 360x640 as before;
/// wider windows get a design size that holds `.w` / `.h` / `.sp` at
/// [_maxScale], instead of growing every size with the window (a 1440px
/// browser window would otherwise draw 14.sp text at 56px).
Size responsiveDesignSize(Size window) {
  if (window.width / _phoneDesignSize.width <= _maxScale) {
    return _phoneDesignSize;
  }
  final height = math.max(window.height, _minDesignHeight);
  return Size(window.width / _maxScale, height / _maxScale);
}
