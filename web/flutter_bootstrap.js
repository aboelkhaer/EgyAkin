{{flutter_js}}
{{flutter_build_config}}

// No service worker: Flutter's is deprecated, and a stale cache would keep
// serving old builds after deploys.
_flutter.loader.load();
