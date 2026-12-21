import 'dart:math' as math;

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:intl/intl.dart' as intl;

import '../../../exports.dart';
import '../domain/lab_trends.dart';

/// A lab's trend drawn from its points (spec 4.10): the normal range as a
/// band, G-stage bands (eGFR) and shaded periods (AKI on creatinine) when
/// the server sends them, and out-of-range points in the danger colour.
/// Time runs left to right in Arabic too, like the values table's dates.
class LabTrendChart extends StatelessWidget {
  const LabTrendChart({super.key, required this.series, this.height = 220});

  final LabSeries series;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final palette = LabChartPalette(
      line: c.accent,
      point: c.accent,
      danger: c.danger,
      normalBand: c.successFill,
      stageBand: c.segmentTrack,
      shade: c.dangerFill,
      grid: c.hairline,
      label: c.muted,
      surface: c.surface,
    );
    return Semantics(
      label: context
          .tr('{lab} chart, {count} readings')
          .replaceAll('{lab}', series.label)
          .replaceAll('{count}', '${series.points.length}'),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          key: ValueKey('lab-chart-${series.code}'),
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: LabTrendPainter(
              series: series,
              palette: palette,
              textStyle: context.nlType.small.copyWith(fontSize: 11),
            ),
          ),
        ),
      ),
    );
  }
}

class LabChartPalette {
  const LabChartPalette({
    required this.line,
    required this.point,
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
  LabChartScale._(this.yMin, this.yMax, this.t0, this.t1);

  factory LabChartScale.of(LabSeries s) {
    final values = [
      for (final p in s.points) p.value.toDouble(),
      if (s.refMin != null) s.refMin!.toDouble(),
      if (s.refMax != null) s.refMax!.toDouble(),
    ];
    var lo = values.isEmpty ? 0.0 : values.reduce(math.min);
    var hi = values.isEmpty ? 1.0 : values.reduce(math.max);
    final pad = hi == lo ? math.max(lo.abs() * 0.1, 1.0) : (hi - lo) * 0.1;
    final allPositive = lo >= 0;
    lo -= pad;
    hi += pad;
    if (allPositive && lo < 0) lo = 0;
    final dates = [for (final p in s.points) p.date.millisecondsSinceEpoch];
    final t0 = dates.isEmpty ? 0 : dates.reduce(math.min);
    final t1 = dates.isEmpty ? 0 : dates.reduce(math.max);
    return LabChartScale._(lo, hi, t0, t1);
  }

  final double yMin;
  final double yMax;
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

class LabTrendPainter extends CustomPainter {
  LabTrendPainter({
    required this.series,
    required this.palette,
    required this.textStyle,
  });

  final LabSeries series;
  final LabChartPalette palette;
  final TextStyle textStyle;

  static const _left = 44.0;
  static const _right = 12.0;
  static const _top = 8.0;
  static const _bottom = 24.0;

  static String _num(double v) {
    final a = v.abs();
    if (a >= 100) return v.round().toString();
    if (a >= 10) return v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1);
    return v.toStringAsFixed(v == v.roundToDouble() ? 0 : 2);
  }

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
    if (series.points.isEmpty || size.width < _left + _right + 10) return;
    final scale = LabChartScale.of(series);
    final plot = Rect.fromLTRB(
      _left,
      _top,
      size.width - _right,
      size.height - _bottom,
    );
    double x(DateTime d) => plot.left + scale.xOf(d) * plot.width;
    double y(num v) => plot.bottom - scale.yOf(v) * plot.height;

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
    for (final f in const [0.0, 0.5, 1.0]) {
      final v = scale.yMin + (scale.yMax - scale.yMin) * f;
      final gy = plot.bottom - f * plot.height;
      canvas.drawLine(Offset(plot.left, gy), Offset(plot.right, gy), grid);
      final t = _text(_num(v), palette.label, maxWidth: _left - 6);
      t.paint(canvas, Offset(_left - 6 - t.width, gy - t.height / 2));
    }

    // Line and points.
    final pts = [
      for (final p in series.points) (Offset(x(p.date), y(p.value)), p),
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
    for (final (o, p) in pts) {
      final out = series.outOf(p) != null;
      canvas.drawCircle(o, out ? 5 : 4, Paint()..color = palette.surface);
      canvas.drawCircle(
        o,
        out ? 4 : 3,
        Paint()..color = out ? palette.danger : palette.point,
      );
    }

    // Dates: oldest and newest (one label when all on one day).
    final fmt = intl.DateFormat('d MMM yy', 'en_US');
    final first = series.points.first.date, last = series.points.last.date;
    final dy = plot.bottom + 6;
    if (scale.oneDate) {
      final t = _text(fmt.format(first), palette.label);
      t.paint(canvas, Offset(plot.center.dx - t.width / 2, dy));
    } else {
      final a = _text(fmt.format(first), palette.label);
      final b = _text(fmt.format(last), palette.label);
      a.paint(canvas, Offset(plot.left, dy));
      if (plot.right - b.width > plot.left + a.width + 8) {
        b.paint(canvas, Offset(plot.right - b.width, dy));
      }
    }
  }

  @override
  bool shouldRepaint(LabTrendPainter old) =>
      old.series != series ||
      old.palette != palette ||
      old.textStyle != textStyle;
}
