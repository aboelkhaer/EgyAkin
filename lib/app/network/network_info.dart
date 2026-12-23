import 'dart:io';

import '../../exports.dart';
import 'browser_online_status.dart'
    if (dart.library.js_interop) 'browser_online_status_web.dart';

abstract class NetworkInfo {
  Future<bool> get isConnected;

  /// Emits `true` when online, `false` when offline.
  Stream<bool> get onConnectivityChanged;
}

/// Really checks the connection. For the screens that show "no internet" and
/// for the chat queue; requests use [UncheckedNetworkInfo].
class NetworkInfoImpl extends NetworkInfo {
  NetworkInfoImpl(
    this._connectionChecker, {
    Future<bool> Function()? reachesApi,
    this.recheckEvery = const Duration(seconds: 5),
  }) : _reachesApi = reachesApi ?? _canReachApi;

  final InternetConnectionChecker _connectionChecker;

  /// The checker only asks public DNS servers on port 53, which some hospital
  /// networks block, so our own server counts too.
  final Future<bool> Function() _reachesApi;
  final Duration recheckEvery;

  /// True as soon as one of the two checks succeeds.
  @override
  Future<bool> get isConnected {
    final result = Completer<bool>();
    var left = 2;
    void done(bool ok) {
      left--;
      if (!result.isCompleted && (ok || left == 0)) result.complete(ok);
    }

    for (final check in [
      _connectionChecker.hasConnection,
      _reachesApi(),
    ]) {
      check.then(done, onError: (_) => done(false));
    }
    return result.future;
  }

  @override
  Stream<bool> get onConnectivityChanged {
    StreamSubscription<InternetConnectionStatus>? statuses;
    Timer? recheck;
    var offline = false;
    var lastStatus = 0;
    late final StreamController<bool> controller;

    void report(bool online) {
      if (controller.isClosed) return;
      offline = !online;
      recheck?.cancel();
      recheck = null;
      controller.add(online);
      if (online) return;
      // Where port 53 is blocked the checker never says it is back.
      recheck = Timer.periodic(recheckEvery, (_) async {
        if (await _reachesApi().catchError((_) => false) && offline) {
          report(true);
        }
      });
    }

    controller = StreamController<bool>(
      onListen: () {
        statuses = _connectionChecker.onStatusChange.listen((status) async {
          final current = ++lastStatus;
          final online =
              status == InternetConnectionStatus.connected ||
              await _reachesApi().catchError((_) => false);
          // A newer status came in meanwhile.
          if (current == lastStatus) report(online);
        });
      },
      onCancel: () {
        recheck?.cancel();
        offline = false;
        final cancelled = statuses?.cancel();
        unawaited(controller.close());
        return cancelled;
      },
    );
    return controller.stream;
  }

  static Future<bool> _canReachApi() async {
    final api = Uri.parse(ApiEndPoint.baseUrl);
    try {
      final socket = await Socket.connect(
        api.host,
        api.port,
        timeout: const Duration(seconds: 5),
      );
      socket.destroy();
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// For requests on phones: they go straight out, and one that cannot leave
/// the phone fails at once with the same "no internet" message (see
/// `ErrorHandler`). Checking first cost every request a round trip, and
/// failed all of them on networks that block the check itself.
class UncheckedNetworkInfo extends NetworkInfo {
  UncheckedNetworkInfo(this._checked);

  final NetworkInfo _checked;

  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get onConnectivityChanged => _checked.onConnectivityChanged;
}

/// Web: [InternetConnectionChecker] opens raw sockets, which browsers don't
/// allow, so rely on the browser's online flag instead.
class BrowserNetworkInfo extends NetworkInfo {
  @override
  Future<bool> get isConnected async => browserOnline;

  @override
  Stream<bool> get onConnectivityChanged => browserOnlineChanges();
}
