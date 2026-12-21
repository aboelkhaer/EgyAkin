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

  /// More tabs than this scroll sideways when they do not fit, so every
  /// label keeps the same size; fewer share the width.
  static const _maxShared = 3;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.hairline)),
      ),
      child: labels.length <= _maxShared
          ? _shared(context)
          : LayoutBuilder(
              builder: (context, constraints) =>
                  _fits(context, constraints.maxWidth)
                  ? _shared(context)
                  : _ScrollingTabs(
                      selected: selected,
                      children: [
                        for (var i = 0; i < labels.length; i++)
                          _tab(context, i, padding: 14),
                      ],
                    ),
            ),
    );
  }

  Widget _shared(BuildContext context) => Row(
    children: [
      for (var i = 0; i < labels.length; i++)
        // A label that does not fit shrinks a little instead of being cut
        // with "…".
        Expanded(child: _tab(context, i, padding: 4, shrink: true)),
    ],
  );

  TextStyle _style(BuildContext context, int i) {
    final c = context.nl;
    return context.nlType.label.copyWith(
      fontSize: 17,
      fontWeight: i == selected ? FontWeight.w700 : FontWeight.w500,
      color: i == selected ? c.text : c.muted,
    );
  }

  /// Whether every label fits an equal share of [width] at full size.
  bool _fits(BuildContext context, double width) {
    final share = width / labels.length - 8;
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(
          text: label,
          style: _style(context, selected).copyWith(fontWeight: FontWeight.w700),
        ),
        maxLines: 1,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final fits = painter.width <= share;
      painter.dispose();
      if (!fits) return false;
    }
    return true;
  }

  Widget _tab(
    BuildContext context,
    int i, {
    required double padding,
    bool shrink = false,
  }) {
    final text = Text(labels[i], maxLines: 1, style: _style(context, i));
    return Semantics(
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
                color: i == selected ? context.nl.accent : Colors.transparent,
              ),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: padding),
            child: shrink
                ? FittedBox(fit: BoxFit.scaleDown, child: text)
                : text,
          ),
        ),
      ),
    );
  }
}

/// Tabs in a sideways-scrolling row; the selected one is brought into view.
class _ScrollingTabs extends StatefulWidget {
  const _ScrollingTabs({required this.selected, required this.children});

  final int selected;
  final List<Widget> children;

  @override
  State<_ScrollingTabs> createState() => _ScrollingTabsState();
}

class _ScrollingTabsState extends State<_ScrollingTabs> {
  final _selectedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _reveal();
  }

  @override
  void didUpdateWidget(_ScrollingTabs old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) _reveal();
  }

  void _reveal() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final tab = _selectedKey.currentContext;
    final box = tab?.findRenderObject();
    if (tab == null || box == null) return;
    // Only this row moves, not the page around it.
    Scrollable.of(tab).position.ensureVisible(
      box,
      alignment: .5,
      duration: NewLookMetrics.reduceMotion(tab)
          ? Duration.zero
          : NewLookMetrics.tap,
    );
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    key: const ValueKey('nl-tabs-scroll'),
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (var i = 0; i < widget.children.length; i++)
          KeyedSubtree(
            key: i == widget.selected ? _selectedKey : ValueKey('nl-tab-$i'),
            child: widget.children[i],
          ),
      ],
    ),
  );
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
