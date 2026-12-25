import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:flutter/material.dart';

/// List row: optional leading chip or avatar, a title with a muted line under
/// it, optional time, and an action (usually a small tinted [AppButton]).
/// Draws a divider above itself.
class AppListRow extends StatelessWidget {
  const AppListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.subtitleColor,
    this.leading,
    this.meta,
    this.action,
    this.onTap,
    this.showDivider = true,
  });

  final String title;
  final String? subtitle;

  /// Muted when left out; danger for something late or critical.
  final Color? subtitleColor;
  final Widget? leading;

  /// Short muted text before the action, e.g. "6h ago".
  final String? meta;
  final Widget? action;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        hoverColor: t.rowHover,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            border: showDivider
                ? Border(top: BorderSide(color: t.divider))
                : null,
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: AppSpace.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.table.copyWith(
                        color: t.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.secondary.copyWith(
                          color: subtitleColor ?? t.muted,
                        ),
                      ),
                  ],
                ),
              ),
              if (meta != null) ...[
                const SizedBox(width: AppSpace.md),
                Text(meta!, style: AppText.caption.copyWith(color: t.muted)),
              ],
              if (action != null) ...[
                const SizedBox(width: AppSpace.md),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Round initials avatar (32px by default).
class AppInitialsAvatar extends StatelessWidget {
  const AppInitialsAvatar({
    super.key,
    required this.name,
    this.size = 32,
    this.background,
    this.foreground,
  });

  final String name;
  final double size;
  final Color? background;
  final Color? foreground;

  static String initialsOf(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty && p.toLowerCase() != 'dr.')
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first.characters.first;
    final second = parts.length > 1 ? parts[1].characters.first : '';
    return (first + second).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background ?? t.primarySoft,
        shape: BoxShape.circle,
      ),
      child: Text(
        initialsOf(name),
        style: AppText.caption.copyWith(
          color: foreground ?? t.primaryText,
          fontWeight: FontWeight.w600,
          fontSize: size * 0.375,
        ),
      ),
    );
  }
}
