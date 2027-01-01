import 'dart:math' as math;

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';

/// Animated liquid-wave kidney banner shared by mobile and desktop profile.
class ProfileBannerArt extends StatefulWidget {
  const ProfileBannerArt({
    super.key,
    required this.isDark,
    this.wide = false,
  });

  final bool isDark;

  /// Wider desktop cover: larger kidney mark, more sparks, bigger logo.
  final bool wide;

  @override
  State<ProfileBannerArt> createState() => _ProfileBannerArtState();
}

class _ProfileBannerArtState extends State<ProfileBannerArt>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _logoController;
  late final Animation<double> _t;
  late final Animation<double> _logoPulse;
  late final Animation<double> _logoGlow;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    );
    _t = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _logoPulse = Tween<double>(begin: 0.96, end: 1.05).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeInOut),
    );
    _logoGlow = Tween<double>(begin: 0.35, end: 0.85).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeInOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = NewLookMetrics.reduceMotion(context);
    for (final motion in [_controller, _logoController]) {
      if (still) {
        motion.value = 0.5;
      } else if (!motion.isAnimating) {
        motion.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _logoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final wide = widget.wide;
    final sparkCount = wide ? 12 : 7;
    final kidneyWidth = wide ? 280.0 : 150.0;

    // Painted alone: the page around it is not painted again with each step.
    return RepaintBoundary(child: AnimatedBuilder(
      animation: Listenable.merge([_t, _logoController]),
      builder: (context, _) {
        final p = _t.value;
        final drift = (p - 0.5) * 2;
        final floatY = math.sin(p * math.pi * 2) * (wide ? 5.0 : 3.5);

        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.hardEdge,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? const [
                          Color(0xFF342E31),
                          Color(0xFF8E0E23),
                          Color(0xFF5A1626),
                          Color(0xFF41131F),
                        ]
                      : const [
                          Color(0xFFFFB3BD),
                          Color(0xFFFFB3BD),
                          Color(0xFFD2566A),
                          Color(0xFFFFB3BD),
                        ],
                  stops: const [0.0, 0.35, 0.7, 1.0],
                ),
              ),
            ),
            CustomPaint(
              painter: _LiquidWavePainter(
                progress: p,
                isDark: isDark,
              ),
            ),
            Positioned(
              right: (wide ? -20 : -8) + drift * (wide ? 10 : 6),
              top: wide ? -12 : -4,
              bottom: wide ? -18 : -10,
              width: kidneyWidth,
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _BoldKidneyMarkPainter(
                    progress: p,
                    isDark: isDark,
                  ),
                ),
              ),
            ),
            if (wide)
              Positioned(
                left: 180 + drift * 14,
                top: -40,
                child: _BannerGlowOrb(
                  size: 160,
                  color: isDark
                      ? const Color(0xFFFFB3BD).withOpacity(0.22)
                      : Colors.white.withOpacity(0.4),
                ),
              ),
            Positioned(
              left: -20 + drift * 18,
              top: -28,
              child: _BannerGlowOrb(
                size: wide ? 140 : 110,
                color: isDark
                    ? const Color(0xFFFFB3BD).withOpacity(0.35)
                    : Colors.white.withOpacity(0.55),
              ),
            ),
            Positioned(
              left: (wide ? 120 : 70) - drift * 10,
              bottom: -36,
              child: _BannerGlowOrb(
                size: wide ? 120 : 90,
                color: isDark
                    ? const Color(0xFFFFB3BD).withOpacity(0.4)
                    : const Color(0xFFFFB3BD).withOpacity(0.7),
              ),
            ),
            ...List.generate(sparkCount, (i) {
              final span = wide ? 1.7 : 1.25;
              final ax = -0.85 + i * (span / sparkCount);
              final ay = -0.55 +
                  (i % 3) * 0.4 +
                  drift * 0.06 * (i.isEven ? 1 : -1);
              return Align(
                alignment: Alignment(
                  ax.clamp(-1.0, wide ? 0.85 : 0.4),
                  ay.clamp(-0.85, 0.7),
                ),
                child: IgnorePointer(
                  child: Container(
                    width: 4 + (i % 3).toDouble(),
                    height: 4 + (i % 3).toDouble(),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(isDark ? 0.55 : 0.7),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFB3BD).withOpacity(0.6),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            Positioned(
              left: wide ? 22 : 14,
              top: (wide ? 18 : 14) + floatY,
              child: Transform.scale(
                scale: _logoPulse.value * (wide ? 1.12 : 1),
                child: _AnimatedBannerLogo(
                  glow: _logoGlow.value,
                  spin: p,
                  isDark: isDark,
                  large: wide,
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: wide ? 48 : 34,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      (isDark ? const Color(0xFF211B1E) : Colors.white)
                          .withOpacity(isDark ? 0.35 : 0.25),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ));
  }
}

class _AnimatedBannerLogo extends StatelessWidget {
  const _AnimatedBannerLogo({
    required this.glow,
    required this.spin,
    required this.isDark,
    this.large = false,
  });

  final double glow;
  final double spin;
  final bool isDark;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final ring = large ? 60.0 : 52.0;
    final disc = large ? 46.0 : 40.0;
    final markHeight = large ? 20.0 : 16.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: ring,
          height: ring,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: ring,
                height: ring,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFB3BD).withOpacity(0.35 * glow),
                      blurRadius: 16,
                      spreadRadius: 1,
                    ),
                    BoxShadow(
                      color: const Color(0xFFD2566A).withOpacity(0.25 * glow),
                      blurRadius: 22,
                    ),
                  ],
                ),
              ),
              Transform.rotate(
                angle: spin * 6.28318,
                child: CustomPaint(
                  size: Size(ring - 2, ring - 2),
                  painter: _LogoRingPainter(
                    progress: glow,
                    isDark: isDark,
                  ),
                ),
              ),
              Container(
                width: disc,
                height: disc,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(isDark ? 0.16 : 0.88),
                  border: Border.all(
                    color: Colors.white.withOpacity(isDark ? 0.45 : 0.95),
                    width: 1.4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.18),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    AppImages.appIcon,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: large ? 12 : 8),
        Opacity(
          opacity: 0.55 + glow * 0.4,
          child: Image.asset(
            AppImages.whiteEgyAkin,
            height: markHeight,
            color: Colors.white,
            colorBlendMode: BlendMode.srcIn,
          ),
        ),
      ],
    );
  }
}

class _LogoRingPainter extends CustomPainter {
  _LogoRingPainter({
    required this.progress,
    required this.isDark,
  });

  final double progress;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 1.5;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFFB3BD).withOpacity(0.35 + progress * 0.45);

    const dashes = 14;
    const sweep = 6.28318 / dashes;
    for (var i = 0; i < dashes; i++) {
      if (i.isOdd) continue;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweep,
        sweep * 0.55,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LogoRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isDark != isDark;
  }
}

class _BannerGlowOrb extends StatelessWidget {
  const _BannerGlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withOpacity(0)],
          ),
        ),
      ),
    );
  }
}

class _LiquidWavePainter extends CustomPainter {
  _LiquidWavePainter({required this.progress, required this.isDark});

  final double progress;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final drift = (progress - 0.5) * 2;

    final wave1 = Path()
      ..moveTo(0, size.height * (0.35 + drift * 0.04))
      ..cubicTo(
        size.width * 0.25,
        size.height * (0.05 - drift * 0.06),
        size.width * 0.55,
        size.height * (0.75 + drift * 0.05),
        size.width,
        size.height * (0.25 - drift * 0.04),
      )
      ..lineTo(size.width, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(
      wave1,
      Paint()
        ..shader = LinearGradient(
          colors: isDark
              ? [
                  const Color(0xFFD2566A).withOpacity(0.55),
                  const Color(0xFF41131F).withOpacity(0.15),
                ]
              : [
                  Colors.white.withOpacity(0.45),
                  const Color(0xFFFFB3BD).withOpacity(0.25),
                ],
        ).createShader(Offset.zero & size),
    );

    final wave2 = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * (0.55 - drift * 0.05))
      ..cubicTo(
        size.width * 0.3,
        size.height * (0.85 + drift * 0.06),
        size.width * 0.65,
        size.height * (0.2 - drift * 0.05),
        size.width,
        size.height * (0.65 + drift * 0.04),
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      wave2,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: isDark
              ? [
                  const Color(0xFFFFB3BD).withOpacity(0.5),
                  const Color(0xFFD2566A).withOpacity(0.12),
                ]
              : [
                  const Color(0xFFFFB3BD).withOpacity(0.55),
                  Colors.white.withOpacity(0.2),
                ],
        ).createShader(Offset.zero & size),
    );

    final crest = Path()
      ..moveTo(0, size.height * (0.55 - drift * 0.05))
      ..cubicTo(
        size.width * 0.3,
        size.height * (0.85 + drift * 0.06),
        size.width * 0.65,
        size.height * (0.2 - drift * 0.05),
        size.width,
        size.height * (0.65 + drift * 0.04),
      );
    canvas.drawPath(
      crest,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = Colors.white.withOpacity(isDark ? 0.35 : 0.5),
    );
  }

  @override
  bool shouldRepaint(covariant _LiquidWavePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isDark != isDark;
  }
}

class _BoldKidneyMarkPainter extends CustomPainter {
  _BoldKidneyMarkPainter({required this.progress, required this.isDark});

  final double progress;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.52, size.height * 0.48);
    final h = size.height * 0.72;
    final path = _bean(c, h);

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.fill
        ..color = Colors.white.withOpacity(isDark ? 0.12 : 0.22),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = Colors.white.withOpacity(isDark ? 0.55 : 0.65),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..color = const Color(0xFFFFB3BD).withOpacity(isDark ? 0.2 : 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(
      Offset(c.dx - h * 0.08, c.dy + h * 0.02),
      5,
      Paint()..color = const Color(0xFFFFB3BD).withOpacity(0.85),
    );
  }

  Path _bean(Offset c, double h) {
    final w = h * 0.7;
    final path = Path();
    path.moveTo(c.dx, c.dy - h * 0.45);
    path.cubicTo(
      c.dx + w * 0.55,
      c.dy - h * 0.45,
      c.dx + w * 0.62,
      c.dy + h * 0.08,
      c.dx + w * 0.25,
      c.dy + h * 0.42,
    );
    path.cubicTo(
      c.dx,
      c.dy + h * 0.55,
      c.dx - w * 0.18,
      c.dy + h * 0.28,
      c.dx - w * 0.05,
      c.dy + h * 0.05,
    );
    path.cubicTo(
      c.dx + w * 0.08,
      c.dy - h * 0.1,
      c.dx - w * 0.28,
      c.dy - h * 0.12,
      c.dx - w * 0.42,
      c.dy + h * 0.05,
    );
    path.cubicTo(
      c.dx - w * 0.62,
      c.dy + h * 0.22,
      c.dx - w * 0.55,
      c.dy - h * 0.4,
      c.dx,
      c.dy - h * 0.45,
    );
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant _BoldKidneyMarkPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isDark != isDark;
  }
}
