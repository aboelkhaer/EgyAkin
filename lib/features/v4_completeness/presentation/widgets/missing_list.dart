import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../domain/completeness.dart';

/// Missing questions grouped by section (section rows: status circle, title,
/// detail, chevron). Tapping a question goes to that field.
class MissingList extends StatelessWidget {
  const MissingList({
    super.key,
    required this.sections,
    required this.onGoToField,
  });

  final List<SectionMissing> sections;
  final void Function(String sectionId, String questionId) onGoToField;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final section in sections)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: NLCard(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Row(
                      children: [
                        Icon(
                          Icons.radio_button_unchecked_rounded,
                          size: 18,
                          color: c.warning,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: NLOwnText(
                            section.name,
                            style: type.label.copyWith(color: c.text),
                          ),
                        ),
                        Text(
                          context
                              .tr('{n} missing')
                              .replaceAll('{n}', '${section.missing.length}'),
                          style: type.small.copyWith(color: c.warning),
                        ),
                      ],
                    ),
                  ),
                  for (final q in section.missing)
                    InkWell(
                      key: ValueKey('missing-${q.questionId}'),
                      onTap: () => onGoToField(section.sectionId, q.questionId),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          42,
                          10,
                          12,
                          10,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: NLOwnText(
                                q.question,
                                style: type.small.copyWith(color: c.text),
                              ),
                            ),
                            Icon(
                              Directionality.of(context) == TextDirection.rtl
                                  ? Icons.chevron_left_rounded
                                  : Icons.chevron_right_rounded,
                              color: c.muted,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
