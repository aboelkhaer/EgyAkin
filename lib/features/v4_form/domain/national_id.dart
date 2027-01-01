import 'form_models.dart' show FormQuestion, QuestionRole;

/// Result of `POST v4/national-id/parse` (P1-L4, shape assumed until the
/// server lands: see [NationalIdResult.fromResponse]).
class NationalIdResult {
  const NationalIdResult({
    required this.valid,
    this.age,
    this.gender,
    this.governorate,
    this.message,
  });

  final bool valid;
  final int? age;

  /// The option value the form uses ("Male" / "Female").
  final String? gender;

  /// The option value the form uses (e.g. "Cairo").
  final String? governorate;

  /// Server wording for an invalid ID.
  final String? message;

  /// 200 `{"value": true, "data": {"valid", "birth_date", "age", "gender",
  /// "governorate_code", "governorate"}}`; 422 `{"value": false, "message"}`.
  factory NationalIdResult.fromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map || data['valid'] == false) {
      return NationalIdResult(
        valid: false,
        message: body is Map ? body['message']?.toString() : null,
      );
    }
    String? text(dynamic v) {
      final s = v?.toString().trim();
      return s == null || s.isEmpty ? null : s;
    }

    return NationalIdResult(
      valid: true,
      age: int.tryParse('${data['age']}'),
      gender: text(data['gender']),
      governorate: text(data['governorate']),
    );
  }
}

/// Which questions the ID fills.
class NationalIdTargets {
  const NationalIdTargets({
    this.age = '7',
    this.gender = '8',
    this.governorate = '11',
  });

  /// Those of this form, by what they are.
  factory NationalIdTargets.of(Iterable<FormQuestion> questions) {
    const today = NationalIdTargets();
    final ids = {for (final q in questions) ?q.role: q.id};
    return NationalIdTargets(
      age: ids[QuestionRole.age] ?? today.age,
      gender: ids[QuestionRole.gender] ?? today.gender,
      governorate: ids[QuestionRole.governorate] ?? today.governorate,
    );
  }

  final String age;
  final String gender;
  final String governorate;
}

abstract final class NationalIdFill {
  /// Egyptian national IDs are 14 digits.
  static const length = 14;

  // Latin, Arabic-Indic and Persian digits (the server accepts all).
  static bool isComplete(String digits) =>
      RegExp(r'^[0-9\u0660-\u0669\u06F0-\u06F9]{14}$').hasMatch(digits);

  /// Values to fill, only for questions that are still empty: a typed value
  /// is never overwritten. What an earlier ID [filled] and nobody changed is
  /// written again, for a corrected ID.
  static Map<String, String> fillsFor(
    NationalIdResult result,
    Map<String, dynamic> currentAnswers, {
    NationalIdTargets targets = const NationalIdTargets(),
    Map<String, String> filled = const {},
  }) {
    if (!result.valid) return const {};
    bool isEmpty(String id) {
      final v = currentAnswers[id];
      if (v == null) return true;
      if (filled[id] case final ours? when '$v'.trim() == ours) return true;
      if (v is String) return v.trim().isEmpty;
      if (v is Map) {
        final a = v['answers'];
        return a == null || a.toString().trim().isEmpty;
      }
      return false;
    }

    return {
      if (result.age != null && isEmpty(targets.age))
        targets.age: result.age.toString(),
      if (result.gender != null && isEmpty(targets.gender))
        targets.gender: result.gender!,
      if (result.governorate != null && isEmpty(targets.governorate))
        targets.governorate: result.governorate!,
    };
  }
}
