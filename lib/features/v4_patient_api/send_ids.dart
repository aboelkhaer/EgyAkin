import 'dart:convert';

import 'package:uuid/uuid.dart';

/// The `client_id` of an add: one for each press of Save, sent again
/// unchanged when the same thing is tried again after a failure. The server
/// then answers with what the first try saved instead of saving it twice.
class SendIds {
  SendIds({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  final Map<String, ({String id, DateTime at})> _waiting = {};

  /// A try again comes soon; the same thing much later is a new one.
  static const _keep = Duration(hours: 1);

  /// Calls [send] with the id of [content] at [address]. Another content has
  /// another id, and so has the same one after it was saved.
  Future<T> send<T>(
    String address,
    Object? content,
    Future<T> Function(String id) send,
  ) async {
    final now = _now();
    _waiting.removeWhere((_, w) => now.difference(w.at) > _keep);
    final key = '$address ${jsonEncode(content)}';
    final id = (_waiting[key] ??= (id: const Uuid().v4(), at: now)).id;
    final result = await send(id);
    _waiting.remove(key);
    return result;
  }
}
