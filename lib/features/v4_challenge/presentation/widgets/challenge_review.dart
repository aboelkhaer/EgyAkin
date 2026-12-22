import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../../v4_doctor_profile/presentation/widgets/profile_parts.dart';
import '../../data/challenge_models.dart';
import 'challenge_parts.dart';

/// One question after marking: my answer, the right one and why.
class ChallengeReviewCard extends StatelessWidget {
  const ChallengeReviewCard({
    super.key,
    required this.question,
    required this.number,
    required this.total,
  });

  final ChallengeQuestion question;
  final int number;
  final int total;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = profileLanguage(context);
    final explanation = question.explanationFor(lang);
    return NLCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context
                .tr('Question {n} of {total}')
                .replaceAll('{n}', '$number')
                .replaceAll('{total}', '$total'),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 4),
          NLOwnText(
            question.textFor(lang),
            style: type.label.copyWith(fontSize: 16, color: c.text),
          ),
          if (question.myAnswer == null) ...[
            const SizedBox(height: 4),
            Text(
              context.tr('You did not answer this one'),
              style: type.small.copyWith(
                fontWeight: FontWeight.w600,
                color: c.warning,
              ),
            ),
          ],
          const SizedBox(height: 12),
          for (final (i, option) in question.optionsFor(lang).indexed) ...[
            if (i > 0) const SizedBox(height: 8),
            _option(context, i, option),
          ],
          if (explanation != null) ...[
            const SizedBox(height: 12),
            NLOwnText(
              explanation,
              style: type.body.copyWith(fontSize: 15, color: c.text),
            ),
          ],
        ],
      ),
    );
  }

  Widget _option(BuildContext context, int i, String text) {
    final right = i == question.correct;
    final mine = i == question.myAnswer;
    return ChallengeOption(
      text: text,
      mark: right
          ? ChallengeOptionMark.right
          : mine
          ? ChallengeOptionMark.wrong
          : ChallengeOptionMark.none,
      note: right
          ? context.tr(mine ? 'Your answer is right' : 'Right answer')
          : mine
          ? context.tr('Your answer')
          : null,
    );
  }
}
