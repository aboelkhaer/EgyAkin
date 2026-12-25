import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../domain/completeness.dart';

/// Missing questions grouped by section (section rows: status circle, title,
/// detail, chevron). Tapping a question goes to that field. A long list
/// starts folded, one line per section.
class MissingList extends StatefulWidget {
  const MissingList({
    super.key,
    required this.sections,
    required this.onGoToField,
    this.later = false,
  });

  /// Asked after the discharge: said plainly, not as something missing.
  final bool later;

  final List<SectionMissing> sections;
  final void Function(String sectionId, String questionId) onGoToField;

  /// More questions than this start folded.
  static const openUpTo = 5;

  @override
  State<MissingList> createState() => _MissingListState();
}

class _MissingListState extends State<MissingList> {
  late final Set<String> _open = {
    if (widget.sections.length == 1 ||
        widget.sections.fold(0, (n, s) => n + s.missing.length) <=
            MissingList.openUpTo)
      for (final s in widget.sections) s.sectionId,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final section in widget.sections)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: NLCard(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(context, section),
                  if (_open.contains(section.sectionId))
                    for (final q in section.missing)
                      InkWell(
                        key: ValueKey('missing-${q.questionId}'),
                        onTap: () =>
                            widget.onGoToField(section.sectionId, q.questionId),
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
                                Icons.chevron_right_rounded,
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

  Widget _header(BuildContext context, SectionMissing section) {
    final c = context.nl;
    final type = context.nlType;
    final open = _open.contains(section.sectionId);
    return Semantics(
      button: true,
      expanded: open,
      child: InkWell(
        key: ValueKey('missing-section-${section.sectionId}'),
        onTap: () => setState(
          () => open
              ? _open.remove(section.sectionId)
              : _open.add(section.sectionId),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 12, 8),
          child: Row(
            children: [
              Icon(
                widget.later
                    ? Icons.schedule_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 18,
                color: widget.later ? c.muted : c.warning,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: NLOwnText(
                  section.name,
                  style: type.label.copyWith(color: c.text),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                context
                    .tr(widget.later ? 'Questions: {n}' : '{n} missing')
                    .replaceAll('{n}', '${section.missing.length}'),
                style: type.small.copyWith(
                  color: widget.later ? c.muted : c.warning,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                color: c.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
