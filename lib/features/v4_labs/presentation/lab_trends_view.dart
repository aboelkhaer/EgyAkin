import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_form/domain/computed_details.dart';
import '../../v4_form/domain/form_models.dart';
import '../../v4_patient_file/presentation/widgets/calculations_card.dart';
import '../domain/lab_trends.dart';
import 'lab_trend_chart.dart';
import 'lab_trends_cubit.dart';

/// The Labs & trends tab of the patient file (spec 4.10). Needs a
/// [LabTrendsCubit] above it.
class LabTrendsView extends StatelessWidget {
  const LabTrendsView({
    super.key,
    this.wide = false,
    this.onAddReading,
    this.onAddDay,
    this.onTableView,
    this.onGoToField,
    this.onCalculators,
  });

  final bool wide;

  /// Opens the add reading sheet (2.8); null hides the button.
  final VoidCallback? onAddReading;

  /// Opens a day's labs on one page; null hides the button.
  final VoidCallback? onAddDay;

  /// Opens the lab × date table; null hides the button.
  final VoidCallback? onTableView;

  /// A calculated value's missing input.
  final ValueChanged<MissingInput>? onGoToField;
  final VoidCallback? onCalculators;

  /// Chips shown before "More…".
  static const chipCount = 6;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LabTrendsCubit, LabTrendsState>(
      builder: (context, s) {
        final cubit = context.read<LabTrendsCubit>();
        if (s.loading && s.labs.isEmpty) return const _Skeleton();
        if (s.failed && s.labs.isEmpty) {
          return _Problem(onRetry: cubit.load);
        }
        final buttons = _Buttons(
          onAddReading: onAddReading,
          onAddDay: onAddDay,
          onTableView: onTableView,
        );
        final calcs = CalculationsCard(
          calculations: s.calculations,
          onGoToField: onGoToField,
          onCalculators: onCalculators,
        );
        if (s.labs.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NLCard(
                key: const ValueKey('lab-trends-empty'),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      context.tr(
                        'A chart shows here once a lab has two readings. The table shows every reading.',
                      ),
                      style: context.nlType.body.copyWith(
                        color: context.nl.muted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    buttons,
                  ],
                ),
              ),
              if (s.calculations.isNotEmpty) ...[
                const SizedBox(height: 12),
                calcs,
              ],
            ],
          );
        }
        final chart = _ChartCard(state: s);
        final table = _ValuesCard(state: s);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (s.outOfRange.isNotEmpty) ...[
              _OutOfRangeStrip(items: s.outOfRange, onOpen: cubit.select),
              const SizedBox(height: 12),
            ],
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _Chips(state: s)),
                  const SizedBox(width: 16),
                  _Buttons(
                    onAddReading: onAddReading,
                    onAddDay: onAddDay,
                    onTableView: onTableView,
                    compact: true,
                  ),
                ],
              )
            else ...[
              // Before the chart: after a long stay the values run on for pages.
              buttons,
              const SizedBox(height: 12),
              _Chips(state: s),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: wide ? 400 : double.infinity,
                ),
                child: NLSegmented(
                  key: const ValueKey('lab-range'),
                  options: [
                    context.tr('7 days'),
                    context.tr('30 days'),
                    context.tr('1 year'),
                    context.tr('All'),
                  ],
                  selected: s.range.index,
                  onSelect: (i) => cubit.setRange(LabRange.values[i]),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: chart),
                  const SizedBox(width: 16),
                  Expanded(flex: 2, child: table),
                ],
              )
            else ...[
              chart,
              const SizedBox(height: 12),
              table,
            ],
            if (s.calculations.isNotEmpty) ...[
              const SizedBox(height: 12),
              calcs,
            ],
          ],
        );
      },
    );
  }
}

String _value(num v) => formatComputedNumber(v);

String _withUnit(num v, String? unit) =>
    unit == null ? _value(v) : '${_value(v)} $unit';

class _OutOfRangeStrip extends StatelessWidget {
  const _OutOfRangeStrip({required this.items, required this.onOpen});

  final List<OutOfRangeLab> items;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return NLCard(
      key: const ValueKey('lab-out-of-range'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLCardTitle(
            context.tr('Out of range now'),
            icon: Icons.warning_amber_rounded,
            color: c.danger,
          ),
          Text(
            context.tr(
              'Latest value of each lab. ↑ above normal, ↓ below normal.',
            ),
            key: const ValueKey('lab-out-legend'),
            style: type.small.copyWith(fontSize: 12, color: c.muted),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final i in items)
                InkWell(
                  key: ValueKey('lab-out-${i.code}'),
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => onOpen(i.code),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: c.dangerFill,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: NLOwnText(
                            i.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type.small.copyWith(color: c.text),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            _withUnit(i.value, i.unit),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.ltr,
                            style: type.small.copyWith(
                              fontWeight: FontWeight.w700,
                              color: c.danger,
                            ),
                          ),
                        ),
                        _SideArrow(side: i.side),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            i.date == null
                                ? context.tr('Date unknown')
                                : context.nlDates('d MMM').format(i.date!),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type.small.copyWith(
                              fontSize: 12,
                              color: c.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SideArrow extends StatelessWidget {
  const _SideArrow({required this.side, this.color});

  final OutOfRange side;
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.tr(side == OutOfRange.high ? 'High' : 'Low'),
    child: Icon(
      side == OutOfRange.high
          ? Icons.arrow_upward_rounded
          : Icons.arrow_downward_rounded,
      size: 16,
      color: color ?? context.nl.danger,
    ),
  );
}

class _Chips extends StatelessWidget {
  const _Chips({required this.state});

  final LabTrendsState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LabTrendsCubit>();
    final withReadings = [
      for (final l in state.labs)
        if (l.count > 0) l,
    ];
    final shown = withReadings.take(LabTrendsView.chipCount).toList();
    final selected = state.labs.where((l) => l.code == state.selected);
    if (selected.isNotEmpty && !shown.contains(selected.first)) {
      shown.add(selected.first);
    }
    final more =
        state.chartable.length > shown.length ||
        withReadings.length > shown.length;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final l in shown)
          _Chip(
            key: ValueKey('lab-chip-${l.code}'),
            label: l.label,
            selected: l.code == state.selected,
            onTap: () => cubit.select(l.code),
          ),
        if (more)
          _Chip(
            key: const ValueKey('lab-chip-more'),
            label: context.tr('More…'),
            selected: false,
            onTap: () => _more(context, cubit),
          ),
      ],
    );
  }

  Future<void> _more(BuildContext context, LabTrendsCubit cubit) async {
    final labs = state.chartable;
    final code = await showCentersSheet<String>(
      context,
      builder: (sheet) => ListView(
        key: const ValueKey('lab-more-sheet'),
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text(
            sheet.tr('All labs'),
            style: sheet.nlType.heading2.copyWith(
              fontSize: 18,
              color: sheet.nl.text,
            ),
          ),
          const SizedBox(height: 8),
          for (final l in labs)
            ListTile(
              key: ValueKey('lab-more-${l.code}'),
              contentPadding: EdgeInsets.zero,
              title: NLOwnText(
                l.label,
                style: sheet.nlType.body.copyWith(color: sheet.nl.text),
              ),
              trailing: Text(
                sheet.trCount('{count} readings', l.count),
                style: sheet.nlType.small.copyWith(color: sheet.nl.muted),
              ),
              onTap: () => Navigator.of(sheet).pop(l.code),
            ),
        ],
      ),
    );
    if (code != null) await cubit.select(code);
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? c.text : c.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? c.text : c.border),
          ),
          child: Text(
            label,
            style: context.nlType.small.copyWith(
              fontWeight: FontWeight.w600,
              color: selected ? c.background : c.text,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.state});

  final LabTrendsState state;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final s = state.series;
    final lab = state.labs.where((l) => l.code == state.selected).firstOrNull;
    final title = s?.label ?? lab?.label ?? '';
    final unit = s?.unit ?? lab?.unit;
    final normal = s == null ? null : rangeText(s.refMin, s.refMax);
    Widget body;
    if (state.seriesFailed) {
      body = _Problem(
        onRetry: context.read<LabTrendsCubit>().retrySeries,
        compact: true,
      );
    } else if (s == null) {
      body = SizedBox(
        height: 220,
        child: Center(
          child: CircularProgressIndicator(strokeWidth: 2, color: c.muted),
        ),
      );
    } else if (s.points.isEmpty) {
      body = SizedBox(
        height: 120,
        child: Center(
          child: Text(
            context.tr(
              s.isEmpty
                  ? 'No readings in this period.'
                  : 'The dates of these readings are unknown, so there is no chart.',
            ),
            key: const ValueKey('lab-chart-empty'),
            textAlign: TextAlign.center,
            style: type.body.copyWith(color: c.muted),
          ),
        ),
      );
    } else {
      body = LabTrendChart(series: s);
    }
    return NLCard(
      key: const ValueKey('lab-chart-card'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: NLCardTitle(
                  unit == null ? title : '$title ($unit)',
                  icon: Icons.ssid_chart_rounded,
                ),
              ),
              if (state.seriesLoading && s != null)
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: c.muted,
                  ),
                ),
            ],
          ),
          if (normal != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                context
                    .tr('Normal {range}')
                    .replaceAll('{range}', context.ltr(normal)),
                key: const ValueKey('lab-normal-range'),
                style: type.small.copyWith(color: c.muted),
              ),
            ),
          const SizedBox(height: 12),
          body,
          if (s?.slope != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                context
                    .tr('Slope {value}')
                    .replaceAll(
                      '{value}',
                      context.ltr(
                        [
                          formatComputedNumber(s!.slope!.value, digits: 1),
                          ?s.slope!.unit,
                        ].join(' '),
                      ),
                    ),
                key: const ValueKey('lab-slope'),
                style: type.small.copyWith(color: c.text),
              ),
            ),
          if (s != null && s.shaded.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: c.dangerFill,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _shadeLegend(context, s),
                      key: const ValueKey('lab-shaded-legend'),
                      style: type.small.copyWith(color: c.muted),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

String _shadeLegend(BuildContext context, LabSeries s) {
  final labels = s.shaded.map((x) => x.label).whereType<String>().toSet();
  return labels.isEmpty ? context.tr('AKI periods') : labels.join(' · ');
}

class _ValuesCard extends StatelessWidget {
  const _ValuesCard({required this.state});

  final LabTrendsState state;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final s = state.series;
    if (s == null || s.isEmpty) return const SizedBox.shrink();
    final fmt = context.nlDates();
    final normal = rangeText(s.refMin, s.refMax);
    return NLCard(
      key: const ValueKey('lab-values'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLCardTitle(
            context.tr('Values'),
            icon: Icons.format_list_numbered_rounded,
          ),
          const SizedBox(height: 4),
          for (final (i, p) in <LabValue>[
            ...s.points.reversed,
            ...s.undated.reversed,
          ].indexed) ...[
            if (i > 0) Divider(height: 1, color: c.hairline),
            Padding(
              key: ValueKey('lab-value-$i'),
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      [
                        if (p is! LabPoint)
                          context.tr('Date unknown')
                        else if (p.isDischarge)
                          fmt.format(p.date)
                        else
                          p.moment.label(context),
                        if (p.isDischarge) context.tr('On discharge'),
                      ].join(' · '),
                      style: type.small.copyWith(color: c.muted),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                _withUnit(p.value, s.unit),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textDirection: TextDirection.ltr,
                                style: type.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: s.isUnusual(p)
                                      ? c.danger
                                      : s.outOf(p) == null
                                      ? c.text
                                      : c.warning,
                                ),
                              ),
                            ),
                            if (s.outOf(p) case final side?)
                              _SideArrow(
                                side: side,
                                color: s.isUnusual(p) ? c.danger : c.warning,
                              ),
                          ],
                        ),
                        if (s.outOf(p) != null && normal != null)
                          Text(
                            '($normal)',
                            textDirection: TextDirection.ltr,
                            style: type.small.copyWith(color: c.muted),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Buttons extends StatelessWidget {
  const _Buttons({
    this.onAddReading,
    this.onAddDay,
    this.onTableView,
    this.compact = false,
  });

  /// Normal-size buttons beside the chips (desktop) instead of a full row.
  final bool compact;

  final VoidCallback? onAddReading;
  final VoidCallback? onAddDay;
  final VoidCallback? onTableView;

  @override
  Widget build(BuildContext context) {
    final add = onAddReading == null
        ? null
        : NLPrimaryButton(
            key: const ValueKey('lab-add-reading'),
            icon: Icons.add_rounded,
            label: context.tr('Add reading'),
            onPressed: onAddReading,
            expand: !compact,
            arrow: !compact,
            height: compact ? 40 : NewLookMetrics.buttonHeight,
            fontSize: compact ? 14 : 15,
          );
    Widget second(String key, IconData icon, String label, VoidCallback open) =>
        NLSecondaryButton(
          key: ValueKey(key),
          icon: icon,
          label: context.tr(label),
          onPressed: open,
          height: compact ? 40 : 52,
          fontSize: compact ? 14 : 15,
        );
    final day = onAddDay == null
        ? null
        : second(
            'lab-add-day',
            Icons.playlist_add_rounded,
            "Add a day's labs",
            onAddDay!,
          );
    final table = onTableView == null
        ? null
        : second(
            'lab-table-view',
            Icons.table_chart_outlined,
            'Table view',
            onTableView!,
          );
    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (table != null) IntrinsicWidth(child: table),
          if (day != null) ...[
            const SizedBox(width: 8),
            IntrinsicWidth(child: day),
          ],
          if (add != null) ...[const SizedBox(width: 8), add],
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?day,
        if (day != null) const SizedBox(height: 10),
        Row(
          children: [
            if (add != null) Expanded(child: add),
            if (add != null && table != null) const SizedBox(width: 12),
            if (table != null) Expanded(child: table),
          ],
        ),
      ],
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Column(
      key: const ValueKey('lab-trends-skeleton'),
      children: [
        for (final h in [36.0, 48.0, 240.0])
          Container(
            height: h,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: c.segmentTrack,
              borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
            ),
          ),
      ],
    );
  }
}

class _Problem extends StatelessWidget {
  const _Problem({required this.onRetry, this.compact = false});

  final VoidCallback onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) => Column(
    key: const ValueKey('lab-trends-problem'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NLNotice(
        text: context.tr("Couldn't load. Try again."),
        kind: NLNoticeKind.warning,
        icon: Icons.warning_amber_rounded,
      ),
      SizedBox(height: compact ? 8 : 12),
      NLSecondaryButton(
        key: const ValueKey('lab-trends-retry'),
        icon: Icons.refresh_rounded,
        label: context.tr('Retry'),
        onPressed: onRetry,
      ),
    ],
  );
}
