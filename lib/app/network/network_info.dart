import '../../exports.dart';
import 'browser_online_status.dart'
    if (dart.library.js_interop) 'browser_online_status_web.dart';

abstract class NetworkInfo {
  Future<bool> get isConnected;

  /// Emits `true` when online, `false` when offline.
  Stream<bool> get onConnectivityChanged;
}

class NetworkInfoImpl extends NetworkInfo {
  final InternetConnectionChecker _connectionChecker;
  NetworkInfoImpl(this._connectionChecker);
  @override
  Future<bool> get isConnected => _connectionChecker.hasConnection;

  @override
  Stream<bool> get onConnectivityChanged =>
      _connectionChecker.onStatusChange.map(
        (status) => status == InternetConnectionStatus.connected,
      );
}

/// Web: [InternetConnectionChecker] opens raw sockets, which browsers don't
/// allow, so rely on the browser's online flag instead.
class BrowserNetworkInfo extends NetworkInfo {
  @override
  Future<bool> get isConnected async => browserOnline;

  @override
  Stream<bool> get onConnectivityChanged => browserOnlineChanges();
}
