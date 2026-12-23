import 'dart:async';

import 'package:egy_akin/app/services/idle_session.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Web only: signs out once nobody used the app in this browser for
/// [IdleSession.limit], also when the computer slept meanwhile.
class IdleSignOut {
  IdleSignOut({
    required this.isSignedIn,
    required this.signOut,
    IdleSession? session,
  }) : _session = session ?? IdleSession.instance;

  final Future<bool> Function() isSignedIn;
  final Future<void> Function() signOut;
  final IdleSession _session;

  static const _checkEvery = Duration(minutes: 5);

  Timer? _timer;
  AppLifecycleListener? _lifecycle;
  bool _checking = false;

  void start() {
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    HardwareKeyboard.instance.addHandler(_onKey);
    _timer = Timer.periodic(_checkEvery, (_) => unawaited(check()));
    _lifecycle = AppLifecycleListener(onShow: () => unawaited(check()));
  }

  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    HardwareKeyboard.instance.removeHandler(_onKey);
    _timer?.cancel();
    _lifecycle?.dispose();
  }

  /// Only what a person does on purpose: a mouse that is nudged, or lies on a
  /// moving list, says nothing.
  void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent || event is PointerSignalEvent) used();
  }

  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent) used();
    return false;
  }

  /// The first click after a long absence must not count as use before the
  /// absence was looked at.
  @visibleForTesting
  void used() => _session.isOver ? unawaited(check()) : _session.touch();

  Future<void> check() async {
    if (_checking || !_session.isOver) return;
    _checking = true;
    try {
      final signedIn = await isSignedIn();
      _session.touch(always: true);
      if (signedIn) await signOut();
    } catch (e) {
      debugPrint('Idle sign-out failed: ${e.runtimeType}');
    } finally {
      _checking = false;
    }
  }
}
