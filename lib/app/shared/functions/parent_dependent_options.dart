/// Shared helpers for Country → Governorate (and similar) dependent selects.
/// Used by patient forms and doctor registration/profile.
library;

/// Resolves select options for a question that depends on a parent answer.
///
/// [byParent] is keyed by the parent's English value (patient forms) or ISO
/// code (doctor forms). When missing or no parent is chosen, falls back to
/// [fallbackValues] (the flat `values` list from older servers).
List<dynamic> optionsForParent({
  required Map<String, List<String>>? byParent,
  required int? dependsOnQuestionId,
  required String? parentValue,
  required List<dynamic>? fallbackValues,
  dynamic savedAnswer,
}) {
  // Patient forms use dependsOnQuestionId; doctor forms may only set
  // depends_on_key + values_by_parent. Either is enough to filter.
  if (byParent == null) {
    return fallbackValues ?? const [];
  }
  if (parentValue == null || parentValue.isEmpty) {
    return fallbackValues ?? const [];
  }

  final options = <dynamic>[...(byParent[parentValue] ?? const ['Others'])];

  // Edit form: keep a saved value outside the filtered list selectable.
  String? saved;
  if (savedAnswer is String && savedAnswer.isNotEmpty) {
    saved = savedAnswer;
  } else if (savedAnswer is Map) {
    final answers = savedAnswer['answers'];
    if (answers is String && answers.isNotEmpty) saved = answers;
  }
  if (saved != null && !options.contains(saved)) {
    final othersIndex = options.indexWhere((o) => o.toString() == 'Others');
    if (othersIndex >= 0) {
      options.insert(othersIndex, saved);
    } else {
      options.add(saved);
    }
  }
  return options;
}

/// Reads a parent field answer from form state.
/// Supports string answers and `{answers, other_field}` maps.
String? parentAnswerFromForm(
  Map<String, dynamic>? formData,
  Object? questionIdOrKey,
) {
  if (formData == null || questionIdOrKey == null) return null;
  final raw = formData[questionIdOrKey.toString()];
  if (raw == null) return null;
  if (raw is String) {
    final t = raw.trim();
    return t.isEmpty ? null : t;
  }
  if (raw is Map) {
    final answers = raw['answers'];
    if (answers == null) return null;
    final t = answers.toString().trim();
    if (t.isEmpty || t == 'null') return null;
    return t;
  }
  final t = raw.toString().trim();
  return t.isEmpty ? null : t;
}

/// Label for a select option from `option_labels[value][lang]`.
String optionLabelFor({
  required dynamic value,
  Map<String, Map<String, String>>? optionLabels,
  required String languageCode,
}) {
  final key = value?.toString() ?? '';
  final labels = optionLabels?[key];
  if (labels == null) return key;
  return labels[languageCode] ?? labels['en'] ?? key;
}
