import 'dart:math' as math;

import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;

import '../../../exports.dart';
import '../../v4_form/domain/number_range.dart' show RangeCheck;
import '../../v4_form/presentation/widgets/section_form_look.dart'
    show SectionFormHeader;
import '../../v4_patient_api/patient_api_models.dart' show Observation;
import '../../v4_patient_api/patient_api_v4.dart';
import '../data/lab_trends_api.dart';
import '../domain/lab_table.dart';
import '../domain/lab_trends.dart' show LabRange;
import 'add_reading_sheet.dart';
import 'lab_day_sheet.dart';
import 'labs_table_cubit.dart';
import 'labs_table_look.dart';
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
      phoneHeader: SectionFormHeader(
        title: context.tr('Labs'),
        subtitle: patientName,
      ),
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

  static const _labWidth = 140.0;
  static const _dateWidth = 92.0;
  static const _wideDate = 160.0;
  static const _rowHeight = 68.0;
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
          Widget block(double h) => NLSkeletonBlock(h);
          return Column(
            key: const ValueKey('labs-skeleton'),
            children: [
              Row(
                children: [
                  Expanded(child: block(52)),
                  const SizedBox(width: 10),
                  Expanded(child: block(52)),
                ],
              ),
              const SizedBox(height: 14),
              block(260),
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
        LabsAction addDay({bool detailed = false}) => LabsAction(
          key: const ValueKey('labs-add-day'),
          icon: Icons.playlist_add_rounded,
          label: context.tr("Add a day's labs"),
          detail: detailed
              ? context.tr('Several results from the same day')
              : null,
          onPressed: () => _addDay(context),
        );
        LabsAction addOne({bool detailed = false}) => LabsAction(
          key: const ValueKey('labs-add'),
          icon: Icons.add_rounded,
          label: context.tr('Add reading'),
          detail: detailed ? context.tr('One lab result') : null,
          primary: true,
          onPressed: () => _add(context),
        );
        if (t.isEmpty) {
          return Padding(
            key: const ValueKey('labs-empty'),
            padding: const EdgeInsets.only(top: 12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: HomeSurface(
                  radius: 24,
                  padding: const EdgeInsets.fromLTRB(18, 26, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: LabsEmptyArt()),
                      const SizedBox(height: 18),
                      Text(
                        context.tr('Add the first reading'),
                        textAlign: TextAlign.center,
                        style: type.heading2.copyWith(
                          fontSize: 20,
                          color: c.text,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.tr(
                          'Lab results will appear here, arranged by date.',
                        ),
                        textAlign: TextAlign.center,
                        style: type.small.copyWith(
                          height: 1.45,
                          color: c.muted,
                        ),
                      ),
                      if (canEdit) ...[
                        const SizedBox(height: 22),
                        addOne(detailed: true),
                        const SizedBox(height: 10),
                        addDay(detailed: true),
                      ] else
                        const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        final rows = t.rowsWithReadings;
        final dates = context.nlDates('d MMM yy');
        Widget head(
          String text, {
          Key? key,
          Color? fill,
          double? width,
          double start = 12,
        }) => Container(
          key: key,
          width: width,
          height: _headHeight,
          alignment: AlignmentDirectional.centerStart,
          padding: EdgeInsetsDirectional.only(start: start, end: 4),
          color: fill,
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: type.small.copyWith(
              fontSize: 12,
              height: 1.2,
              fontWeight: FontWeight.w600,
              color: fill == null ? c.muted : c.warning,
            ),
          ),
        );
        final labColumn = Column(
          children: [
            head(context.tr('Lab'), width: _labWidth, start: 14),
            for (final r in rows)
              Container(
                key: ValueKey('lab-row-${r.key}'),
                width: _labWidth,
                height: _rowHeight,
                padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 8, 0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NLOwnText(
                      r.nameWithoutUnit,
                      maxLines: r.extra ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: type.small.copyWith(
                        fontSize: 13.5,
                        height: 1.25,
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
              fontSize: 13.5,
              height: 1.3,
              color: color,
              fontWeight: check == RangeCheck.ok
                  ? FontWeight.w500
                  : FontWeight.w700,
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
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: list.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: ExcludeSemantics(
                      child: Container(width: 10, height: 2, color: c.hairline),
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: fill ?? labsInset(c),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: body,
                  ),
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
            if (canEdit) ...[
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: addDay()),
                        const SizedBox(width: 10),
                        Expanded(child: addOne()),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            HomeSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const LabsTableTitle(),
                  Stack(
                    children: [
                      // The rows' lines run on where few dates end.
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: IgnorePointer(
                          child: Column(
                            children: [
                              Container(
                                height: _headHeight,
                                decoration: BoxDecoration(
                                  color: labsInset(c),
                                  border: Border.symmetric(
                                    horizontal: BorderSide(
                                      color: c.hairline.withValues(alpha: .7),
                                    ),
                                  ),
                                ),
                              ),
                              for (final _ in rows)
                                Container(
                                  height: _rowHeight,
                                  decoration: BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        color: c.hairline.withValues(alpha: .7),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DecoratedBox(
                            position: DecorationPosition.foreground,
                            decoration: BoxDecoration(
                              border: BorderDirectional(
                                end: BorderSide(
                                  color: c.hairline.withValues(alpha: .7),
                                ),
                              ),
                            ),
                            child: labColumn,
                          ),
                          Expanded(
                            // Few dates share the width; many scroll sideways.
                            child: LayoutBuilder(
                              builder: (context, box) {
                                final width = math.max(
                                  _dateWidth,
                                  math.min(
                                    _wideDate,
                                    box.maxWidth / t.dates.length,
                                  ),
                                );
                                return _DateColumns(
                                  key: ValueKey('labs-strip-${t.dates.length}'),
                                  count: t.dates.length,
                                  width: width,
                                  viewport: box.maxWidth,
                                  height:
                                      _headHeight + rows.length * _rowHeight,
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
                                          fill: d == null
                                              ? c.warningFill
                                              : null,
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
                    ],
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
