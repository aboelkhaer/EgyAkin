import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:intl/intl.dart' as intl;

import '../../../../exports.dart';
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
      ?v?.formula,
      if (v?.version != null) 'v${v!.version}',
      if (v?.inputDate != null)
        intl.DateFormat('d MMM yyyy').format(v!.inputDate!),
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
                child: Text(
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
                onTap: () => _showInfo(context, v),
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
                          textDirection: TextDirection.ltr,
                          child: Text(
                            [
                              v!.isBool ? context.tr(v.value!) : v.value!,
                              ?v.unit,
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
            else if (_reasonLine(context, v) case final line?)
              Padding(
                padding: EdgeInsets.only(
                  top: (v?.pendingReview ?? false) ? 0 : 4,
                ),
                child: Text(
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
                      '${d.translate ? context.tr(d.value) : d.value}',
                      style: type.small.copyWith(color: c.text),
                    ),
                ],
              ),
            ),
          if (calculable && method.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                method,
                key: ValueKey('computed-method-${q.id}'),
                style: type.small.copyWith(fontSize: 12, color: c.muted),
              ),
            ),
        ],
      ),
    );
  }

  /// Why it can't be calculated, for reasons other than missing or
  /// invalid inputs: the server's message, else the app's own line.
  static String? _reasonLine(BuildContext context, ComputedValue? v) {
    if (v == null || v.reason == 'missing_inputs') return null;
    if (v.message != null) return v.message;
    if (v.pendingReview) return context.tr('Waiting for medical review.');
    return null;
  }

  void _showInfo(BuildContext context, ComputedValue v) {
    unawaited(
      AppAnalytics.track('calculation_info_opened', {
        'formula': v.formula ?? question.code ?? question.id,
      }),
    );
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: context.nl.surface,
      builder: (sheet) {
        final c = sheet.nl;
        final type = sheet.nlType;
        return SafeArea(
          child: Padding(
            key: ValueKey('computed-info-${question.id}'),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  question.question,
                  style: type.heading2.copyWith(fontSize: 18, color: c.text),
                ),
                if (v.formula != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    [
                      v.formula!,
                      if (v.version != null) 'v${v.version}',
                    ].join(' · '),
                    style: type.label.copyWith(color: c.text),
                  ),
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
                            child: Text(
                              i.label,
                              style: type.body.copyWith(color: c.text),
                            ),
                          ),
                          Text(
                            [
                              ?i.value,
                              if (i.date != null)
                                intl.DateFormat('d MMM').format(i.date!),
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
                            d.translate ? sheet.tr(d.value) : d.value,
                            textDirection: d.translate
                                ? null
                                : TextDirection.ltr,
                            style: type.body.copyWith(color: c.muted),
                          ),
                        ],
                      ),
                    ),
                ],
                if (v.reference != null) ...[
                  const SizedBox(height: 12),
                  Text(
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
