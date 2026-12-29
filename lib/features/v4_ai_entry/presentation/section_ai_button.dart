import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

import '../../../exports.dart';
import '../../v4_form/domain/form_models.dart';
import '../../v4_form/presentation/widgets/section_form_look.dart'
    show SectionFormLook;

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
    if (SectionFormLook.of(context)) {
      final radius = BorderRadius.circular(16);
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: HomePress(
          scale: .98,
          child: Semantics(
            button: true,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: c.primaryGradient,
                borderRadius: radius,
                boxShadow: homeShadow(c, tint: c.primary),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: radius,
                  onTap: () => onPressed(context),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(10, 9, 12, 9),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.auto_awesome_rounded,
                            size: 17,
                            color: c.onPrimary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            context.tr('Add with AI'),
                            style: context.nlType.label.copyWith(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: c.onPrimary,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: c.onPrimary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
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
