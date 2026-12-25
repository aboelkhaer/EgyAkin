import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../../v4_patient_api/patient_api_exception.dart';

/// "1:05", or "2:01:05" from an hour up.
String challengeTime(int seconds) {
  String two(int n) => n.toString().padLeft(2, '0');
  final hours = seconds ~/ 3600;
  final minutes = seconds ~/ 60 % 60;
  final rest = two(seconds % 60);
  return hours > 0 ? '$hours:${two(minutes)}:$rest' : '$minutes:$rest';
}

/// Why opening or sending the challenge failed.
String challengeErrorText(BuildContext context, Object error) {
  if (error is PatientApiException) {
    if (error.failure == PatientApiFailure.offline) {
      return context.tr('No internet connection');
    }
    final message = error.message;
    if (error.code != null && message != null && message.isNotEmpty) {
      return message;
    }
  }
  return context.tr('Something went wrong. Try again.');
}

enum ChallengeOptionMark { none, chosen, right, wrong }

/// One answer to choose, or after marking one shown as right or wrong, in
/// words as well as in colour.
class ChallengeOption extends StatelessWidget {
  const ChallengeOption({
    super.key,
    required this.text,
    this.mark = ChallengeOptionMark.none,
    this.note,
    this.onTap,
  });

  final String text;
  final ChallengeOptionMark mark;

  /// "Your answer", "Right answer".
  final String? note;

  /// Null once it is marked.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final chosen = context.nlSelected;
    final (line, fill, icon) = switch (mark) {
      ChallengeOptionMark.chosen => (
        chosen.line,
        chosen.fill,
        null,
      ),
      ChallengeOptionMark.right => (
        c.success,
        c.successFill,
        Icons.check_circle_rounded,
      ),
      ChallengeOptionMark.wrong => (
        c.danger,
        c.dangerFill,
        Icons.cancel_rounded,
      ),
      ChallengeOptionMark.none => (
        onTap == null ? c.hairline : c.fieldBorder,
        c.surface,
        null,
      ),
    };
    final plain = mark == ChallengeOptionMark.none;
    return Semantics(
      button: onTap != null,
      selected: onTap == null ? null : !plain,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NewLookMetrics.radius),
          side: BorderSide(color: line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 50),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  if (icon == null)
                    NLRadioMark(selected: !plain, size: 20)
                  else
                    Icon(icon, size: 20, color: line),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        NLOwnText(
                          text,
                          style: type.body.copyWith(height: 1.4, color: c.text),
                        ),
                        if (note != null)
                          Text(
                            note!,
                            style: type.small.copyWith(
                              fontWeight: FontWeight.w600,
                              color: line,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Medical questions stay in English; Arabic pages say so once.
class QuestionsInEnglish extends StatelessWidget {
  const QuestionsInEnglish({super.key});

  @override
  Widget build(BuildContext context) => Text(
    context.tr('The questions are in English'),
    key: const ValueKey('questions-in-english'),
    style: context.nlType.small.copyWith(color: context.nl.muted),
  );
}
