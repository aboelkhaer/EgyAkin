import 'package:egy_akin/app/utilities/counted_text.dart';
import 'dart:math' as math;

import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_form/domain/computed_details.dart';
import '../domain/lab_trends.dart';

/// A lab's trend drawn from its points (spec 4.10): the normal range as a
/// band, G-stage bands (eGFR) and shaded periods (AKI on creatinine) when
/// the server sends them. A normal point is calm, one outside the normal
/// range is marked and an unusual one is marked stronger. A press on a point,
/// or the mouse over it, shows its value and date. Time runs left to right in
/// Arabic too, like the values table's dates.
class LabTrendChart extends StatefulWidget {
  const LabTrendChart({super.key, required this.series, this.height = 220});

  final LabSeries series;
  final double height;

  @override
  State<LabTrendChart> createState() => _LabTrendChartState();
}

class _LabTrendChartState extends State<LabTrendChart> {
  /// How far from a point a press still means it.
  static const _reach = 32.0;

  /// The place of the point whose value shows.
  int? _picked;

  LabSeries get _series => widget.series;

  @override
  void didUpdateWidget(LabTrendChart old) {
    super.didUpdateWidget(old);
    if (old.series != widget.series) _picked = null;
  }

  void _pick(Offset at, Size size) {
    final geometry = LabChartGeometry(_series, size);
    int? nearest;
    var best = _reach;
    for (final (i, p) in _series.points.indexed) {
      final distance = (geometry.of(p) - at).distance;
      if (distance <= best) {
        best = distance;
        nearest = i;
      }
    }
    if (nearest != _picked) setState(() => _picked = nearest);
  }

  Widget _label(BuildContext context, LabPoint p, Size size) {
    final c = context.nl;
    final type = context.nlType;
    final at = LabChartGeometry(_series, size).of(p);
    const width = 168.0;
    final value = formatComputedNumber(p.value);
    final unit = _series.unit;
    return Positioned(
      left: (at.dx - width / 2).clamp(0.0, math.max(0.0, size.width - width)),
      top: at.dy > 64 ? null : at.dy + 12,
      bottom: at.dy > 64 ? size.height - at.dy + 12 : null,
      width: width,
      child: IgnorePointer(
        child: Center(
          child: Container(
            key: const ValueKey('lab-point-label'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: c.text,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  unit == null ? value : '$value $unit',
                  textAlign: TextAlign.center,
                  style: type.small.copyWith(
                    fontWeight: FontWeight.w700,
                    color: c.surface,
                  ),
                ),
                Text(
                  p.moment.label(context),
                  style: type.small.copyWith(fontSize: 12, color: c.surface),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final palette = LabChartPalette(
      line: c.muted,
      point: c.info,
      outside: c.warning,
      danger: c.danger,
      normalBand: c.successFill,
      stageBand: c.segmentTrack,
      shade: c.dangerFill,
      grid: c.hairline,
      label: c.muted,
      surface: c.surface,
    );
    final points = _series.points;
    final long =
        points.isNotEmpty &&
        points.last.date.difference(points.first.date).inDays > 300;
    // Read in the direction of the page, before the chart turns it.
    final dates = context.nlDates(long ? 'MMM yy' : 'd MMM');
    final picked = _picked;
    return Semantics(
      label: context.trCount('{lab} chart, {count} readings', points.length)
          .replaceAll('{lab}', _series.label),
      child: SizedBox(
        key: ValueKey('lab-chart-${_series.code}'),
        height: widget.height,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, box) {
            final size = Size(box.maxWidth, widget.height);
            return MouseRegion(
              onHover: (e) => _pick(e.localPosition, size),
              onExit: (_) => setState(() => _picked = null),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (e) => _pick(e.localPosition, size),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: LabTrendPainter(
                          series: _series,
                          palette: palette,
                          textStyle: context.nlType.small.copyWith(
                            fontSize: 11,
                          ),
                          dateLabels: [
                            for (final p in points) dates.format(p.date),
                          ],
                          picked: picked,
                        ),
                      ),
                    ),
                    if (picked != null && picked < points.length)
                      _label(context, points[picked], size),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class LabChartPalette {
  const LabChartPalette({
    required this.line,
    required this.point,
    required this.outside,
    required this.danger,
    required this.normalBand,
    required this.stageBand,
    required this.shade,
    required this.grid,
    required this.label,
    required this.surface,
  });

  final Color line;
  final Color point;

  /// A point outside the normal range; [danger] when it is unusual.
  final Color outside;
  final Color danger;
  final Color normalBand;
  final Color stageBand;
  final Color shade;
  final Color grid;
  final Color label;
  final Color surface;

  @override
  bool operator ==(Object other) =>
      other is LabChartPalette &&
      other.line == line &&
      other.point == point &&
      other.outside == outside &&
      other.danger == danger &&
      other.normalBand == normalBand &&
      other.stageBand == stageBand &&
      other.shade == shade &&
      other.grid == grid &&
      other.label == label &&
      other.surface == surface;

  @override
  int get hashCode => Object.hash(
    line,
    point,
    outside,
    danger,
    normalBand,
    stageBand,
    shade,
    grid,
    label,
    surface,
  );
}

/// The value and time windows a chart shows. Never zero-wide: one point,
/// equal values or one date still get a usable scale.
class LabChartScale {
  LabChartScale._(this.yMin, this.yMax, this.step, this.t0, this.t1);

  factory LabChartScale.of(LabSeries s) {
    final values = [
      for (final p in s.points) p.value.toDouble(),
      if (s.refMin != null) s.refMin!.toDouble(),
      if (s.refMax != null) s.refMax!.toDouble(),
    ];
    var lo = values.isEmpty ? 0.0 : values.reduce(math.min);
    var hi = values.isEmpty ? 1.0 : values.reduce(math.max);
    final pad = hi == lo ? math.max(lo.abs() * 0.1, 1.0) : (hi - lo) * 0.08;
    final allPositive = lo >= 0;
    lo -= pad;
    hi += pad;
    if (allPositive && lo < 0) lo = 0;
    final step = _roundStep((hi - lo) / 4);
    // Off by a hair of a step (0.30000000000000004) is on the step.
    lo = (lo / step + 1e-9).floorToDouble() * step;
    hi = (hi / step - 1e-9).ceilToDouble() * step;
    final dates = [for (final p in s.points) p.at.millisecondsSinceEpoch];
    final t0 = dates.isEmpty ? 0 : dates.reduce(math.min);
    final t1 = dates.isEmpty ? 0 : dates.reduce(math.max);
    return LabChartScale._(lo, hi, step, t0, t1);
  }

  /// 1, 2 or 5 of a power of ten, at or above [raw]: 0.63 is 1, 0.13 is 0.2.
  static double _roundStep(double raw) {
    final power = math
        .pow(10, (math.log(raw) / math.ln10).floor())
        .toDouble();
    for (final f in const [1, 2, 5]) {
      if (raw <= f * power * (1 + 1e-9)) return f * power;
    }
    return 10 * power;
  }

  final double yMin;
  final double yMax;

  /// Between two lines of the side.
  final double step;

  /// The round numbers on the side, from the bottom.
  List<double> get ticks => [
    for (var i = 0; i <= ((yMax - yMin) / step).round(); i++) yMin + i * step,
  ];

  /// A tick as it is written: only the decimals its step needs.
  String tickLabel(double v) => v.toStringAsFixed(
    step >= 1 ? 0 : (-(math.log(step) / math.ln10) - 1e-9).ceil(),
  );

  final int t0;
  final int t1;

  bool get oneDate => t0 == t1;

  /// 0 (oldest) to 1 (newest); 0.5 when every point is on one date.
  double xOf(DateTime d) {
    if (oneDate) return 0.5;
    final t = d.millisecondsSinceEpoch.clamp(t0, t1);
    return (t - t0) / (t1 - t0);
  }

  /// 0 (bottom) to 1 (top), clamped.
  double yOf(num v) => ((v - yMin) / (yMax - yMin)).clamp(0.0, 1.0);
}

/// Where each point of a chart of one size stands.
class LabChartGeometry {
  LabChartGeometry(LabSeries series, Size size)
    : scale = LabChartScale.of(series),
      plot = Rect.fromLTRB(
        left,
        top,
        size.width - right,
        size.height - bottom,
      );

  static const left = 44.0;
  static const right = 16.0;
  static const top = 8.0;
  static const bottom = 24.0;

  final LabChartScale scale;
  final Rect plot;

  double x(DateTime d) => plot.left + scale.xOf(d) * plot.width;
  double y(num v) => plot.bottom - scale.yOf(v) * plot.height;
  Offset of(LabPoint p) => Offset(x(p.at), y(p.value));
}

class LabTrendPainter extends CustomPainter {
  LabTrendPainter({
    required this.series,
    required this.palette,
    required this.textStyle,
    this.dateLabels = const [],
    this.picked,
  });

  /// The date under each point, as the page writes it.
  final List<String> dateLabels;

  /// The place of the point that is pressed.
  final int? picked;
  final LabSeries series;
  final LabChartPalette palette;
  final TextStyle textStyle;

  TextPainter _text(String s, Color color, {double? maxWidth}) => TextPainter(
    text: TextSpan(
      text: s,
      style: textStyle.copyWith(color: color),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: maxWidth ?? double.infinity);

  @override
  void paint(Canvas canvas, Size size) {
    if (series.points.isEmpty || size.width < LabChartGeometry.left + LabChartGeometry.right + 10) return;
    final geometry = LabChartGeometry(series, size);
    final scale = geometry.scale;
    final plot = geometry.plot;
    final x = geometry.x;
    final y = geometry.y;

    canvas.save();
    canvas.clipRect(plot);

    // G-stage bands, alternating, labelled at the right edge.
    for (final (i, b) in series.bands.indexed) {
      final top = y(b.max ?? scale.yMax);
      final bottom = y(b.min ?? scale.yMin);
      if (bottom - top < 1) continue;
      if (i.isEven) {
        canvas.drawRect(
          Rect.fromLTRB(plot.left, top, plot.right, bottom),
          Paint()..color = palette.stageBand.withValues(alpha: 0.55),
        );
      }
      final t = _text(b.label, palette.label);
      if (bottom - top >= t.height) {
        t.paint(
          canvas,
          Offset(plot.right - t.width - 4, top + (bottom - top - t.height) / 2),
        );
      }
    }

    // Normal range band.
    if (series.hasRange) {
      final top = y(series.refMax ?? scale.yMax);
      final bottom = y(series.refMin ?? scale.yMin);
      canvas.drawRect(
        Rect.fromLTRB(plot.left, top, plot.right, bottom),
        Paint()..color = palette.normalBand.withValues(alpha: 0.7),
      );
    }

    // Shaded periods (AKI episodes).
    for (final s in series.shaded) {
      final end = s.to ?? DateTime.fromMillisecondsSinceEpoch(scale.t1);
      if (end.millisecondsSinceEpoch < scale.t0 ||
          s.from.millisecondsSinceEpoch > scale.t1) {
        continue;
      }
      var l = x(s.from), r = x(end);
      if (r - l < 6) {
        l -= 3;
        r += 3;
      }
      canvas.drawRect(
        Rect.fromLTRB(l, plot.top, r, plot.bottom),
        Paint()..color = palette.shade.withValues(alpha: 0.8),
      );
    }
    canvas.restore();

    // Grid lines and value labels.
    final grid = Paint()
      ..color = palette.grid
      ..strokeWidth = 1;
    const side = LabChartGeometry.left - 6;
    for (final v in scale.ticks) {
      final gy = y(v);
      canvas.drawLine(Offset(plot.left, gy), Offset(plot.right, gy), grid);
      final t = _text(scale.tickLabel(v), palette.label, maxWidth: side);
      t.paint(canvas, Offset(side - t.width, gy - t.height / 2));
    }

    // Line and points.
    final pts = [
      for (final p in series.points) (geometry.of(p), p),
    ];
    if (pts.length > 1) {
      final path = Path()..moveTo(pts.first.$1.dx, pts.first.$1.dy);
      for (final (o, _) in pts.skip(1)) {
        path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = palette.line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round,
      );
    }
    if (picked case final i? when i < pts.length) {
      final o = pts[i].$1;
      canvas.drawLine(
        Offset(o.dx, plot.top),
        Offset(o.dx, plot.bottom),
        Paint()
          ..color = palette.line
          ..strokeWidth = 1,
      );
    }
    for (final (o, p) in pts) {
      final unusual = series.isUnusual(p);
      final color = unusual
          ? palette.danger
          : series.outOf(p) != null
          ? palette.outside
          : palette.point;
      canvas.drawCircle(o, unusual ? 6 : 5, Paint()..color = palette.surface);
      if (unusual) {
        // A ring too: the mark must not hang on its colour alone.
        canvas.drawCircle(
          o,
          7,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
      canvas.drawCircle(o, 4, Paint()..color = color);
    }

    _paintDates(canvas, size, plot, pts);
  }

  /// The date under each point: the newest and the oldest first, then the
  /// ones between them that have room.
  void _paintDates(
    Canvas canvas,
    Size size,
    Rect plot,
    List<(Offset, LabPoint)> pts,
  ) {
    if (dateLabels.length != pts.length) return;
    final taken = <Rect>[];
    final order = {pts.length - 1, 0, for (var i = 1; i < pts.length; i++) i};
    for (final i in order) {
      final t = _text(dateLabels[i], palette.label);
      final left = (pts[i].$1.dx - t.width / 2)
          .clamp(0.0, math.max(0.0, size.width - t.width))
          .toDouble();
      final place = Rect.fromLTWH(left, plot.bottom + 6, t.width, t.height);
      if (taken.any((r) => r.inflate(6).overlaps(place))) continue;
      taken.add(place);
      t.paint(canvas, place.topLeft);
    }
  }

  @override
  bool shouldRepaint(LabTrendPainter old) =>
      old.series != series ||
      old.palette != palette ||
      old.picked != picked ||
      old.dateLabels.join() != dateLabels.join() ||
      old.textStyle != textStyle;
}
