import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../domain/form_models.dart';
import '../../domain/form_status.dart';
import 'v4_question_field.dart';

/// Answers of questions the form no longer asks, to read only. They are
/// never counted, edited or saved. Nothing when none has an answer.
class OldAnswers extends StatelessWidget {
  const OldAnswers({
    super.key,
    required this.sectionId,
    required this.questions,
    this.answerOf,
  });

  final String sectionId;
  final List<FormQuestion> questions;

  /// Where the answers are when not on the questions (a record's).
  final FormAnswer? Function(String questionId)? answerOf;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final answers = {
      for (final q in questions)
        q: answerOf == null ? q.answer : answerOf!(q.id),
    }..removeWhere((_, a) => a == null || !(a.hasValue || a.isPickedState));
    if (answers.isEmpty) return const SizedBox.shrink();
    return Column(
      key: ValueKey('old-answers-$sectionId'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 2),
          child: Text(
            context.tr('No longer asked'),
            style: type.label.copyWith(
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
        ),
        Text(
          context.tr('Old answers, to read only. They are not counted.'),
          style: type.small.copyWith(color: c.muted),
        ),
        for (final e in answers.entries)
          V4QuestionField(
            key: ValueKey('old-answer-${e.key.id}'),
            question: e.key,
            answer: e.value,
            status: QuestionStatus.answered,
            enabled: false,
            onChanged: (_) {},
          ),
      ],
    );
  }
}
