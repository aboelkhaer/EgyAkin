import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_form/domain/form_models.dart';

/// "Add with AI" at the top of one section of the form.
class SectionAiButton extends StatelessWidget {
  const SectionAiButton({super.key, required this.onPressed});

  final ValueChanged<BuildContext> onPressed;

  /// The parts of [section] the AI can fill: not files, calculated values or
  /// records that repeat.
  static List<String> idsOf(FormSection section) => [
    if (!section.repeating &&
        !section.locked &&
        section.questions.any(
          (q) =>
              q.isKnownType &&
              !q.isComputed &&
              q.type != FormQuestionType.files,
        ))
      section.id,
    for (final child in section.children) ...idsOf(child),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: OutlinedButton.icon(
          onPressed: () => onPressed(context),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 44),
            foregroundColor: c.accent,
            side: BorderSide(color: c.accent),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
            ),
          ),
          icon: const Icon(Icons.auto_awesome_rounded, size: 18),
          label: Text(
            context.tr('Add with AI'),
            style: context.nlType.label.copyWith(color: c.accent),
          ),
        ),
      ),
    );
  }
}
