import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:intl/intl.dart' as intl;

import '../../../../exports.dart';
import '../../domain/computed_details.dart';
import '../../domain/form_models.dart';

/// A calculated value (spec 3.3): label with a muted "Calculated" pill, the
/// value in a box (not a field), and the method line. Never editable. Not
/// calculable → "Needs <input>" with "Go to field". Tapping the value opens
/// the formula, inputs and reference.
class ComputedField extends StatelessWidget {
  const ComputedField({super.key, required this.question, this.onGoToField});

  final FormQuestion question;

  /// Opens the question a missing input names.
  final ValueChanged<MissingInput>? onGoToField;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final q = question;
    final v = q.computed;
    final calculable = v?.calculable ?? false;
    final method = [
      ?calculationMethod(v?.formula),
      if (v?.inputDate != null) context.nlDates().format(v!.inputDate!),
    ].join(' · ');

    return Container(
      key: ValueKey('computed-${q.id}'),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: NLOwnText(
                  q.question,
                  style: type.label.copyWith(color: c.text),
                ),
              ),
              _MutedPill(label: context.tr('Calculated')),
            ],
          ),
          const SizedBox(height: 8),
          if (calculable)
            Semantics(
              button: true,
              label: context.tr('How this is calculated'),
              child: InkWell(
                key: ValueKey('computed-value-${q.id}'),
                borderRadius: BorderRadius.circular(NewLookMetrics.radius),
                onTap: () => showComputedInfo(context, q),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: c.background,
                    borderRadius: BorderRadius.circular(NewLookMetrics.radius),
                    border: Border.all(color: c.hairline),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Directionality(
                          textDirection: computedDirection(context, v!.unit),
                          child: Text(
                            [
                              v.isBool ? context.tr(v.value!) : v.value!,
                              if (v.unit case final unit?)
                                computedUnit(context, unit),
                            ].join(' '),
                            textAlign:
                                Directionality.of(context) == TextDirection.rtl
                                ? TextAlign.right
                                : TextAlign.left,
                            style: type.body.copyWith(
                              fontWeight: FontWeight.w700,
                              color: c.text,
                            ),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: c.muted,
                      ),
                    ],
                  ),
                ),
              ),
            )
          else ...[
            if (!(v?.pendingReview ?? false))
              Text(
                context.tr('Not calculable'),
                key: ValueKey('computed-not-calculable-${q.id}'),
                style: type.body.copyWith(color: c.muted),
              ),
            if (v?.reason == 'invalid_inputs')
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  v?.message ??
                      context.tr('An input is out of range. Check the values.'),
                  key: ValueKey('computed-invalid-${q.id}'),
                  style: type.small.copyWith(color: c.muted),
                ),
              )
            else if (computedReason(context, v) case final line?)
              Padding(
                padding: EdgeInsets.only(
                  top: (v?.pendingReview ?? false) ? 0 : 4,
                ),
                child: NLOwnText(
                  line,
                  key: ValueKey('computed-message-${q.id}'),
                  style: type.small.copyWith(color: c.muted),
                ),
              ),
            for (final m in v?.missingInputs ?? const <MissingInput>[])
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context
                            .tr('Needs {input}')
                            .replaceAll('{input}', m.label),
                        style: type.small.copyWith(color: c.muted),
                      ),
                    ),
                    if (onGoToField != null && m.canGoTo)
                      NLLink(
                        key: ValueKey('computed-go-${q.id}-${m.questionId}'),
                        icon: Icons.edit_outlined,
                        label: context.tr('Go to field'),
                        fontSize: 14,
                        onTap: () => onGoToField!(m),
                      ),
                  ],
                ),
              ),
          ],
          if (calculable && v!.detailLines.isNotEmpty)
            Padding(
              key: ValueKey('computed-details-${q.id}'),
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final d in v.detailLines)
                    Text(
                      '${context.tr(d.label)}: '
                      '${computedDetailValue(context, d)}',
                      style: type.small.copyWith(color: c.text),
                    ),
                ],
              ),
            ),
          if (calculable && method.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: NLOwnText(
                method,
                key: ValueKey('computed-method-${q.id}'),
                style: type.small.copyWith(fontSize: 12, color: c.muted),
              ),
            ),
        ],
      ),
    );
  }
}

/// Why it can't be calculated, for reasons other than missing or
/// invalid inputs: the server's message, else the app's own line.
String? computedReason(BuildContext context, ComputedValue? v) {
  if (v == null || v.reason == 'missing_inputs') return null;
  if (v.message != null) return v.message;
  if (v.pendingReview) return context.tr('Waiting for medical review.');
  return null;
}

/// The unit of a calculated value, for the page: "mL/min" as it is, "days" in
/// the language of the page.
String computedUnit(BuildContext context, String unit) => context.tr(unit);

/// "12 mL/min" keeps its own order; "12 يوم" is read from the right.
TextDirection computedDirection(BuildContext context, String? unit) =>
    unit == null
    ? TextDirection.ltr
    : NLOwnText.directionOf(computedUnit(context, unit)) ?? TextDirection.ltr;

/// One line of the details, for the page: numbers in their own order, the
/// date in the language of the page ("0.9 · 24 Dec 2026").
String computedDetailValue(BuildContext context, ComputedDetail detail) {
  if (detail.translate) return context.tr(detail.value);
  final parts = detail.value.split(' · ');
  final date = intl.DateFormat(
    'd MMM yyyy',
    'en_US',
  ).tryParseStrict(parts.last);
  if (date == null) return context.ltr(detail.value);
  return [
    if (parts.length > 1)
      context.ltr(parts.take(parts.length - 1).join(' · ')),
    context.nlDates().format(date),
  ].join(' · ');
}

/// How a value was calculated: the method, its inputs and the reference.
void showComputedInfo(BuildContext context, FormQuestion question) {
  final v = question.computed;
  if (v == null) return;
  unawaited(
    AppAnalytics.track('calculation_info_opened', {
      'formula': v.formula ?? question.code ?? question.id,
    }),
  );
  showNLSheet<void>(
    context,
    builder: (sheet) {
      final c = sheet.nl;
      final type = sheet.nlType;
      return SafeArea(
        child: SingleChildScrollView(
          key: ValueKey('computed-info-${question.id}'),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NLOwnText(
                question.question,
                style: type.heading2.copyWith(fontSize: 18, color: c.text),
              ),
              if (calculationMethod(v.formula) case final method?) ...[
                const SizedBox(height: 8),
                Text(method, style: type.label.copyWith(color: c.text)),
              ],
              if (v.inputs.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  sheet.tr('Inputs'),
                  style: type.small.copyWith(color: c.muted),
                ),
                for (final i in v.inputs)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: NLOwnText(
                            i.label,
                            style: type.body.copyWith(color: c.text),
                          ),
                        ),
                        Text(
                          [
                            ?i.value,
                            if (i.date != null)
                              context.nlDates('d MMM').format(i.date!),
                          ].join(' · '),
                          textDirection: TextDirection.ltr,
                          style: type.body.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
              ],
              if (v.detailLines.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  sheet.tr('Details'),
                  style: type.small.copyWith(color: c.muted),
                ),
                for (final d in v.detailLines)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            sheet.tr(d.label),
                            style: type.body.copyWith(color: c.text),
                          ),
                        ),
                        Text(
                          computedDetailValue(sheet, d),
                          style: type.body.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
              ],
              if (v.reference != null) ...[
                const SizedBox(height: 12),
                NLOwnText(
                  v.reference!,
                  style: type.small.copyWith(color: c.muted),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

class _MutedPill extends StatelessWidget {
  const _MutedPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.segmentTrack,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: context.nlType.small.copyWith(fontSize: 12, color: c.muted),
      ),
    );
  }
}
