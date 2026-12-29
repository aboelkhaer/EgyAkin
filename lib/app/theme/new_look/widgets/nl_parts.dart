import 'package:flutter/material.dart';

import '../new_look_theme.dart';
import 'nl_choice.dart';
import 'nl_own_text.dart';

/// Tabs with an accent underline ("Sign in" / "Create account"), with an
/// icon each where there are many (the patient file).
class NLTabs extends StatelessWidget {
  const NLTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
    this.icons,
    this.height = 52,
    this.dense = false,
    this.pills = false,
  });

  /// In a rounded track, the chosen one in wine.
  final bool pills;

  final List<String> labels;

  /// One per label, before it; over it when [dense].
  final List<IconData>? icons;

  /// For many tabs on a phone: smaller labels, closer together.
  final bool dense;
  final int selected;
  final ValueChanged<int> onSelect;
  final double height;

  /// More tabs than this scroll sideways when they do not fit, so every
  /// label keeps the same size; fewer share the width.
  static const _maxShared = 3;

  static const _iconSize = 20.0;
  static const _iconGap = 8.0;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final row = labels.length <= _maxShared
        ? _shared(context)
        : LayoutBuilder(
            builder: (context, box) => _placed(context, box.maxWidth),
          );
    if (pills) {
      return Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 4),
        child: Container(
          padding: const EdgeInsets.all(4),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: c.hairline.withValues(alpha: .8)),
            boxShadow: c.isDark
                ? null
                : [
                    BoxShadow(
                      color: c.primary.withValues(alpha: .05),
                      blurRadius: 16,
                      offset: const Offset(0, 5),
                    ),
                  ],
          ),
          child: row,
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.hairline)),
      ),
      child: row,
    );
  }

  /// Equal shares when every label fits one, else shares as wide as the
  /// labels need, else a row that scrolls sideways.
  Widget _placed(BuildContext context, double width) {
    final widths = _widths(context);
    final share = width / labels.length;
    if (widths.every((w) => w + 8 <= share)) return _shared(context);
    final total = widths.fold(0.0, (sum, w) => sum + w + 8);
    if (total <= width) {
      final extra = (width - total) / labels.length;
      return _shared(
        context,
        flex: [for (final w in widths) ((w + 8 + extra) * 10).round()],
      );
    }
    return _ScrollingTabs(
      selected: selected,
      children: [
        for (var i = 0; i < labels.length; i++)
          _tab(context, i, padding: dense ? 8 : 14),
      ],
    );
  }

  Widget _shared(BuildContext context, {List<int>? flex}) => Row(
    children: [
      for (var i = 0; i < labels.length; i++)
        // A label that does not fit shrinks a little instead of being cut
        // with "…".
        Expanded(
          flex: flex?[i] ?? 1,
          child: _tab(context, i, padding: 4, shrink: true),
        ),
    ],
  );

  TextStyle _style(BuildContext context, {required bool selected}) {
    final c = context.nl;
    return context.nlType.label.copyWith(
      fontSize: switch ((dense, icons != null)) {
        (true, true) => pills ? 12 : 13,
        (true, false) => 15,
        (false, true) => 16,
        (false, false) => 17,
      },
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      color: !selected
          ? c.muted
          : pills
          ? c.onPrimary
          : c.text,
    );
  }

  /// What each tab needs, bold, with its icon.
  List<double> _widths(BuildContext context) => [
    for (final label in labels)
      () {
        final painter = TextPainter(
          text: TextSpan(
            text: label,
            style: _style(context, selected: true),
          ),
          maxLines: 1,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final width = painter.width;
        painter.dispose();
        return icons == null || dense ? width : width + _iconSize + _iconGap;
      }(),
  ];

  Widget _content(BuildContext context, int i) {
    final on = i == selected;
    final text = Text(
      labels[i],
      maxLines: 1,
      style: _style(context, selected: on),
    );
    final icon = icons?[i];
    if (icon == null) return text;
    final c = context.nl;
    final mark = Icon(
      icon,
      size: pills && dense ? 18 : _iconSize,
      color: !on
          ? c.muted
          : pills
          ? c.onPrimary
          : c.accent,
    );
    return dense
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [mark, const SizedBox(height: 3), text],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [mark, const SizedBox(width: _iconGap), text],
          );
  }

  Widget _tab(
    BuildContext context,
    int i, {
    required double padding,
    bool shrink = false,
  }) {
    final c = context.nl;
    final on = i == selected;
    final content = _content(context, i);
    if (pills) {
      final radius = BorderRadius.circular(14);
      return Semantics(
        selected: on,
        button: true,
        child: InkWell(
          onTap: on ? null : () => onSelect(i),
          borderRadius: radius,
          child: AnimatedContainer(
            duration: NewLookMetrics.reduceMotion(context)
                ? Duration.zero
                : NewLookMetrics.tap,
            height: height,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? c.primary : c.primary.withValues(alpha: 0),
              borderRadius: radius,
            ),
            padding: EdgeInsets.symmetric(horizontal: padding),
            child: shrink
                ? FittedBox(fit: BoxFit.scaleDown, child: content)
                : content,
          ),
        ),
      );
    }
    return Semantics(
      selected: on,
      button: true,
      child: InkWell(
        onTap: on ? null : () => onSelect(i),
        child: AnimatedContainer(
          duration: NewLookMetrics.reduceMotion(context)
              ? Duration.zero
              : NewLookMetrics.tap,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on && icons != null
                ? c.accent.withValues(alpha: c.isDark ? .12 : .06)
                : Colors.transparent,
            border: Border(
              bottom: BorderSide(
                width: 3,
                color: on ? c.accent : Colors.transparent,
              ),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: padding),
            child: shrink
                ? FittedBox(fit: BoxFit.scaleDown, child: content)
                : content,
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
    this.done,
  });

  /// 1-based.
  final int step;
  final int total;
  final String label;

  /// The steps that are really done, where one can be passed over. Null
  /// colors every step up to [step].
  final Set<int>? done;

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
                      color: (done?.contains(i) ?? i <= step)
                          ? c.accent
                          : c.border,
                      borderRadius: BorderRadius.circular(2),
                      border: done != null && i == step
                          ? Border.all(color: c.accent)
                          : null,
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
          Icons.warning_amber_rounded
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
              child: NLOwnText(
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
    this.icons,
    this.filled = false,
  });

  final List<String> options;

  /// The chosen one in wine, on a rounder track.
  final bool filled;

  /// One icon before each label, when given.
  final List<IconData>? icons;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: filled && c.isDark
            ? c.text.withValues(alpha: .06)
            : c.segmentTrack,
        borderRadius: BorderRadius.circular(filled ? 14 : NewLookMetrics.radius),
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
                        color: filled
                            ? (i == selected
                                  ? c.primary
                                  : c.primary.withValues(alpha: 0))
                            : i == selected
                            ? c.segmentThumb
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(filled ? 10 : 8),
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
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (icons case final icons?) ...[
                            Icon(
                              icons[i],
                              size: 18,
                              color: i != selected
                                  ? c.muted
                                  : filled
                                  ? c.onPrimary
                                  : c.accent,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Flexible(
                            child: Text(
                              options[i],
                              maxLines: 2,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: type.label.copyWith(
                                fontWeight: i == selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                fontSize: filled ? 14 : null,
                                color: i != selected
                                    ? c.muted
                                    : filled
                                    ? c.onPrimary
                                    : c.text,
                              ),
                            ),
                          ),
                        ],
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
                child: NLCheckMark(selected: value),
              ),
            ),
          ),
        ),
        const SizedBox(width: 2),
        // The words answer too; a link inside them keeps its own tap.
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: () => onChanged(!value),
            child: label,
          ),
        ),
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
