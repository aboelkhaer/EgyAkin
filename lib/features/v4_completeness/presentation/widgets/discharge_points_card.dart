import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../domain/completeness.dart';

/// "What the discharge should say": the points a summary after AKI needs,
/// each with the file's own value, and a way to the question that gives it.
/// A reminder only: it never holds up a submit.
class DischargePointsCard extends StatelessWidget {
  const DischargePointsCard({
    super.key,
    required this.points,
    required this.onGoToField,
  });

  final List<DischargePoint> points;
  final void Function(String? sectionId, String questionId) onGoToField;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final done = points.where((p) => p.done).length;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    Widget row(int i, DischargePoint p) {
      final question = p.questionId;
      final detail = p.value ?? p.hint;
      return InkWell(
        key: ValueKey('discharge-point-$i'),
        onTap: question == null
            ? null
            : () => onGoToField(p.sectionId, question),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(
                p.done
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 18,
                color: p.done ? c.success : c.muted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.label, style: type.small.copyWith(color: c.text)),
                    if (detail != null)
                      NLOwnText(
                        detail,
                        style: type.small.copyWith(
                          fontSize: 13,
                          color: c.muted,
                        ),
                      ),
                    if (p.value != null && p.hint != null)
                      Text(
                        p.hint!,
                        style: type.small.copyWith(
                          fontSize: 13,
                          color: c.muted,
                        ),
                      ),
                  ],
                ),
              ),
              if (question != null)
                Icon(
                  rtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  color: c.muted,
                ),
            ],
          ),
        ),
      );
    }

    return NLCard(
      key: const ValueKey('discharge-points'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLCardTitle(
            context.tr('What the discharge should say'),
            icon: Icons.fact_check_outlined,
          ),
          const SizedBox(height: 4),
          Text(
            context
                .tr('{n} of {total}')
                .replaceAll('{n}', '$done')
                .replaceAll('{total}', '${points.length}'),
            key: const ValueKey('discharge-points-count'),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 4),
          for (final (i, p) in points.indexed) row(i, p),
        ],
      ),
    );
  }
}
