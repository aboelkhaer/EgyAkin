import 'package:egy_akin/app/services/browser_storage.dart';
import 'package:flutter/foundation.dart';

/// Web only: when this browser was last used with the app, by any tab. A
/// session left open on a shared computer ends after [limit].
class IdleSession {
  IdleSession({
    String? Function()? read,
    void Function(String value)? write,
    this.now = DateTime.now,
  }) : _read = read ?? (() => readBrowser(_key)),
       _write = write ?? ((value) => writeBrowser(_key, value));

  static final IdleSession instance = IdleSession();

  static const limit = Duration(hours: 12);
  static const _key = 'egyakin_last_active';
  static const _every = Duration(minutes: 1);

  final String? Function() _read;
  final void Function(String value) _write;
  final DateTime Function() now;
  DateTime? _written;

  /// False when it is not known: a session from before this version, or a
  /// browser that blocks storage.
  bool get isOver {
    try {
      final at = DateTime.tryParse(_read() ?? '');
      return at != null && now().difference(at) >= limit;
    } catch (_) {
      return false;
    }
  }

  /// The doctor did something. [always] also right after the last time.
  void touch({bool always = false}) {
    final at = now();
    final written = _written;
    if (!always && written != null && at.difference(written).abs() < _every) {
      return;
    }
    _written = at;
    try {
      _write(at.toUtc().toIso8601String());
    } catch (e) {
      debugPrint('Last use not kept: ${e.runtimeType}');
    }
  }
}
