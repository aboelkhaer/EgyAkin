import 'package:flutter/material.dart';

import '../new_look_theme.dart';

/// Two tabs with an accent underline ("Sign in" / "Create account").
class NLTabs extends StatelessWidget {
  const NLTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
    this.height = 52,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.hairline)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                selected: i == selected,
                button: true,
                child: InkWell(
                  onTap: i == selected ? null : () => onSelect(i),
                  child: AnimatedContainer(
                    duration: NewLookMetrics.reduceMotion(context)
                        ? Duration.zero
                        : NewLookMetrics.tap,
                    height: height,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          width: 3,
                          color: i == selected ? c.accent : Colors.transparent,
                        ),
                      ),
                    ),
                    // A label that does not fit shrinks a little instead of
                    // being cut with "…".
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          labels[i],
                          maxLines: 1,
                          style: type.label.copyWith(
                            fontSize: 17,
                            fontWeight: i == selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: i == selected ? c.text : c.muted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Bars for a multi-step form, with "Step 1 of 2 · Your account" below.
class NLStepIndicator extends StatelessWidget {
  const NLStepIndicator({
    super.key,
    required this.step,
    required this.total,
    required this.label,
  });

  /// 1-based.
  final int step;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              for (var i = 1; i <= total; i++) ...[
                if (i > 1) const SizedBox(width: 6),
                Expanded(
                  child: AnimatedContainer(
                    key: ValueKey('nl-step-bar-$i'),
                    duration: NewLookMetrics.reduceMotion(context)
                        ? Duration.zero
                        : NewLookMetrics.tap,
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= step ? c.accent : c.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: context.nlType.small
                .copyWith(fontWeight: FontWeight.w700, color: c.text),
          ),
        ],
      ),
    );
  }
}

/// One live rule under a password field.
class NLRule {
  const NLRule(this.label, this.met);

  final String label;
  final bool met;
}

/// Password rules that tick as the user types.
class NLPasswordRules extends StatelessWidget {
  const NLPasswordRules({super.key, required this.rules});

  final List<NLRule> rules;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final rule in rules)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Semantics(
              label: rule.label,
              checked: rule.met,
              excludeSemantics: true,
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: NewLookMetrics.reduceMotion(context)
                        ? Duration.zero
                        : NewLookMetrics.tap,
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: rule.met ? c.success : Colors.transparent,
                      border: Border.all(
                        color: rule.met ? c.success : c.border,
                        width: 1.5,
                      ),
                    ),
                    child: rule.met
                        ? Icon(Icons.check_rounded,
                            size: 13, color: c.background)
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      rule.label,
                      style: type.small.copyWith(
                        color: rule.met ? c.success : c.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

enum NLNoticeKind { danger, warning, success, info }

/// Status line: icon + words on a soft fill (offline, sign-in errors).
class NLNotice extends StatelessWidget {
  const NLNotice({
    super.key,
    required this.text,
    this.kind = NLNoticeKind.warning,
    this.icon,
  });

  final String text;
  final NLNoticeKind kind;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final (fg, bg, defaultIcon) = switch (kind) {
      NLNoticeKind.danger => (
          c.danger,
          c.dangerFill,
          Icons.warning_amber_rounded
        ),
      NLNoticeKind.warning => (
          c.warning,
          c.warningFill,
          Icons.wifi_off_rounded
        ),
      NLNoticeKind.success => (
          c.success,
          c.successFill,
          Icons.check_circle_outline_rounded
        ),
      NLNoticeKind.info => (c.info, c.infoFill, Icons.info_outline_rounded),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        ),
        child: Row(
          children: [
            Icon(icon ?? defaultIcon, size: 18, color: fg),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: context.nlType.small
                    .copyWith(fontWeight: FontWeight.w600, color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Segmented control for 2–3 options.
class NLSegmented extends StatelessWidget {
  const NLSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final List<String> options;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.segmentTrack,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      ),
      // A long label wraps to a second line instead of being cut; every
      // segment takes the tallest one's height.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == selected,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelect(i),
                    child: AnimatedContainer(
                      duration: NewLookMetrics.reduceMotion(context)
                          ? Duration.zero
                          : NewLookMetrics.tap,
                      constraints: const BoxConstraints(minHeight: 42),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color:
                            i == selected ? c.segmentThumb : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: i == selected
                            ? const [
                                BoxShadow(
                                  color: Color(0x1F000000),
                                  blurRadius: 2,
                                  offset: Offset(0, 1),
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        options[i],
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: type.label.copyWith(
                          fontWeight:
                              i == selected ? FontWeight.w600 : FontWeight.w500,
                          color: i == selected ? c.text : c.muted,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Page dots: the current one is a 28px accent bar.
class NLPageDots extends StatelessWidget {
  const NLPageDots({super.key, required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      label: '${index + 1} / $count',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            AnimatedContainer(
              duration: NewLookMetrics.reduceMotion(context)
                  ? Duration.zero
                  : NewLookMetrics.tap,
              width: i == index ? 28 : 10,
              height: 6,
              decoration: BoxDecoration(
                color: i == index ? c.accent : c.border,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Square checkbox (22px) with a label that can hold a link.
class NLCheckbox extends StatelessWidget {
  const NLCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget label;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Row(
      children: [
        Semantics(
          checked: value,
          button: true,
          child: InkWell(
            onTap: () => onChanged(!value),
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: AnimatedContainer(
                  duration: NewLookMetrics.reduceMotion(context)
                      ? Duration.zero
                      : NewLookMetrics.tap,
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: value ? c.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: value ? c.primary : c.fieldBorder,
                      width: 2,
                    ),
                  ),
                  child: value
                      ? Icon(Icons.check_rounded, size: 16, color: c.onPrimary)
                      : null,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 2),
        Expanded(child: label),
      ],
    );
  }
}

/// "—— or ——" divider.
class NLOrDivider extends StatelessWidget {
  const NLOrDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: c.hairline)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label,
            style: context.nlType.small.copyWith(color: c.muted),
          ),
        ),
        Expanded(child: Container(height: 1, color: c.hairline)),
      ],
    );
  }
}
