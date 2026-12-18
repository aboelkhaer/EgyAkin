/// What a v4 section save says about number values (P1-L3).
///
/// 200: v3's full body (section questions and message) plus
///      `"warnings": [ ... ]` (unlikely new values, and stored values that are
///      out of range: those never block a save).
/// 422 range refusal: `{"value": false, "message", "errors": {"95": ["..."]},
///      "out_of_range": [ ... ]}` (nothing saved).
/// 422 without `out_of_range` is the v3 identity error (national ID etc.):
///      not ours, left to the existing handling.
class ValueMessage {
  const ValueMessage({
    required this.questionId,
    required this.message,
    this.readingIndex,
    this.value,
    this.unit,
  });

  final String questionId;
  final int? readingIndex;
  final String? value;
  final String message;
  final String? unit;

  static ValueMessage? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = raw['question_id']?.toString();
    final message = raw['message']?.toString();
    if (id == null || id.isEmpty || message == null) return null;
    return ValueMessage(
      questionId: id,
      message: message,
      readingIndex: int.tryParse('${raw['reading_index']}'),
      value: raw['value']?.toString(),
      unit: raw['unit']?.toString(),
    );
  }
}

class SectionSaveFeedback {
  const SectionSaveFeedback({
    this.warnings = const [],
    this.refused = const [],
    this.fieldErrors = const {},
  });

  /// Saved, but unlikely values (soft limits).
  final List<ValueMessage> warnings;

  /// Not saved: impossible values (hard limits).
  final List<ValueMessage> refused;

  /// 422 `errors`, by question id.
  final Map<String, List<String>> fieldErrors;

  bool get isRefused => refused.isNotEmpty || fieldErrors.isNotEmpty;

  static List<ValueMessage> _list(dynamic raw) => raw is List
      ? raw.map(ValueMessage.fromJson).whereType<ValueMessage>().toList()
      : const [];

  factory SectionSaveFeedback.fromResponse(dynamic body) {
    if (body is! Map) return const SectionSaveFeedback();
    final errors = <String, List<String>>{};
    final rawErrors = body['errors'];
    final isRangeRefusal = body['out_of_range'] is List;
    if (isRangeRefusal && rawErrors is Map) {
      rawErrors.forEach((key, value) {
        final messages = value is List
            ? value.map((e) => e.toString()).toList()
            : [value.toString()];
        errors[key.toString()] = messages;
      });
    }
    return SectionSaveFeedback(
      warnings: _list(body['warnings']),
      refused: _list(body['out_of_range']),
      fieldErrors: errors,
    );
  }

  /// The message to show under one question (refusal first).
  String? messageFor(String questionId) {
    for (final m in refused) {
      if (m.questionId == questionId) return m.message;
    }
    final errors = fieldErrors[questionId];
    if (errors != null && errors.isNotEmpty) return errors.first;
    for (final m in warnings) {
      if (m.questionId == questionId) return m.message;
    }
    return null;
  }

  bool isRefusedFor(String questionId) =>
      refused.any((m) => m.questionId == questionId) ||
      fieldErrors.containsKey(questionId);
}
