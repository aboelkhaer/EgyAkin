import 'dart:math' as math;

import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_form/domain/number_range.dart' show RangeCheck;
import '../../v4_patient_api/patient_api_models.dart' show Observation;
import '../../v4_patient_api/patient_api_v4.dart';
import '../domain/lab_table.dart';
import 'add_reading_sheet.dart';
import 'labs_table_cubit.dart';
import 'readings_sheet.dart';

/// The lab × date table as its own page (spec 2.8).
class LabsTablePage extends StatelessWidget {
  const LabsTablePage({
    super.key,
    required this.patientId,
    this.api,
    this.canEdit = true,
    this.episodes = const [],
    this.onChanged,
  });

  /// After a reading was added, corrected or deleted here.
  final VoidCallback? onChanged;

  final String patientId;
  final PatientApiV4? api;
  final bool canEdit;

  /// Open episodes a new reading can belong to.
  final List<({String id, String name})> episodes;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => LabsTableCubit(
      api ?? sl<PatientApiV4>(),
      patientId,
      episodeIds: [for (final e in episodes) e.id],
      onChanged: onChanged,
      track: (e, p) => unawaited(AppAnalytics.track(e, p)),
    )..load(),
    child: NLPageScaffold(
      title: context.tr('Labs'),
      maxWidth: 1100,
      desktopMaxWidth: ContentWidth.dashboard,
      child: LabsTableView(canEdit: canEdit, episodes: episodes),
    ),
  );
}

class LabsTableView extends StatelessWidget {
  const LabsTableView({
    super.key,
    this.canEdit = true,
    this.episodes = const [],
  });

  final bool canEdit;
  final List<({String id, String name})> episodes;

  static const _labWidth = 150.0;
  static const _dateWidth = 92.0;
  static const _wideDate = 160.0;
  static const _rowHeight = 66.0;
  static const _headHeight = 40.0;

  Future<void> _add(BuildContext context) async {
    final cubit = context.read<LabsTableCubit>();
    final warning = await showCentersSheet<String>(
      context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: AddReadingSheet(episodes: episodes),
      ),
    );
    if (warning != null && warning.isNotEmpty && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(warning)));
    }
  }

  /// The readings behind one cell: who entered them, and Edit and Delete
  /// where this doctor may.
  void _open(BuildContext context, LabRow row, DateTime? day) {
    final cubit = context.read<LabsTableCubit>();
    unawaited(
      showReadingsSheet(
        context,
        api: cubit,
        lab: row,
        onChanged: cubit.readingsChanged,
        where: (o) {
          if (row.extra != (o.typedName != null)) return false;
          if (row.extra && 'x${o.typedName!.toLowerCase()}' != row.key) {
            return false;
          }
          return LabTable.dayKey(o.observedAt?.toLocal()) ==
              LabTable.dayKey(day);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return BlocBuilder<LabsTableCubit, LabsTableState>(
      builder: (context, s) {
        final cubit = context.read<LabsTableCubit>();
        if (s.loading && s.table.rows.isEmpty) {
          return Column(
            key: const ValueKey('labs-skeleton'),
            children: [
              for (final h in [40.0, 160.0])
                Container(
                  height: h,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: c.segmentTrack,
                    borderRadius: BorderRadius.circular(
                      NewLookMetrics.cardRadius,
                    ),
                  ),
                ),
            ],
          );
        }
        if (s.failed) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NLNotice(
                text: context.tr("Couldn't load. Try again."),
                kind: NLNoticeKind.warning,
                icon: Icons.warning_amber_rounded,
              ),
              const SizedBox(height: 12),
              NLSecondaryButton(
                key: const ValueKey('labs-retry'),
                icon: Icons.refresh_rounded,
                label: context.tr('Retry'),
                onPressed: cubit.load,
              ),
            ],
          );
        }
        final t = s.table;
        final addButton = canEdit
            ? NLPrimaryButton(
                key: const ValueKey('labs-add'),
                icon: Icons.add_rounded,
                label: context.tr('Add reading'),
                onPressed: () => _add(context),
              )
            : null;
        if (t.isEmpty) {
          return Column(
            key: const ValueKey('labs-empty'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Icon(Icons.science_outlined, size: 40, color: c.muted),
              const SizedBox(height: 8),
              Text(
                context.tr('Add the first reading'),
                textAlign: TextAlign.center,
                style: type.label.copyWith(color: c.text),
              ),
              const SizedBox(height: 16),
              ?addButton,
            ],
          );
        }
        final rows = t.rowsWithReadings;
        final dates = context.nlDates('d MMM yy');
        Widget head(String text, {Key? key, Color? fill, double? width}) =>
            Container(
              key: key,
              width: width,
              height: _headHeight,
              alignment: AlignmentDirectional.centerStart,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: fill,
                border: Border(bottom: BorderSide(color: c.hairline)),
              ),
              child: Text(
                text,
                style: type.small.copyWith(fontSize: 12, color: c.muted),
              ),
            );
        final labColumn = Column(
          children: [
            head(context.tr('Lab'), width: _labWidth),
            for (final r in rows)
              Container(
                key: ValueKey('lab-row-${r.key}'),
                width: _labWidth,
                height: _rowHeight,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.hairline)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NLOwnText(
                      r.nameWithoutUnit,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.small.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.text,
                      ),
                    ),
                    if (r.extra)
                      Container(
                        key: ValueKey('lab-not-reviewed-${r.key}'),
                        margin: const EdgeInsets.only(top: 2),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: c.segmentTrack,
                          borderRadius: BorderRadius.circular(
                            NewLookMetrics.pillRadius,
                          ),
                        ),
                        child: Text(
                          context.tr('Not reviewed'),
                          style: type.small.copyWith(
                            fontSize: 11,
                            color: c.muted,
                          ),
                        ),
                      )
                    else
                      Text(
                        [?r.unit, ?r.range.normalHint].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                        style: type.small.copyWith(
                          fontSize: 11,
                          color: c.muted,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        );
        Widget cell(LabRow r, DateTime? day, double width) {
          final list = t.cell(r, day);
          final check = _worst(r, list);
          final fill = switch (check) {
            RangeCheck.hard || RangeCheck.soft => c.dangerFill,
            RangeCheck.outsideNormal => c.warningFill,
            _ => null,
          };
          final color = switch (check) {
            RangeCheck.hard || RangeCheck.soft => c.danger,
            RangeCheck.outsideNormal => c.warning,
            _ => c.text,
          };
          final entered = [
            for (final o in list)
              if (o.originalValue != null && o.originalUnit != null)
                '${LabTable.number(o.originalValue!)} ${o.originalUnit}',
          ];
          Widget body = Text(
            list.map((o) => _value(context, r, o)).join('\n'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textDirection: TextDirection.ltr,
            style: type.small.copyWith(
              color: color,
              fontWeight: check == RangeCheck.ok ? null : FontWeight.w600,
            ),
          );
          if (entered.isNotEmpty) {
            body = Tooltip(
              message: '${context.tr('As entered')}: ${entered.join(', ')}',
              triggerMode: TooltipTriggerMode.longPress,
              child: body,
            );
          }
          final box = Container(
            key: list.isEmpty
                ? null
                : ValueKey('lab-cell-${r.key}-${LabTable.dayKey(day)}'),
            width: width,
            height: _rowHeight,
            alignment: AlignmentDirectional.centerStart,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: fill,
              border: Border(bottom: BorderSide(color: c.hairline)),
            ),
            child: body,
          );
          if (list.isEmpty) return box;
          return Semantics(
            button: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _open(context, r, day),
              child: MouseRegion(cursor: SystemMouseCursors.click, child: box),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NLCard(
              padding: EdgeInsets.zero,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  labColumn,
                  Expanded(
                    // Few dates share the width; many scroll sideways.
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final width = math.max(
                          _dateWidth,
                          math.min(_wideDate, box.maxWidth / t.dates.length),
                        );
                        // Only the dates on screen are built: a long stay
                        // has thousands of cells.
                        return SizedBox(
                          height: _headHeight + rows.length * _rowHeight,
                          child: ListView.builder(
                            key: const ValueKey('labs-dates'),
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.zero,
                            itemExtent: width,
                            itemCount: t.dates.length,
                            itemBuilder: (context, i) {
                              final d = t.dates[i];
                              return Column(
                                children: [
                                  head(
                                    d == null
                                        ? context.tr('No date')
                                        : dates.format(d),
                                    key: d == null
                                        ? const ValueKey('labs-no-date')
                                        : null,
                                    fill: d == null ? c.warningFill : null,
                                    width: width,
                                  ),
                                  for (final r in rows) cell(r, d, width),
                                ],
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            if (addButton != null) ...[const SizedBox(height: 12), addButton],
          ],
        );
      },
    );
  }

  /// Kept in a unit of its own ("60 %"), not the row's main one.
  static bool _inOtherUnit(LabRow r, Observation o) =>
      !r.extra && r.unit != null && o.unit != null && o.unit != r.unit;

  /// The number; with its unit when that is not the row's.
  static String _value(BuildContext context, LabRow r, Observation o) {
    final value = o.value != null
        ? LabTable.number(o.value!)
        : (o.valueText ?? '—');
    if (o.isUnitUnknown) return '$value · ${context.tr('unit unknown')}';
    return _inOtherUnit(r, o) ? '$value ${o.unit}' : value;
  }

  static RangeCheck _worst(LabRow r, List<Observation> list) {
    var worst = RangeCheck.ok;
    for (final o in list) {
      final v = o.value;
      // The normal range is in the main unit: nothing to compare with.
      if (v == null || o.isUnitUnknown || _inOtherUnit(r, o)) continue;
      final c = r.range.check(v.toDouble());
      if (c.index > worst.index) worst = c;
    }
    return worst;
  }
}
