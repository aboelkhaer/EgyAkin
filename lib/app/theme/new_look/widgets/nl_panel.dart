import 'package:egy_akin/app/constants/app_images.dart';
import 'package:flutter/material.dart';

import '../new_look_theme.dart';

/// The brand panel: dark, with a square grid and a soft red light in the top
/// corner. Stays dark in light and dark mode.
class NLGridPanel extends StatelessWidget {
  const NLGridPanel({
    super.key,
    required this.child,
    this.cell = 28,
    this.padding = EdgeInsets.zero,
    this.borderRadius,
  });

  final Widget child;

  /// Grid square size: 28 phone, 36 tablet, 40 web.
  final double cell;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: CustomPaint(
        painter: _GridPainter(
          background: c.panel,
          line: c.panelGrid,
          glow: c.panelGlow,
          cell: cell,
        ),
        child: Padding(
          padding: padding,
          child: DefaultTextStyle.merge(
            style: TextStyle(color: c.panelText),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter({
    required this.background,
    required this.line,
    required this.glow,
    required this.cell,
  });

  final Color background;
  final Color line;
  final Color glow;
  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = background);

    final paint = Paint()
      ..color = line
      ..strokeWidth = 1;
    for (double x = 0; x <= size.width; x += cell) {
      canvas.drawLine(Offset(x + .5, 0), Offset(x + .5, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += cell) {
      canvas.drawLine(Offset(0, y + .5), Offset(size.width, y + .5), paint);
    }

    // Red glow at 88% / 8%, fading out at 42% of the farthest-corner reach.
    final center = Offset(size.width * .88, size.height * .08);
    final reach = Offset(center.dx, size.height - center.dy).distance * .42;
    if (reach <= 0) return;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [glow, glow.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: reach)),
    );
  }

  @override
  bool shouldRepaint(covariant _GridPainter old) =>
      old.background != background ||
      old.line != line ||
      old.glow != glow ||
      old.cell != cell;
}

/// Logo in a light circle followed by the EGYAKIN word mark.
class NLBrandMark extends StatelessWidget {
  const NLBrandMark({
    super.key,
    this.logoSize = 32,
    this.fontSize = 16,
    this.mono = true,
  });

  final double logoSize;
  final double fontSize;

  /// The phone header uses the mono face for the word mark.
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      label: 'EGYAKIN',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: [
          NLLogo(size: logoSize),
          SizedBox(width: logoSize >= 36 ? 12 : 10),
          Text(
            'EGYAKIN',
            style: TextStyle(
              fontFamily: mono ? NewLookFonts.mono : NewLookFonts.sans,
              fontSize: fontSize,
              fontWeight: mono ? FontWeight.w500 : FontWeight.w700,
              letterSpacing: fontSize * .05,
              color: c.panelText,
            ),
          ),
        ],
      ),
    );
  }
}

class NLLogo extends StatelessWidget {
  const NLLogo({super.key, this.size = 32, this.halo = false});

  final double size;

  /// Splash shows a faint 12px ring around the logo.
  final bool halo;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.paper,
        shape: BoxShape.circle,
        boxShadow: halo
            ? [
                BoxShadow(
                  color: c.panelText.withValues(alpha: .08),
                  spreadRadius: 12,
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(AppImages.appIcon, fit: BoxFit.cover),
    );
  }
}

/// Rounded "egyakin.com" link on the panel.
class NLPanelPill extends StatelessWidget {
  const NLPanelPill({
    super.key,
    required this.label,
    required this.onTap,
    this.icon = Icons.arrow_back_rounded,
  });

  final String label;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      link: true,
      child: Material(
        color: Colors.transparent,
        shape: StadiumBorder(side: BorderSide(color: c.panelPillBorder)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 16, color: c.panelText),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      style: TextStyle(fontSize: 15, color: c.panelText),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
