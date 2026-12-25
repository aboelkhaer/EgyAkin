import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Case center, department and "data collected from" from the doctor's last
/// case (spec 1.6), kept on the device only, per doctor. No server call.
class RememberedAnswers {
  RememberedAnswers(this._prefs);

  final SharedPreferences _prefs;

  /// The case center: no question, it stands beside them. The hospital of a
  /// new case is its center, so it is not remembered by itself.
  static const centerId = 'center';

  /// Question ids remembered today: Department (168) and [centerId].
  /// "Data collected from" is added by id once read from the admin.
  static const defaultQuestionIds = {centerId, '168'};

  static String _key(String doctorId) => 'v4_remembered_answers_$doctorId';

  Map<String, dynamic> read(String doctorId) {
    final raw = _prefs.getString(_key(doctorId));
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : const {};
    } catch (_) {
      return const {};
    }
  }

  /// Saves the remembered questions' answers after a case is saved.
  Future<void> remember(
    String doctorId,
    Map<String, dynamic> answers, {
    Set<String> questionIds = defaultQuestionIds,
  }) async {
    final kept = Map<String, dynamic>.from(read(doctorId));
    for (final id in questionIds) {
      final value = answers[id];
      if (value == null || (value is String && value.trim().isEmpty)) continue;
      kept[id] = value;
    }
    await _prefs.setString(_key(doctorId), jsonEncode(kept));
  }

  /// Prefills for a new case: only questions that are still empty.
  Map<String, dynamic> prefillsFor(
    String doctorId,
    Map<String, dynamic> currentAnswers,
  ) {
    final remembered = read(doctorId);
    return {
      for (final entry in remembered.entries)
        if (entry.key != centerId && _isEmpty(currentAnswers[entry.key]))
          entry.key: entry.value,
    };
  }

  static bool _isEmpty(dynamic v) =>
      v == null || (v is String && v.trim().isEmpty);
}
