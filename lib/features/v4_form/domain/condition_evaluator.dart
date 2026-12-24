import 'form_models.dart';

/// Client-side "show if" (phase-2 §2.2, same rules as the server's
/// ConditionEvaluator) so questions show and hide while the doctor types.
///
/// - Rows in the same `group` are AND; groups are OR; no rows = shown.
/// - A question hidden by its own conditions, by its section's or by a parent
///   section's is not applicable (never missing) and counts as not answered
///   for anything that depends on it.
/// - A loop between rules is cut as on the server (FormVisibility): the
///   question met again counts as not answered.
/// - A carried pre-fill that is not confirmed yet still drives conditions
///   (question-kinds scenario 9), so the form does not flicker.
/// - A doctor-picked state (unknown, declined …) has no value: `equals`,
///   `in`, `gt`, `lt` are false, `not_in` is true, `answered` is true.
/// - `has_classification`: value is a classification key (or a list of
///   keys), in any letter case; true when the patient has one of them active.
class ConditionEvaluator {
  ConditionEvaluator({
    required Map<String, FormQuestion> questions,
    required Map<String, FormAnswer?> answers,
    Set<String> activeClassifications = const {},
    Iterable<FormSection> sections = const [],
  }) : _questions = questions,
       _answers = answers,
       _active = {for (final k in activeClassifications) k.toLowerCase()} {
    void walk(FormSection section, FormSection? parent) {
      if (parent != null) _parentOf[section.id] = parent;
      for (final q in section.questions) {
        _sectionOf[q.id] = section;
      }
      for (final child in section.children) {
        walk(child, section);
      }
    }

    for (final s in sections) {
      walk(s, null);
    }
  }

  /// Built from every question of a form and its current (draft) answers;
  /// [sections] (top level) make a hidden section hide its questions.
  factory ConditionEvaluator.forForm(
    Iterable<FormQuestion> questions, {
    Map<String, FormAnswer?> drafts = const {},
    Set<String> activeClassifications = const {},
    Iterable<FormSection> sections = const [],
  }) {
    final byId = {for (final q in questions) q.id: q};
    return ConditionEvaluator(
      questions: byId,
      answers: {
        for (final q in byId.values)
          q.id: drafts.containsKey(q.id) ? drafts[q.id] : q.answer,
      },
      activeClassifications: activeClassifications,
      sections: sections,
    );
  }

  final Map<String, FormQuestion> _questions;
  final Map<String, FormAnswer?> _answers;
  final Set<String> _active;
  final Map<String, FormSection> _sectionOf = {};
  final Map<String, FormSection> _parentOf = {};
  final Map<String, bool> _cache = {};
  final Map<String, bool> _sectionCache = {};
  final Set<String> _visiting = {};

  /// Whether a question is shown: its section is, and its own conditions
  /// hold.
  bool isQuestionVisible(String questionId) {
    final cached = _cache[questionId];
    if (cached != null) return cached;
    final q = _questions[questionId];
    if (q == null) return true;
    // A cycle in admin data: the question met again is not answered.
    if (!_visiting.add(questionId)) return false;
    final section = _sectionOf[questionId];
    final visible =
        (section == null || isSectionVisible(section)) && matches(q.conditions);
    _visiting.remove(questionId);
    return _cache[questionId] = visible;
  }

  /// A section is shown when its parent section is and its conditions hold.
  bool isSectionVisible(FormSection section) {
    final cached = _sectionCache[section.id];
    if (cached != null) return cached;
    _sectionCache[section.id] = true;
    final parent = _parentOf[section.id];
    return _sectionCache[section.id] =
        (parent == null || isSectionVisible(parent)) &&
        matches(section.conditions);
  }

  /// The conditions that do not hold for this question now: its own, its
  /// section's and the parent sections'.
  List<FormCondition> conditionsOf(String questionId) {
    final own = _questions[questionId]?.conditions ?? const <FormCondition>[];
    final out = <FormCondition>[if (!matches(own)) ...own];
    var section = _sectionOf[questionId];
    while (section != null) {
      if (!matches(section.conditions)) out.addAll(section.conditions);
      section = _parentOf[section.id];
    }
    return [
      for (final c in out)
        if (!_holds(c)) c,
    ];
  }

  /// The rows' groups: any group whose rows all hold.
  bool matches(List<FormCondition> conditions) {
    if (conditions.isEmpty) return true;
    final groups = <int, List<FormCondition>>{};
    for (final c in conditions) {
      (groups[c.group] ??= []).add(c);
    }
    return groups.values.any((rows) => rows.every(_holds));
  }

  /// The answer a condition reads: none when the question is hidden.
  FormAnswer? _effective(String? questionId) {
    if (questionId == null) return null;
    if (_questions.containsKey(questionId) && !isQuestionVisible(questionId)) {
      return null;
    }
    return _answers[questionId];
  }

  bool _holds(FormCondition c) {
    if (c.operator == 'has_classification') {
      final keys = FormValues.texts(c.value);
      return keys.any((k) => _active.contains(k.toLowerCase()));
    }
    final answer = _effective(c.dependsOnQuestionId);
    final hasState = answer != null && answer.isPickedState;
    final values = hasState
        ? const <String>[]
        : FormValues.texts(answer?.value);
    final answered = hasState || values.isNotEmpty;
    final wanted = FormValues.texts(c.value);
    bool same(String a, String b) =>
        a.trim().toLowerCase() == b.trim().toLowerCase();
    bool anyWanted() => values.any((v) => wanted.any((w) => same(v, w)));

    switch (c.operator) {
      case 'answered':
        return answered;
      case 'not_answered':
        return !answered;
      case 'equals':
      case 'in':
        return anyWanted();
      case 'not_in':
        return !anyWanted();
      case 'gt':
      case 'lt':
        if (hasState) return false;
        final n = FormValues.number(answer?.value);
        final limit = FormValues.number(c.value is List ? wanted.firstOrNull : c.value);
        if (n == null || limit == null) return false;
        return c.operator == 'gt' ? n > limit : n < limit;
      default:
        // An operator this app does not know: show the question rather than
        // hide something the doctor may need.
        return true;
    }
  }
}
