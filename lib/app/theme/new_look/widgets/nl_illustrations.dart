import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../new_look_theme.dart';

/// Points of the example creatinine curve, in a 472 x 120 box.
const _webCurve = [
  Offset(8, 14),
  Offset(80, 22),
  Offset(152, 40),
  Offset(224, 62),
  Offset(296, 82),
  Offset(368, 96),
  Offset(456, 104),
];

/// Same curve in the 300 x 90 box of the onboarding card.
const _smallCurve = [
  Offset(6, 10),
  Offset(52, 16),
  Offset(98, 30),
  Offset(144, 46),
  Offset(190, 62),
  Offset(236, 72),
  Offset(292, 78),
];

class _CurvePainter extends CustomPainter {
  _CurvePainter({
    required this.points,
    required this.box,
    required this.gridYs,
    required this.progress,
    required this.endOpacity,
    required this.line,
    required this.grid,
    required this.end,
    required this.dotRadius,
  });

  final List<Offset> points;
  final Size box;
  final List<double> gridYs;
  final double progress;
  final double endOpacity;
  final Color line;
  final Color grid;
  final Color end;
  final double dotRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / box.width;
    final sy = size.height / box.height;
    Offset map(Offset p) => Offset(p.dx * sx, p.dy * sy);

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final y in gridYs) {
      canvas.drawLine(Offset(0, y * sy), Offset(size.width, y * sy), gridPaint);
    }

    final path = Path()..moveTo(map(points.first).dx, map(points.first).dy);
    for (final p in points.skip(1)) {
      final m = map(p);
      path.lineTo(m.dx, m.dy);
    }
    final metric = path.computeMetrics().first;
    final drawn = metric.extractPath(0, metric.length * progress);
    canvas.drawPath(
      drawn,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(map(points.first), dotRadius, Paint()..color = line);
    if (endOpacity > 0) {
      canvas.drawCircle(
        map(points.last),
        dotRadius,
        Paint()..color = end.withValues(alpha: endOpacity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CurvePainter old) =>
      old.progress != progress ||
      old.endOpacity != endOpacity ||
      old.line != line;
}

/// The "case sheet" card on the web panel. On open the curve draws itself
/// once in 1 s, then the end point and the "Complete recovery" pill fade in.
/// With reduced motion (or [animate] false) it shows finished.
class NLCaseSheetCard extends StatefulWidget {
  const NLCaseSheetCard({super.key, this.animate = true, this.width = 520});

  final bool animate;
  final double width;

  @override
  State<NLCaseSheetCard> createState() => _NLCaseSheetCardState();
}

class _NLCaseSheetCardState extends State<NLCaseSheetCard>
    with SingleTickerProviderStateMixin {
  // 0.2 s wait, 1 s draw, then 0.3 s fade: 1.4 s in all.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!widget.animate || NewLookMetrics.reduceMotion(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final arabic = context.currentLocale?.languageCode == 'ar';
    const mono = TextStyle(
      fontFamily: NewLookFonts.mono,
      fontFamilyFallback: [NewLookFonts.sans, NewLookFonts.arabic],
      fontWeight: FontWeight.w500,
    );
    return Transform.rotate(
      angle: -1.5 * math.pi / 180,
      child: Container(
        width: widget.width,
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
        decoration: BoxDecoration(
          color: c.paper,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color(0x59000000),
              blurRadius: 48,
              offset: Offset(0, 24),
            ),
          ],
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = _controller.value * 1.4;
              final draw = ((t - .2) / 1.0).clamp(0.0, 1.0);
              final pop = ((t - 1.1) / .3).clamp(0.0, 1.0);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(context.tr('CASE SHEET · AKI'),
                          style: mono.copyWith(
                              fontSize: 12,
                              letterSpacing: arabic ? 0 : 1,
                              color: c.paperMuted)),
                      Text(context.tr('EXAMPLE'),
                          style: mono.copyWith(
                              fontSize: 12,
                              letterSpacing: arabic ? 0 : 1,
                              color: c.paperMuted)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    label: 'Creatinine falling from 4.8 to 1.1 over 7 days',
                    image: true,
                    child: SizedBox(
                      height: 120,
                      child: CustomPaint(
                        painter: _CurvePainter(
                          points: _webCurve,
                          box: const Size(472, 120),
                          gridYs: const [30, 70, 110],
                          progress: Curves.easeOut.transform(draw),
                          endOpacity: pop,
                          line: NewLookColors.light.accent,
                          grid: c.paperLine,
                          end: NewLookColors.light.success,
                          dotRadius: 5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Cr 4.8 → 1.1 mg/dL · ${context.tr('day 1 → 7')}',
                          style: mono.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: c.paperText),
                        ),
                      ),
                      Opacity(
                        opacity: pop,
                        child: _Pill(
                          text: context.tr('Complete recovery'),
                          fg: NewLookColors.light.success,
                          bg: NewLookColors.light.successFill,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.fg, required this.bg});

  final String text;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: NewLookFonts.sans,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

/// Paper card used by the onboarding drawings.
class _Paper extends StatelessWidget {
  const _Paper({required this.child, this.width = 290, this.angle = -2});

  final Widget child;
  final double width;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle * math.pi / 180,
      child: Container(
        width: width,
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        decoration: BoxDecoration(
          color: context.nl.paper,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color(0x59000000),
              blurRadius: 40,
              offset: Offset(0, 20),
            ),
          ],
        ),
        child: Directionality(textDirection: TextDirection.ltr, child: child),
      ),
    );
  }
}

TextStyle _monoSmall(BuildContext context, Color color) => TextStyle(
      fontFamily: NewLookFonts.mono,
      fontFamilyFallback: const [NewLookFonts.sans, NewLookFonts.arabic],
      fontSize: 11,
      fontWeight: FontWeight.w500,
      // Space between Arabic letters breaks the word.
      letterSpacing: context.currentLocale?.languageCode == 'ar' ? 0 : .9,
      color: color,
    );

/// Onboarding slide 1: a case sheet with the curve and three facts.
class NLCaseSheetMini extends StatelessWidget {
  const NLCaseSheetMini({super.key, this.width = 290, this.chartHeight = 87});

  final double width;
  final double chartHeight;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    TextStyle fact(Color color, {bool strong = false}) => TextStyle(
          fontFamily: NewLookFonts.sans,
          fontSize: 12,
          fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
          color: color,
        );
    Widget item(String k, String v, [Color? vColor]) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(k, style: fact(c.paperMuted)),
              Text(v, style: fact(vColor ?? c.paperText, strong: true)),
            ],
          ),
        );
    return ExcludeSemantics(
      child: _Paper(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(context.tr('CASE SHEET · AKI'), style: _monoSmall(context, c.paperMuted)),
                Text(context.tr('DAY 7'), style: _monoSmall(context, c.paperMuted)),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: chartHeight,
              child: CustomPaint(
                painter: _CurvePainter(
                  points: _smallCurve,
                  box: const Size(300, 90),
                  gridYs: const [22, 52, 82],
                  progress: 1,
                  endOpacity: 1,
                  line: NewLookColors.light.accent,
                  grid: c.paperLine,
                  end: NewLookColors.light.success,
                  dotRadius: 4,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                item(context.tr('Cause'), context.tr('Pre-renal')),
                const SizedBox(width: 8),
                item(context.tr('Dialysis'), 'HD · 3'),
                const SizedBox(width: 8),
                item(context.tr('Outcome'), context.tr('Recovered'), NewLookColors.light.success),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Onboarding slide 2: a lab report read from a photo, and a mic button.
class NLLabReportIllustration extends StatelessWidget {
  const NLLabReportIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    Widget row(String k, String v) => Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.paperLine)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(k,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontFamily: NewLookFonts.sans,
                        fontSize: 13,
                        color: c.paperMuted)),
              ),
              const SizedBox(width: 8),
              Text(v,
                  style: TextStyle(
                      fontFamily: NewLookFonts.mono,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: c.paperText)),
            ],
          ),
        );
    return ExcludeSemantics(
      child: SizedBox(
        width: 290,
        height: 240,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 30,
              top: 0,
              child: _Paper(
                width: 260,
                angle: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(context.tr('LAB REPORT · READ FROM PHOTO'),
                        style: _monoSmall(context, c.paperMuted)),
                    row(context.tr('Creatinine'), '2.4 mg/dL'),
                    row(context.tr('Potassium'), '5.8 mEq/L'),
                    row(context.tr('Urea'), '96 mg/dL'),
                    const SizedBox(height: 10),
                    _Pill(
                      text: context.tr('✓ 3 values filled · review'),
                      fg: NewLookColors.light.success,
                      bg: NewLookColors.light.successFill,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: NewLookColors.light.accent,
                  boxShadow: [
                    BoxShadow(
                      color: NewLookColors.light.accent.withValues(alpha: .25),
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(Icons.mic_none_rounded,
                    size: 28, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One message of the slide 3 drawing.
class NLChatLine {
  const NLChatLine({required this.author, required this.text, this.mine = false});

  final String author;
  final String text;
  final bool mine;
}

/// Onboarding slide 3: three chat bubbles between two doctors.
class NLChatIllustration extends StatelessWidget {
  const NLChatIllustration({super.key, required this.lines, this.width = 290});

  final List<NLChatLine> lines;
  final double width;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final family = context.nlType.family;
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final line in lines) ...[
              Align(
                alignment: line.mine
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: width * .78),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    decoration: BoxDecoration(
                      color: line.mine ? NewLookColors.light.accent : c.paper,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x40000000),
                          blurRadius: 24,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          line.author,
                          style: TextStyle(
                            fontFamily: family,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: (line.mine ? Colors.white : c.paperText)
                                .withValues(alpha: .75),
                          ),
                        ),
                        Text(
                          line.text,
                          style: TextStyle(
                            fontFamily: family,
                            fontSize: 13,
                            height: 1.45,
                            color: line.mine ? Colors.white : c.paperText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}
