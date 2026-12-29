import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../../exports.dart';
import 'desktop/desktop_patients_list.dart' show DesktopFilterChipData;

/// The bar over the phone's patients list: which patients these are, the
/// ways to take them out, and how they are sorted and filtered.
class PatientsListHeader extends StatelessWidget {
  const PatientsListHeader({
    super.key,
    required this.title,
    required this.isDark,
    this.count,
    this.actions = const [],
    this.sort,
    this.filter,
  });

  final String title;
  final bool isDark;
  final int? count;

  /// Small actions beside the title: clear, download, SPSS.
  final List<PatientsListAction> actions;
  final PatientsListAction? sort;
  final PatientsListAction? filter;

  @override
  Widget build(BuildContext context) {
    final c = isDark ? NewLookColors.dark : NewLookColors.light;
    final type = context.nlType;
    final heading = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            title,
            key: const ValueKey('patients-list-title'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: type.label.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
        ),
        if (count case final count?) ...[
          const SizedBox(width: 7),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
            decoration: BoxDecoration(
              color: c.segmentTrack,
              borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
            ),
            child: Text(
              '$count',
              style: type.label.copyWith(fontSize: 12, color: c.muted),
            ),
          ),
        ],
      ],
    );
    return _HeaderLook(
      colors: c,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 32),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: heading,
                ),
              ),
              if (actions.isNotEmpty)
                Wrap(spacing: 6, runSpacing: 6, children: actions),
            ],
          ),
          if (sort != null || filter != null) ...[
            const SizedBox(height: 8),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (sort case final sort?) Expanded(flex: 3, child: sort),
                  if (sort != null && filter != null) const SizedBox(width: 8),
                  if (filter case final filter?)
                    Expanded(flex: 2, child: filter),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderLook extends InheritedWidget {
  const _HeaderLook({required this.colors, required super.child});

  final NewLookColors colors;

  static NewLookColors of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_HeaderLook>()?.colors ??
      context.nl;

  @override
  bool updateShouldNotify(_HeaderLook old) => old.colors != colors;
}

enum PatientsActionLook { chip, select, primary }

/// One of the header's actions: an icon and a word.
class PatientsListAction extends StatelessWidget {
  const PatientsListAction({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.busy = false,
    this.look = PatientsActionLook.chip,
    this.value,
    this.badge,
    this.quiet = false,
  });

  final String label;

  /// Null while it can't be used.
  final VoidCallback? onTap;
  final IconData? icon;

  /// A spinner in place of the icon.
  final bool busy;
  final PatientsActionLook look;

  /// What is chosen now, after the label of a select.
  final String? value;

  /// How many are on, at the end of the button.
  final int? badge;

  /// A muted chip, for undoing.
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final c = _HeaderLook.of(context);
    final type = context.nlType;
    final off = onTap == null && !busy;
    final primary = look == PatientsActionLook.primary;
    final chip = look == PatientsActionLook.chip;
    final ink = primary
        ? c.onPrimary
        : quiet
        ? c.muted
        : c.text;
    final mark = primary ? c.onPrimary : (quiet ? c.muted : c.accent);
    final radius = BorderRadius.circular(chip ? 10 : 12);
    final iconSize = chip ? 15.0 : 18.0;
    final style = type.label.copyWith(
      fontSize: chip ? 12.5 : 13.5,
      height: 1.25,
      color: ink,
    );

    final words = look == PatientsActionLook.select && value != null
        ? Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$label  ',
                  style: style.copyWith(
                    color: c.muted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                TextSpan(text: value),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          )
        : Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          );

    final row = Row(
      mainAxisSize: chip ? MainAxisSize.min : MainAxisSize.max,
      mainAxisAlignment: primary
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      children: [
        if (busy)
          SizedBox(
            width: iconSize,
            height: iconSize,
            child: CircularProgressIndicator(strokeWidth: 2, color: mark),
          )
        else if (icon != null)
          Icon(icon, size: iconSize, color: mark),
        if (busy || icon != null) SizedBox(width: chip ? 5 : 8),
        if (look == PatientsActionLook.select)
          Expanded(child: words)
        else
          Flexible(child: words),
        if (badge case final n? when n > 0) ...[
          const SizedBox(width: 6),
          Container(
            constraints: const BoxConstraints(minWidth: 18),
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: primary ? c.onPrimary : c.accent,
              borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
            ),
            child: Text(
              '$n',
              textAlign: TextAlign.center,
              style: type.label.copyWith(
                fontSize: 11,
                height: 1.3,
                fontWeight: FontWeight.w700,
                color: primary ? c.primary : c.onAccent,
              ),
            ),
          ),
        ],
        if (look == PatientsActionLook.select) ...[
          const SizedBox(width: 4),
          Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: c.muted),
        ],
      ],
    );

    return Semantics(
      button: true,
      enabled: onTap != null,
      child: Opacity(
        opacity: off ? .5 : 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: chip || c.isDark
                ? null
                : [
                    BoxShadow(
                      color: (primary ? c.primary : c.text).withValues(
                        alpha: primary ? .18 : .05,
                      ),
                      blurRadius: primary ? 10 : 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Material(
            color: primary ? Colors.transparent : c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: primary ? BorderSide.none : BorderSide(color: c.hairline),
            ),
            clipBehavior: Clip.antiAlias,
            child: Ink(
              decoration: primary
                  ? BoxDecoration(gradient: c.primaryGradient)
                  : null,
              child: InkWell(
                onTap: onTap,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: chip ? 32 : 42),
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      chip ? 10 : 12,
                      chip ? 6 : 8,
                      chip ? 10 : (primary ? 12 : 8),
                      chip ? 6 : 8,
                    ),
                    child: row,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The filters on the phone's list, each with its own x, in one line that
/// moves sideways.
class PatientsFilterChips extends StatelessWidget {
  const PatientsFilterChips({
    super.key,
    required this.chips,
    this.isDark,
    this.clearLabel,
    this.onClear,
  });

  final List<DesktopFilterChipData> chips;
  final bool? isDark;

  /// Takes every filter off, pinned at the end of the line.
  final String? clearLabel;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    if (chips.isEmpty) return const SizedBox.shrink();
    final c = switch (isDark) {
      true => NewLookColors.dark,
      false => NewLookColors.light,
      null => context.nl,
    };
    final ink = c.isDark ? c.accent : c.primary;
    final line = SingleChildScrollView(
      key: const ValueKey('patients-filter-chips'),
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 6,
        children: [
          for (final chip in chips)
            Semantics(
              button: true,
              label: '${context.tr('Remove')} ${chip.label}',
              child: Material(
                color: c.accent.withValues(alpha: c.isDark ? .16 : .08),
                shape: StadiumBorder(
                  side: BorderSide(color: c.accent.withValues(alpha: .2)),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: chip.onRemove,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 8, 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 240),
                          child: Text(
                            chip.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.nlType.label.copyWith(
                              fontSize: 12,
                              height: 1.3,
                              color: ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(Icons.close_rounded, size: 14, color: ink),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(child: line),
          if (onClear != null && clearLabel != null) ...[
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: onClear,
              style: TextButton.styleFrom(
                foregroundColor: ink,
                minimumSize: const Size(0, 30),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: Icon(Icons.close_rounded, size: 14, color: ink),
              label: Text(
                clearLabel!,
                style: context.nlType.label.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
