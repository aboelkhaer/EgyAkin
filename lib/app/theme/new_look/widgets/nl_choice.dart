import 'package:flutter/material.dart';

import '../new_look_theme.dart';

/// The app's radio button: one of several. Only the mark, 22 px; the row or
/// card around it takes the tap.
class NLRadioMark extends StatelessWidget {
  const NLRadioMark({super.key, required this.selected, this.size = 22});

  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    final line = context.nlSelected.line;
    final still = NewLookMetrics.reduceMotion(context);
    return AnimatedContainer(
      duration: still ? Duration.zero : NewLookMetrics.tap,
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? line : context.nl.fieldBorder,
          width: 2,
        ),
      ),
      child: AnimatedContainer(
        duration: still ? Duration.zero : NewLookMetrics.tap,
        width: selected ? size * .5 : 0,
        height: selected ? size * .5 : 0,
        decoration: BoxDecoration(shape: BoxShape.circle, color: line),
      ),
    );
  }
}

/// The app's check box: any number of several, or yes. Only the mark, 22 px.
class NLCheckMark extends StatelessWidget {
  const NLCheckMark({
    super.key,
    required this.selected,
    this.enabled = true,
    this.size = 22,
  });

  final bool selected;

  /// False: ticked for good, e.g. what is already in the list.
  final bool enabled;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final fill = enabled ? c.primary : c.muted;
    return AnimatedContainer(
      duration: NewLookMetrics.reduceMotion(context)
          ? Duration.zero
          : NewLookMetrics.tap,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: selected ? fill : Colors.transparent,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: selected ? fill : c.fieldBorder, width: 2),
      ),
      child: selected
          ? Icon(
              Icons.check_rounded,
              size: size - 6,
              color: enabled ? c.onPrimary : c.surface,
            )
          : null,
    );
  }
}

/// A row with a mark and [child]; the whole row takes the tap.
class NLOptionRow extends StatelessWidget {
  const NLOptionRow({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.multiple = false,
    this.mark,
    this.trailing,
  });

  final bool selected;
  final VoidCallback? onTap;
  final Widget child;

  /// A check box instead of a radio button.
  final bool multiple;

  /// In place of the radio button or the check box.
  final Widget? mark;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: selected,
    inMutuallyExclusiveGroup: !multiple,
    enabled: onTap != null,
    child: InkWell(
      borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: NewLookMetrics.minTap),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Row(
            children: [
              mark ??
                  (multiple
                      ? NLCheckMark(selected: selected)
                      : NLRadioMark(selected: selected)),
              const SizedBox(width: 12),
              Expanded(child: child),
              ?trailing,
            ],
          ),
        ),
      ),
    ),
  );
}
