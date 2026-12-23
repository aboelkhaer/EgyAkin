import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// A checker that asks one address: [port] on this computer.
  InternetConnectionChecker checker(int port) =>
      InternetConnectionChecker.createInstance(
        checkInterval: const Duration(milliseconds: 50),
        addresses: [
          AddressCheckOptions(
            address: InternetAddress.loopbackIPv4,
            port: port,
            timeout: const Duration(seconds: 1),
          ),
        ],
      );

  /// A port nothing listens on.
  Future<int> closedPort() async {
    final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = socket.port;
    await socket.close();
    return port;
  }

  test('online when only the public check works', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(server.close);
    final info = NetworkInfoImpl(
      checker(server.port),
      reachesApi: () async => false,
    );
    expect(await info.isConnected, isTrue);
  });

  test('online when the network blocks the check but not our server', () async {
    final info = NetworkInfoImpl(
      checker(await closedPort()),
      reachesApi: () async => true,
    );
    expect(await info.isConnected, isTrue);
    expect(await info.onConnectivityChanged.first, isTrue);
  });

  test('offline when both fail, and says when it is back', () async {
    var api = false;
    final info = NetworkInfoImpl(
      checker(await closedPort()),
      reachesApi: () async => api,
      recheckEvery: const Duration(milliseconds: 20),
    );
    expect(await info.isConnected, isFalse);

    final events = <bool>[];
    final sub = info.onConnectivityChanged.listen((online) {
      events.add(online);
      api = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await sub.cancel();
    expect(events, [false, true]);
  });

  test('requests do not check first', () async {
    final info = UncheckedNetworkInfo(
      NetworkInfoImpl(
        checker(await closedPort()),
        reachesApi: () => fail('checked'),
      ),
    );
    expect(await info.isConnected, isTrue);
  });
}
