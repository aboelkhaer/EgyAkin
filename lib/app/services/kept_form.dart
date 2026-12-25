import 'dart:async';

import 'package:egy_akin/app/services/kept_drafts.dart';
import 'package:get_it/get_it.dart';

/// Keeps what a doctor is still filling in, one place of [KeptDrafts] per
/// form: written shortly after each change, one write at a time, and gone
/// once the work is saved or thrown away.
class KeptForm {
  KeptForm(String scope, {KeptDrafts? drafts})
    : _slot =
          (drafts ??
                  (GetIt.instance.isRegistered<KeptDrafts>()
                      ? GetIt.instance<KeptDrafts>()
                      : null))
              ?.slot(scope) ??
          Future.value();

  static const _pause = Duration(milliseconds: 400);

  final Future<KeptDraftSlot?> _slot;
  Timer? _soon;
  Map<String, dynamic>? _next;
  Future<void> _last = Future.value();

  Future<Map<String, dynamic>?> read() async => (await _slot)?.read();

  /// [values] replaces what is kept; an empty map removes it.
  void write(Map<String, dynamic> values) {
    _next = values;
    _soon?.cancel();
    _soon = Timer(_pause, flush);
  }

  /// Writes what still waits, for example when its page closes.
  Future<void> flush() {
    _soon?.cancel();
    final values = _next;
    _next = null;
    if (values == null) return _last;
    return _last = _last.then((_) async {
      final slot = await _slot;
      values.isEmpty ? await slot?.remove() : await slot?.write(values);
    });
  }

  Future<void> remove() {
    _next = const {};
    return flush();
  }
}
