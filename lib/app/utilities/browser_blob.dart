import 'browser_blob_stub.dart'
    if (dart.library.js_interop) 'browser_blob_web.dart' as impl;

/// Web only: lets the browser drop the file behind a `blob:` address.
void forgetBlob(String url) => impl.forgetBlob(url);
