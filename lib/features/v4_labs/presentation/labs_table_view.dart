import 'dart:math' as math;

import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;

import '../../../exports.dart';
import '../../v4_form/domain/number_range.dart' show RangeCheck;
import '../../v4_patient_api/patient_api_models.dart' show Observation;
import '../../v4_patient_api/patient_api_v4.dart';
import '../data/lab_trends_api.dart';
import '../domain/lab_table.dart';
import '../domain/lab_trends.dart' show LabRange;
import 'add_reading_sheet.dart';
import 'lab_day_sheet.dart';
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
    this.patientName,
    this.trendsApi,
  });

  /// Whose labs these are, under the title.
  final String? patientName;

  /// Where the eGFR row comes from; the app's own when null.
  final LabTrendsApi? trendsApi;

  /// After a reading was added, corrected or deleted here.
  final VoidCallback? onChanged;

  final String patientId;
  final PatientApiV4? api;
  final bool canEdit;

  /// Open episodes a new reading can belong to.
  final List<({String id, String name})> episodes;

  LabTrendsApi? get _trends =>
      trendsApi ??
      (sl.isRegistered<LabTrendsApi>() ? sl<LabTrendsApi>() : null);

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => LabsTableCubit(
      api ?? sl<PatientApiV4>(),
      patientId,
      egfr: switch (_trends) {
        final trends? => () => trends.series(
          patientId,
          LabTable.egfrKey,
          LabRange.all,
        ),
        null => null,
      },
      episodeIds: [for (final e in episodes) e.id],
      onChanged: onChanged,
      track: (e, p) => unawaited(AppAnalytics.track(e, p)),
    )..load(),
    child: NLPageScaffold(
      title: context.tr('Labs'),
      subtitle: patientName,
      subtitleOnPhone: true,
      maxWidth: 1100,
      desktopMaxWidth: ContentWidth.dashboard,
      child: LabsTableView(
        canEdit: canEdit,
        episodes: episodes,
        patientName: patientName,
      ),
    ),
  );
}

class LabsTableView extends StatelessWidget {
  const LabsTableView({
    super.key,
    this.canEdit = true,
    this.episodes = const [],
    this.patientName,
  });

  final bool canEdit;
  final List<({String id, String name})> episodes;
  final String? patientName;

  static const _labWidth = 150.0;
  static const _dateWidth = 92.0;
  static const _wideDate = 160.0;
  static const _rowHeight = 66.0;
  static const _headHeight = 40.0;

  Future<void> _add(BuildContext context) => AddReadingSheet.show(
    context,
    cubit: context.read<LabsTableCubit>(),
    episodes: episodes,
    patientName: patientName,
  );

  Future<void> _addDay(BuildContext context) => showLabDaySheet(
    context,
    cubit: context.read<LabsTableCubit>(),
    episodes: episodes,
    patientName: patientName,
  );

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
          return LabTable.dayKey(o.moment?.day) == LabTable.dayKey(day);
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
        final addButtons = canEdit
            ? Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    IntrinsicWidth(
                      child: NLSecondaryButton(
                        key: const ValueKey('labs-add-day'),
                        icon: Icons.playlist_add_rounded,
                        label: context.tr("Add a day's labs"),
                        onPressed: () => _addDay(context),
                        height: 40,
                        fontSize: 14,
                      ),
                    ),
                    IntrinsicWidth(
                      child: NLPrimaryButton(
                        key: const ValueKey('labs-add'),
                        icon: Icons.add_rounded,
                        label: context.tr('Add reading'),
                        onPressed: () => _add(context),
                        arrow: false,
                        height: 40,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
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
              ?addButtons,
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
                      maxLines: r.extra ? 1 : 2,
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
          // A worked out value has no readings to open.
          if (list.isEmpty || r.computed) return box;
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
            if (addButtons != null) ...[
              addButtons,
              const SizedBox(height: 12),
            ],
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
                        return _DateColumns(
                          key: ValueKey('labs-strip-${t.dates.length}'),
                          count: t.dates.length,
                          width: width,
                          viewport: box.maxWidth,
                          height: _headHeight + rows.length * _rowHeight,
                          itemBuilder: (context, i) {
                            final d = t.dates[i];
                            return Column(
                              children: [
                                head(
                                  d == null
                                      ? context.tr('Date unknown')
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
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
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
        ? LabTable.shown(o.value!)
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

/// The date columns, oldest first from left to right in both languages, like
/// the chart. Many dates scroll sideways and open on the newest: a computer
/// gets a scroll bar that always shows and can drag, a phone sees the edge
/// fade while there is more.
class _DateColumns extends StatefulWidget {
  const _DateColumns({
    super.key,
    required this.count,
    required this.width,
    required this.viewport,
    required this.height,
    required this.itemBuilder,
  });

  final int count;
  final double width;

  /// The room there is for the columns.
  final double viewport;
  final double height;
  final IndexedWidgetBuilder itemBuilder;

  @override
  State<_DateColumns> createState() => _DateColumnsState();
}

class _DateColumnsState extends State<_DateColumns> {
  static const _barHeight = 14.0;

  double get _overflow =>
      math.max(0, widget.count * widget.width - widget.viewport);

  late final ScrollController _scroll = ScrollController(
    initialScrollOffset: _overflow,
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// A soft edge on the side where more dates wait.
  Widget _fade(BuildContext context, {required bool left}) {
    final surface = context.nl.surface;
    return Positioned(
      left: left ? 0 : null,
      right: left ? null : 0,
      top: 0,
      bottom: 0,
      width: 28,
      child: IgnorePointer(
        child: ListenableBuilder(
          listenable: _scroll,
          builder: (context, child) {
            final at = _scroll.hasClients ? _scroll.offset : _overflow;
            final more = left ? at > 4 : at < _overflow - 4;
            return AnimatedOpacity(
              opacity: more ? 1 : 0,
              duration: const Duration(milliseconds: 120),
              child: child,
            );
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: left ? Alignment.centerLeft : Alignment.centerRight,
                end: left ? Alignment.centerRight : Alignment.centerLeft,
                colors: [surface, surface.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scrolls = _overflow > 1;
    final besideNames = Directionality.of(context) == TextDirection.rtl
        ? math.max(0.0, widget.viewport - widget.count * widget.width)
        : 0.0;
    // Only the dates on screen are built: a long stay has thousands of cells.
    final list = ListView.builder(
      key: const ValueKey('labs-dates'),
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      // A few dates stay beside the lab names, which an Arabic page has on
      // the right.
      padding: EdgeInsets.only(left: besideNames),
      itemExtent: widget.width,
      itemCount: widget.count,
      itemBuilder: (context, i) => Align(
        alignment: Alignment.topLeft,
        child: widget.itemBuilder(context, i),
      ),
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: widget.height + (scrolls ? _barHeight : 0),
        child: Stack(
          children: [
            ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                scrollbars: false,
                dragDevices: PointerDeviceKind.values.toSet(),
              ),
              child: Scrollbar(
                key: const ValueKey('labs-scrollbar'),
                controller: _scroll,
                thumbVisibility: scrolls,
                child: list,
              ),
            ),
            if (scrolls) ...[
              _fade(context, left: true),
              _fade(context, left: false),
            ],
          ],
        ),
      ),
    );
  }
}
