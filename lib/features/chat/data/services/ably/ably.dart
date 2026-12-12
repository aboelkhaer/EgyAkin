/// ably_flutter on mobile. Its platform channels have no web side, so the
/// browser gets the same API subset on ably-js instead.
library;

export 'package:ably_flutter/ably_flutter.dart'
    if (dart.library.js_interop) 'ably_web.dart';
