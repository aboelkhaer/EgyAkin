import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../../v4_form/domain/form_models.dart';
import '../../../v4_form/domain/patient_calculations.dart';
import '../../../v4_form/presentation/widgets/computed_field.dart';
import 'overview_cards.dart';
import 'waiting_line.dart';

/// The patient's calculated values (`GET …/calculations`, P4-L4): what is
/// known first, one line each. What can't be calculated yet waits behind one
/// line, with a button per answer it needs. Hidden when the list is empty.
class CalculationsCard extends StatefulWidget {
  const CalculationsCard({
    super.key,
    required this.calculations,
    this.onGoToField,
    this.onCalculators,
  });

  final List<PatientCalculation> calculations;

  /// Opens the question a missing input names.
  final ValueChanged<MissingInput>? onGoToField;

  /// "Calculators" link (4.12); null hides it.
  final VoidCallback? onCalculators;

  @override
  State<CalculationsCard> createState() => _CalculationsCardState();
}

class _CalculationsCardState extends State<CalculationsCard> {
  bool? _open;

  static const _twoColumnsWidth = 760.0;

  @override
  Widget build(BuildContext context) {
    if (widget.calculations.isEmpty) return const SizedBox.shrink();
    final lang = context.currentLocale?.languageCode;
    final known = <Widget>[];
    final waiting = <Widget>[];
    for (final calc in widget.calculations) {
      final question = calc.asQuestion(lang);
      final key = ValueKey('calculation-${calc.key}');
      calc.value.calculable
          ? known.add(_Known(key: key, question: question))
          : waiting.add(
              _Waiting(
                key: key,
                question: question,
                onGoToField: widget.onGoToField,
              ),
            );
    }
    // With nothing calculated yet, what is needed is the whole card.
    final folds = waiting.length > 1 && known.isNotEmpty;
    final open = _open ?? !folds;
    return OverviewCard(
      key: const ValueKey('calculations-card'),
      icon: Icons.functions_rounded,
      title: context.tr('Calculated values'),
      actionLabel: context.tr('Calculators'),
      actionIcon: Icons.calculate_outlined,
      onAction: widget.onCalculators,
      child: LayoutBuilder(
        builder: (context, box) {
          final columns = box.maxWidth >= _twoColumnsWidth ? 2 : 1;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ..._rows(context, known, columns),
              if (folds)
                WaitingLine(
                  key: const ValueKey('calculations-waiting'),
                  count: waiting.length,
                  open: open,
                  onTap: () => setState(() => _open = !open),
                )
              else if (known.isNotEmpty && waiting.isNotEmpty)
                Divider(height: 1, color: context.nl.hairline),
              if (open) ..._rows(context, waiting, columns),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _rows(BuildContext context, List<Widget> items, int columns) => [
    for (var i = 0; i < items.length; i += columns) ...[
      if (i > 0) Divider(height: 1, color: context.nl.hairline),
      if (columns == 1)
        items[i]
      else
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: items[i]),
            const SizedBox(width: 40),
            Expanded(
              child: i + 1 < items.length
                  ? items[i + 1]
                  : const SizedBox.shrink(),
            ),
          ],
        ),
    ],
  ];
}

/// Name and date, the value at the end; a tap says how it was calculated.
class _Known extends StatelessWidget {
  const _Known({super.key, required this.question});

  final FormQuestion question;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final v = question.computed!;
    final date = v.inputDate;
    return Semantics(
      button: true,
      hint: context.tr('How this is calculated'),
      child: InkWell(
        key: ValueKey('computed-value-${question.id}'),
        onTap: () => showComputedInfo(context, question),
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NLOwnText(
                      question.question,
                      style: type.small.copyWith(color: c.text),
                    ),
                    // The rest of the details are one tap away.
                    if (v.detailLines.firstOrNull case final d?)
                      Text(
                        '${context.tr(d.label)}: '
                        '${computedDetailValue(context, d)}',
                        style: type.small.copyWith(
                          fontSize: 12,
                          color: c.muted,
                        ),
                      ),
                    if (date != null)
                      Text(
                        context.nlDates().format(date),
                        style: type.small.copyWith(
                          fontSize: 12,
                          color: c.muted,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: v.isBool ? context.tr(v.value!) : v.value,
                          style: type.label.copyWith(
                            fontWeight: FontWeight.w700,
                            color: c.text,
                          ),
                        ),
                        if (v.unit != null)
                          TextSpan(
                            text: ' ${computedUnit(context, v.unit!)}',
                            style: type.small.copyWith(
                              fontSize: 12,
                              color: c.muted,
                            ),
                          ),
                      ],
                    ),
                    textDirection: v.isBool
                        ? null
                        : computedDirection(context, v.unit),
                    textAlign: TextAlign.end,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.info_outline_rounded, size: 18, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// What a value still needs: a button for each answer that is in the form.
class _Waiting extends StatelessWidget {
  const _Waiting({super.key, required this.question, this.onGoToField});

  final FormQuestion question;
  final ValueChanged<MissingInput>? onGoToField;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final v = question.computed;
    final why = v?.reason == 'invalid_inputs'
        ? v?.message ??
              context.tr('An input is out of range. Check the values.')
        : computedReason(context, v);
    final go = onGoToField;
    final missing = v?.missingInputs ?? const <MissingInput>[];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NLOwnText(
            question.question,
            style: type.small.copyWith(color: c.text),
          ),
          if (why != null)
            NLOwnText(why, style: type.small.copyWith(color: c.muted)),
          if (missing.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in missing)
                  if (go != null && m.canGoTo)
                    _FieldButton(
                      key: ValueKey(
                        'computed-go-${question.id}-${m.questionId}',
                      ),
                      label: m.label,
                      onTap: () => go(m),
                    )
                  else
                    Text(
                      context
                          .tr('Needs {input}')
                          .replaceAll('{input}', m.label),
                      style: type.small.copyWith(color: c.muted),
                    ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// "✎ Serum chloride": goes to that field.
class _FieldButton extends StatelessWidget {
  const _FieldButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      button: true,
      label: '${context.tr('Go to field')}: $label',
      excludeSemantics: true,
      onTap: onTap,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: c.text,
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          side: BorderSide(color: c.border),
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.edit_outlined, size: 16, color: c.accent),
            const SizedBox(width: 6),
            Flexible(
              child: NLOwnText(
                label,
                style: context.nlType.small.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
