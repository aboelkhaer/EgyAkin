import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../domain/patient_overview.dart';
import '../registry_names.dart';

/// Parts drawn on the dark panel of the patient file's header. The panel is
/// dark in light and dark mode, so they use the `panel…` colours only.

/// "AKI · Stage 2".
String episodeLabel(PatientEpisode e) => [e.name, ?e.stageLabel].join(' · ');

/// Icon button, 44 px or more to tap.
class PanelIconButton extends StatelessWidget {
  const PanelIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.outlined = false,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool outlined;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: outlined
          ? IconButton.styleFrom(
              fixedSize: const Size.square(NewLookMetrics.minTap),
              side: BorderSide(color: c.panelPillBorder),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(NewLookMetrics.radius),
              ),
            )
          : null,
      icon: Icon(icon, size: outlined ? 20 : 24, color: color ?? c.panelText),
    );
  }
}

/// Text button: outlined, or light like a sheet of [paper] for the main one.
class PanelButton extends StatelessWidget {
  const PanelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.paper = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool paper;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      button: true,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      onTap: onPressed,
      child: Material(
        color: paper ? c.paper : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NewLookMetrics.radius),
          side: paper ? BorderSide.none : BorderSide(color: c.panelPillBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: NewLookMetrics.denseButtonHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      size: 18,
                      color: paper ? NewLookColors.light.accent : c.panelAccent,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.nlType.small.copyWith(
                        fontWeight: paper ? FontWeight.w700 : FontWeight.w600,
                        color: paper ? c.paperText : c.panelText,
                      ),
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

/// Icon over a short label, for the phone's row of actions.
class PanelTile extends StatelessWidget {
  const PanelTile({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      button: true,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      onTap: onPressed,
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NewLookMetrics.radius),
          side: BorderSide(color: c.panelPillBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: c.panelAccent),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: context.nlType.small.copyWith(
                    fontSize: 13,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                    color: c.panelText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One fact of the summary: a small label, the value, a line under it.
class PanelFact extends StatelessWidget {
  const PanelFact({
    super.key,
    required this.label,
    required this.value,
    this.detail,
    this.ltr = false,
    this.maxLines = 1,
    this.maxWidth = double.infinity,
  });

  final String label;
  final String value;
  final String? detail;

  /// Numbers keep their order in Arabic.
  final bool ltr;
  final int maxLines;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final small = type.small.copyWith(
      fontSize: 13,
      height: 1.4,
      color: c.panelMuted,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: small),
            Text(
              value,
              textDirection: ltr ? TextDirection.ltr : null,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: type.heading2.copyWith(
                fontSize: 18,
                height: 1.4,
                color: c.panelText,
              ),
            ),
            if (detail != null) Text(detail!, maxLines: 2, style: small),
          ],
        ),
      ),
    );
  }
}

/// A thin line before [child], between two facts.
class PanelDivided extends StatelessWidget {
  const PanelDivided({super.key, required this.child, this.gap = 24});

  final Widget child;
  final double gap;

  @override
  Widget build(BuildContext context) => Container(
    margin: EdgeInsetsDirectional.only(start: gap),
    padding: EdgeInsetsDirectional.only(start: gap),
    decoration: BoxDecoration(
      border: BorderDirectional(
        start: BorderSide(color: context.nl.panelPillBorder),
      ),
    ),
    child: child,
  );
}

class PanelChip extends StatelessWidget {
  const PanelChip({
    super.key,
    required this.label,
    this.icon,
    this.trailing,
    this.dashed = false,
    this.ltr = false,
    this.dense = false,
    this.fg,
    this.bg,
  });

  /// A registry: dashed for a population (pregnancy, cardiac surgery), with
  /// a tick and its state once it is closed.
  factory PanelChip.episode(
    BuildContext context,
    List<PatientEpisode> all,
    PatientEpisode e, {
    String? trailing,
  }) => PanelChip(
    label: [
      registryName(context, all, e),
      if (e.status == EpisodeStatus.submitted) context.tr('Submitted'),
      if (e.status == EpisodeStatus.ended) context.tr('Ended'),
    ].join(' · '),
    icon: e.isOpen ? null : Icons.check_rounded,
    dashed: e.isPopulation,
    trailing: trailing,
  );

  final String label;
  final IconData? icon;

  /// A number after the label, e.g. "62%"; a long label is cut before it.
  final String? trailing;
  final bool dashed;
  final bool ltr;
  final bool dense;
  final Color? fg;
  final Color? bg;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final ink = fg ?? c.panelText;
    final style = context.nlType.small.copyWith(
      fontSize: dense ? 13 : 14,
      fontWeight: FontWeight.w600,
      color: ink,
    );
    return CustomPaint(
      painter: dashed ? _DashedBorder(color: c.panelMuted) : null,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: dense ? 8 : 10,
          vertical: dense ? 1 : 4,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
          border: dashed || bg != null
              ? null
              : Border.all(color: c.panelPillBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: ink),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: ltr ? TextDirection.ltr : null,
                style: style,
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              Text(
                trailing!,
                textDirection: TextDirection.ltr,
                style: style.copyWith(color: c.panelMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Allergy and risk chips; nothing (no gap either) without one.
class PatientFlags extends StatelessWidget {
  const PatientFlags({
    super.key,
    required this.flags,
    this.padding = EdgeInsets.zero,
  });

  final List<PatientFlag> flags;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    if (flags.isEmpty) return const SizedBox.shrink();
    // The panel is dark in both modes, so its status colours are too.
    const c = NewLookColors.dark;
    return Padding(
      padding: padding,
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final f in flags)
            PanelChip(
              label: f.label,
              icon: f.kind == FlagKind.allergy
                  ? Icons.warning_amber_rounded
                  : Icons.flag_outlined,
              fg: f.kind == FlagKind.allergy ? c.warning : c.danger,
              bg: f.kind == FlagKind.allergy ? c.warningFill : c.dangerFill,
            ),
        ],
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    final path = Path()..addRRect(rrect.deflate(0.5));
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
        d += 7;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
