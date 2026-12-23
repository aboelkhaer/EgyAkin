/// Web only: the browser's own storage. `Browser` is shared by every tab and
/// read fresh each time, `Tab` ends with the tab. Empty on phones. Each call
/// throws when the browser blocks storage or it is full.
library;

export 'browser_storage_stub.dart'
    if (dart.library.js_interop) 'browser_storage_web.dart';
