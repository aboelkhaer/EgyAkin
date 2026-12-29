import 'package:flutter/material.dart';

import '../new_look_theme.dart';

/// One row of [NLMenuButton].
class NLMenuItem {
  const NLMenuItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.key,
    this.destructive = false,
  });

  final Key? key;
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  /// Delete, remove: in red.
  final bool destructive;
}

/// "More" button whose menu opens under it: every row has an icon and is
/// 44 px high. The card itself is `popupMenuTheme` of the app's theme, so
/// other menus look the same.
class NLMenuButton extends StatelessWidget {
  const NLMenuButton({
    super.key,
    required this.items,
    this.tooltip,
    this.icon = Icons.more_vert_rounded,
    this.color,
    this.style,
  });

  final ButtonStyle? style;
  final List<NLMenuItem> items;
  final String? tooltip;
  final IconData icon;

  /// The button's own colour (on the dark panel); null is the muted text.
  final Color? color;

  static PopupMenuThemeData themeFor(NewLookColors c) => PopupMenuThemeData(
    color: c.surface,
    surfaceTintColor: Colors.transparent,
    shadowColor: Colors.black38,
    elevation: 8,
    position: PopupMenuPosition.under,
    menuPadding: const EdgeInsets.all(6),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: c.hairline),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return PopupMenuButton<NLMenuItem>(
      tooltip: tooltip,
      style: style,
      padding: style == null ? const EdgeInsets.all(8) : EdgeInsets.zero,
      icon: Icon(
        icon,
        size: style == null ? null : 20,
        color: color ?? c.muted,
      ),
      constraints: const BoxConstraints(minWidth: 200, maxWidth: 320),
      offset: const Offset(0, 4),
      onSelected: (item) => item.onTap(),
      itemBuilder: (context) => [
        for (final item in items)
          PopupMenuItem(
            key: item.key,
            value: item,
            height: NewLookMetrics.minTap,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: _Row(item: item),
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.item});

  final NLMenuItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Row(
      children: [
        Icon(item.icon, size: 20, color: item.destructive ? c.danger : c.muted),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            item.label,
            style: context.nlType.label.copyWith(
              fontWeight: FontWeight.w500,
              color: item.destructive ? c.danger : c.text,
            ),
          ),
        ),
      ],
    );
  }
}
