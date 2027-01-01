import 'package:egy_akin/app/constants/app_strings.dart';
import 'package:egy_akin/features/add_patient/data/models/get_patient_history_for_add_patient.dart';

/// Whether [answer] holds nothing: no text, no choice, no reading.
bool isBlankAnswer(dynamic answer) {
  if (answer == null) return true;
  if (answer is String) return answer.trim().isEmpty;
  if (answer is List) return answer.isEmpty;
  if (answer is Map) {
    if (answer.isEmpty) return true;
    if (answer.containsKey(AppStrings.answers)) {
      final other = answer[AppStrings.otherField];
      return isBlankAnswer(answer[AppStrings.answers]) &&
          (other == null || other.toString().trim().isEmpty);
    }
  }
  return false;
}

/// Whether two answers say the same: "5" and 5, a choice and its map.
bool sameAnswer(dynamic a, dynamic b) => _plain(a) == _plain(b);

String _plain(dynamic answer) {
  if (answer is Map) {
    final other = '${answer[AppStrings.otherField] ?? ''}'.trim();
    return answer.containsKey(AppStrings.answers)
        ? '${_plain(answer[AppStrings.answers])}|$other'
        : '$answer';
  }
  if (answer is List) {
    return (answer.map(_plain).toList()..sort()).join('|');
  }
  return '${answer ?? ''}'.trim().toLowerCase();
}

/// The questions of [questions] that came with an answer.
Set<String> answeredQuestionIds(List<QuestionModel> questions) => {
  for (final question in questions)
    if (!isBlankAnswer(question.answer)) question.id.toString(),
};

/// What a section sends: [formData] without the boxes that were filled and
/// emptied again before they were ever saved. The server has nothing to clear
/// there and refuses the whole section for one of them.
Map<String, dynamic> withoutUnsavedBlanks(
  Map<String, dynamic> formData,
  Set<String> savedIds,
) => {
  for (final MapEntry(:key, :value) in formData.entries)
    if (savedIds.contains(key) || !isBlankAnswer(value)) key: value,
};

/// The answers an AI reading gave for [questions], by question id.
///
/// Two questions of one section can have the same wording, so the wording
/// counts only when the reading names no question by id, and only for a
/// question that no other shares it with.
Map<String, dynamic> aiAnswersById(
  Map<String, dynamic> answers,
  List<QuestionModel> questions,
) {
  final byId = {
    for (final question in questions)
      if (answers.containsKey('${question.id}'))
        '${question.id}': answers['${question.id}'],
  };
  if (byId.isNotEmpty) return byId;

  final idsOfText = <String, List<String>>{};
  for (final question in questions) {
    final text = (question.question ?? '').trim().toLowerCase();
    if (text.isEmpty || question.id == null) continue;
    idsOfText.putIfAbsent(text, () => []).add('${question.id}');
  }
  return {
    for (final MapEntry(key: text, value: ids) in idsOfText.entries)
      if (ids.length == 1 && answers.containsKey(text)) ids.single: answers[text],
  };
}
