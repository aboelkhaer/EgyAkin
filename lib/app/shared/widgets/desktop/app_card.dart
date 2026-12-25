import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';

/// White card with a 1px border and 16px corners.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.lg + 2),
    this.color,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Defaults to the palette's surface.
  final Color? color;

  /// Defaults to the palette's border. Pass [Colors.transparent] for none.
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final content = Padding(padding: padding, child: child);
    return Material(
      color: color ?? t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: borderColor ?? t.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(onTap: onTap, hoverColor: t.rowHover, child: content),
    );
  }
}

/// Card with a title row (title, optional trailing widget or "View all"
/// link) and a body that runs edge to edge, so rows can draw their own
/// dividers.
class AppSectionCard extends StatelessWidget {
  const AppSectionCard({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;

  /// Shown after the title (filters, segmented control).
  final Widget? trailing;

  /// Link on the right of the title row, e.g. "View all".
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: AppText.cardTitle.copyWith(color: t.ink),
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              subtitle!,
              style: AppText.caption.copyWith(color: t.muted),
            ),
          ),
      ],
    );

    // Keep filters + "View all" as one right-side group so spaceBetween
    // does not park the pills between the title and the action link.
    final Widget? end;
    if (trailing == null && actionLabel == null) {
      end = null;
    } else if (trailing != null && actionLabel == null) {
      end = trailing;
    } else if (trailing == null) {
      end = AppLink(
        label: actionLabel!,
        icon: Icons.arrow_forward_rounded,
        onTap: onAction,
      );
    } else {
      end = Wrap(
        spacing: AppSpace.md,
        runSpacing: AppSpace.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          trailing!,
          AppLink(
            label: actionLabel!,
            icon: Icons.arrow_forward_rounded,
            onTap: onAction,
          ),
        ],
      );
    }

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(18, 16, 18, 12),
            child: end == null
                ? titleBlock
                : Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpace.md,
                    runSpacing: AppSpace.sm,
                    children: [titleBlock, end],
                  ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Bold primary-coloured text link with a pointer cursor.
class AppLink extends StatelessWidget {
  const AppLink({
    super.key,
    required this.label,
    this.onTap,
    this.style,
    this.icon,
    this.minHeight = 0,
  });

  final String label;

  /// What the link does; a name that opens its page needs none.
  final IconData? icon;

  /// Room above and below that also takes the press.
  final double minHeight;
  final VoidCallback? onTap;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final words = Text(
      label,
      style: (style ?? AppText.buttonSmall).copyWith(color: t.primaryText),
    );
    return MouseRegion(
      cursor: onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: icon == null
              ? words
              : NLIconLabel(icon: icon!, child: words),
        ),
      ),
    );
  }
}
