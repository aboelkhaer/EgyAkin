import 'package:egy_akin/app/shared/widgets/app_keys.dart';
import 'package:flutter/material.dart';

import '../new_look_theme.dart';
import 'nl_required.dart';

/// Main action. Shows a spinner and [loadingLabel] while [loading]; taps are
/// ignored then. Off (no [onPressed], or something is [missing]) it is flat
/// and grey, so it never looks ready when it is not.
class NLPrimaryButton extends StatelessWidget {
  const NLPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.loadingLabel,
    this.icon,
    this.arrow = true,
    this.height = NewLookMetrics.buttonHeight,
    this.expand = true,
    this.fontSize = 17,
    this.destructive = false,
    this.missing = const [],
    this.onMissing,
    this.keepLine = false,
    this.showMissingLine = true,
    this.radius = NewLookMetrics.radius,
  });

  final double radius;

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  /// Required fields still empty, as the form labels them. The button stays
  /// off and names them above itself until the list is empty.
  final List<String> missing;

  /// Takes the doctor to the first missing field when it may be off the
  /// screen: from the line that names it, and from the button while it is off.
  final VoidCallback? onMissing;

  /// Keeps the place of the "Still needed" line once nothing is missing, so
  /// the button does not move under the finger.
  final bool keepLine;

  /// Names the empty fields above the button. Off, [missing] still keeps the
  /// button from looking ready.
  final bool showMissingLine;

  bool get enabled => onPressed != null && !loading && missing.isEmpty;

  /// Delete, block, remove: solid darker red instead of the wine gradient.
  final bool destructive;
  final String? loadingLabel;

  /// What the button does, before the label; takes the arrow's place.
  final IconData? icon;

  /// Accent arrow after the label (mirrors in RTL).
  final bool arrow;
  final double height;
  final bool expand;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final text = loading ? (loadingLabel ?? label) : label;
    final off = !enabled && !loading;
    final help = off && missing.isNotEmpty ? onMissing : null;
    final ink = off ? c.muted : c.onPrimary;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.6,
              color: c.onPrimary,
              backgroundColor: c.onPrimary.withValues(alpha: .25),
            ),
          ),
          const SizedBox(width: 10),
        ] else if (icon != null) ...[
          Icon(icon, size: fontSize + 3, color: ink),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type.button.copyWith(fontSize: fontSize, color: ink),
          ),
        ),
        if (arrow && icon == null && !loading) ...[
          const SizedBox(width: 10),
          Icon(Icons.arrow_forward_rounded, size: 20, color: ink),
        ],
      ],
    );

    final button = MainAction(
      onPressed: enabled ? onPressed : null,
      destructive: destructive,
      child: Semantics(
        button: true,
        enabled: enabled || help != null,
        label: text,
        excludeSemantics: true,
        child: SizedBox(
          height: height,
          width: expand ? double.infinity : null,
          child: AnimatedOpacity(
            duration: NewLookMetrics.tap,
            opacity: loading ? .85 : 1,
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(radius),
              clipBehavior: Clip.antiAlias,
              child: Ink(
                // Wine black shaded towards the brand red.
                decoration: off
                    ? BoxDecoration(color: c.segmentTrack)
                    : destructive
                    ? BoxDecoration(color: c.destructive)
                    : BoxDecoration(gradient: c.primaryGradient),
                child: InkWell(
                  onTap: enabled ? onPressed : help,
                  child: Padding(
                    // A full-width button has its space already.
                    padding: EdgeInsets.symmetric(horizontal: expand ? 12 : 28),
                    child: Center(child: content),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (!showMissingLine || (!keepLine && (loading || missing.isEmpty))) {
      return button;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: expand
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.start,
      children: [
        if (loading || missing.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ExcludeSemantics(child: Text(' ', style: type.small)),
          )
        else if (help == null)
          NLMissingLine(missing, padding: const EdgeInsets.only(bottom: 8))
        else
          InkWell(
            onTap: help,
            child: NLMissingLine(
              missing,
              link: true,
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        button,
      ],
    );
  }
}

/// The words of a Material button (TextButton, ElevatedButton …) after the icon
/// that says what the button does. The icon takes the color of the words.
class NLIconLabel extends StatelessWidget {
  const NLIconLabel({super.key, required this.icon, required this.child});

  final IconData icon;
  final Text child;

  @override
  Widget build(BuildContext context) {
    final style = child.style;
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: (style?.fontSize ?? 14) + 4, color: style?.color),
        const SizedBox(width: 6),
        Flexible(child: child),
      ],
    );
  }
}

/// Outlined button on the surface color.
class NLSecondaryButton extends StatelessWidget {
  const NLSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 52,
    this.icon,
    this.shrink = false,
    this.leading,
    this.fontSize = 16,
    this.weight = FontWeight.w700,
    this.highlighted = false,
    this.badge,
    this.radius = NewLookMetrics.radius,
  });

  final double radius;

  final String label;
  final VoidCallback? onPressed;
  final double height;

  /// What the button does, before the label.
  final IconData? icon;

  /// The words get a little smaller where they don't fit, in place of "…".
  final bool shrink;

  /// Any other mark in the icon's place (a logo).
  final Widget? leading;
  final double fontSize;
  final FontWeight weight;

  /// Accent outline (used with the "Last used" badge).
  final bool highlighted;

  /// Small pill sitting on the top edge, at the start side.
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final words = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: type.label.copyWith(
        fontSize: fontSize,
        fontWeight: weight,
        color: c.text,
      ),
    );
    final button = SizedBox(
      height: height,
      width: double.infinity,
      child: Material(
        color: c.field,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: highlighted ? c.accent : c.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onPressed,
          child: Padding(
            // Keeps the label off the border when the button sizes itself
            // to its text (IntrinsicWidth).
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: 10),
                ] else if (icon != null) ...[
                  Icon(
                    icon,
                    size: fontSize + 3,
                    color: onPressed == null ? c.muted : c.accent,
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: shrink
                      ? FittedBox(fit: BoxFit.scaleDown, child: words)
                      : words,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (badge == null) return button;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        PositionedDirectional(top: -10, start: 10, child: badge!),
      ],
    );
  }
}

/// Small accent pill: "Last used".
class NLBadge extends StatelessWidget {
  const NLBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.accent,
        borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: context.nlType.family,
          fontSize: 11,
          height: 1.4,
          fontWeight: FontWeight.w700,
          color: c.onAccent,
        ),
      ),
    );
  }
}

/// Plain text link in the accent color, at least 44px tall.
class NLLink extends StatelessWidget {
  const NLLink({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.fontSize = 15,
    this.weight = FontWeight.w500,
    this.color,
    this.minHeight = NewLookMetrics.minTap,
  });

  final String label;
  final VoidCallback onTap;

  /// What the link does, before the label.
  final IconData? icon;
  final double fontSize;
  final FontWeight weight;
  final Color? color;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? context.nl.accent;
    final text = Text(
      label,
      style: TextStyle(
        fontFamily: context.nlType.family,
        fontSize: fontSize,
        fontWeight: weight,
        color: ink,
      ),
    );
    return Semantics(
      link: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Align(
            widthFactor: 1,
            child: icon == null
                ? text
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: fontSize + 3, color: ink),
                      const SizedBox(width: 6),
                      Flexible(child: text),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// `ButtonStyle.backgroundBuilder` that paints [gradient] behind an enabled
/// button, so Material buttons get the wine gradient of [NLPrimaryButton].
/// Disabled buttons keep their flat disabled colour.
ButtonLayerBuilder nlGradientBackground(
  Gradient gradient, {
  double radius = 10,
}) {
  return (context, states, child) {
    if (states.contains(WidgetState.disabled)) {
      return child ?? const SizedBox.shrink();
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  };
}
