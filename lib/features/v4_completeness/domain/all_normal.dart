/// "All normal / none" (spec 1.7): fills every empty question that has a
/// `normal_value`, never an answered one.
class NormalValueQuestion {
  const NormalValueQuestion({required this.questionId, this.normalValue});

  final String questionId;
  final String? normalValue;
}

abstract final class AllNormal {
  static bool _isEmpty(dynamic v) {
    if (v == null) return true;
    if (v is String) return v.trim().isEmpty;
    if (v is List) return v.isEmpty;
    if (v is Map) {
      if (v.isEmpty) return true;
      if (v.containsKey('answers')) return _isEmpty(v['answers']);
    }
    return false;
  }

  /// Question id → normal value, for empty questions only.
  static Map<String, String> fillsFor(
    List<NormalValueQuestion> questions,
    Map<String, dynamic> currentAnswers,
  ) {
    return {
      for (final q in questions)
        if (q.normalValue != null &&
            q.normalValue!.trim().isNotEmpty &&
            _isEmpty(currentAnswers[q.questionId]))
          q.questionId: q.normalValue!,
    };
  }
}
