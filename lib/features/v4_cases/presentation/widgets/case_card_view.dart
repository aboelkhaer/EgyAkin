import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../data/case_models.dart';

/// The names of the card's parts, as the server spells them.
abstract final class CasePart {
  static const ageBand = 'age_band';
  static const sex = 'sex';
  static const classification = 'classification';
  static const complaints = 'complaints';
  static const history = 'history';
  static const labs = 'labs';
  static const medicines = 'medications';
  static const outcome = 'outcome';

  static String title(String part) => switch (part) {
    ageBand => 'Age group',
    sex => 'Sex',
    classification => 'Classification',
    complaints => 'Complaints',
    history => 'History',
    labs => 'Labs',
    medicines => 'Medicines',
    _ => 'Outcome',
  };

  static IconData icon(String part) => switch (part) {
    complaints => Icons.sick_outlined,
    history => Icons.history_rounded,
    labs => Icons.science_outlined,
    medicines => Icons.medication_outlined,
    _ => Icons.flag_outlined,
  };

  static Color tone(NewLookColors c, String part) => switch (part) {
    complaints => c.warning,
    history => c.info,
    medicines => c.success,
    _ => c.accent,
  };
}

/// A quiet ground for the lines of one part.
Color _inset(NewLookColors c) =>
    c.isDark ? c.text.withValues(alpha: .05) : c.background;

/// A case without its patient's identity. The same widget draws it in the
/// feed, in its post and in the preview before posting, so the doctor sees
/// what readers will see.
class CaseCardView extends StatefulWidget {
  const CaseCardView({
    super.key,
    required this.card,
    this.collapsible = false,
    this.onLeaveOut,
  });

  final CaseCard card;

  /// Starts with the first lines only, for the feed.
  final bool collapsible;

  /// Shows a button on every line that takes it, or its part, off the card.
  /// Null when the card is only read.
  final void Function(String key, CaseWord words)? onLeaveOut;

  @override
  State<CaseCardView> createState() => _CaseCardViewState();
}

class _CaseCardViewState extends State<CaseCardView> {
  late bool _whole = !widget.collapsible;

  bool get _arabic => Directionality.of(context) == TextDirection.rtl;

  @override
  Widget build(BuildContext context) =>
      widget.onLeaveOut == null ? _reading(context) : _editing(context);

  Widget _empty(BuildContext context) => Text(
    context.tr('There is nothing on this card.'),
    style: context.nlType.small.copyWith(color: context.nl.muted),
  );

  /// As readers see it.
  Widget _reading(BuildContext context) {
    final c = context.nl;
    final sections = _sections(context);
    final shown = _whole ? sections : sections.take(1).toList();
    final hidden = sections.skip(shown.length).map((s) => s.$1).toList();
    return Material(
      key: const ValueKey('case-card'),
      color: c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: c.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _CaseHead(
            icon: Icons.assignment_outlined,
            title:
                widget.card.classification?.text(arabic: _arabic) ??
                context.tr('Case'),
            facts: [
              for (final (part, text) in _facts(context))
                if (part != CasePart.classification)
                  (
                    switch ((part, widget.card.sex)) {
                      (CasePart.sex, 'male') => Icons.male_rounded,
                      (CasePart.sex, _) => Icons.female_rounded,
                      _ => Icons.cake_outlined,
                    },
                    text,
                  ),
            ],
          ),
          if (widget.card.isEmpty)
            Padding(padding: const EdgeInsets.all(14), child: _empty(context)),
          if (shown.isNotEmpty)
            AnimatedSize(
              duration: NewLookMetrics.reduceMotion(context)
                  ? Duration.zero
                  : NewLookMetrics.page,
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 16,
                  children: [for (final (_, section) in shown) section],
                ),
              ),
            ),
          if (widget.collapsible && sections.length > 1)
            _Toggle(
              whole: _whole,
              hidden: hidden,
              onTap: () => setState(() => _whole = !_whole),
            ),
        ],
      ),
    );
  }

  /// Before posting: every line can be taken off.
  Widget _editing(BuildContext context) {
    final c = context.nl;
    return Material(
      key: const ValueKey('case-card'),
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.hairline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _TintedTile(
                  icon: Icons.verified_user_outlined,
                  tone: c.success,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr('Case without patient identity'),
                    style: context.nlType.small.copyWith(
                      fontWeight: FontWeight.w600,
                      color: c.success,
                    ),
                  ),
                ),
              ],
            ),
            if (_person(context) case final person?) ...[
              const SizedBox(height: 10),
              person,
            ],
            for (final (_, section) in _sections(context)) ...[
              const SizedBox(height: 14),
              section,
            ],
            if (widget.card.isEmpty) ...[
              const SizedBox(height: 10),
              _empty(context),
            ],
          ],
        ),
      ),
    );
  }

  /// Sex, age and classification, each with its part.
  List<(String, String)> _facts(BuildContext context) {
    final card = widget.card;
    final sex = switch (card.sex) {
      'male' => context.tr('Male'),
      'female' => context.tr('Female'),
      _ => null,
    };
    return [
      if (sex != null) (CasePart.sex, sex),
      if (card.ageBand case final band?)
        (
          CasePart.ageBand,
          // Kept in its own order inside Arabic text.
          context.tr('{band} years').replaceAll('{band}', '\u2066$band\u2069'),
        ),
      if (card.classification case final name?)
        (CasePart.classification, name.text(arabic: _arabic)),
    ];
  }

  Widget? _person(BuildContext context) {
    final facts = _facts(context);
    if (facts.isEmpty) return null;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [for (final (part, text) in facts) _chip(context, part, text)],
    );
  }

  Widget _chip(BuildContext context, String part, String text) {
    final c = context.nl;
    return Container(
      decoration: BoxDecoration(
        color: _inset(c),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 0, 6),
              child: Text(
                text,
                style: context.nlType.small.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.text,
                ),
              ),
            ),
          ),
          _leaveOutButton(context, part, text),
        ],
      ),
    );
  }

  Widget _leaveOutButton(BuildContext context, String key, String label) =>
      IconButton(
        key: ValueKey('leave-out-$key'),
        tooltip: '${context.tr('Leave out')}: $label',
        onPressed: () =>
            widget.onLeaveOut!(key, CaseWord(en: label, ar: label)),
        icon: Icon(Icons.close_rounded, size: 18, color: context.nl.muted),
      );

  /// Every part that has something, by its name.
  List<(String, Widget)> _sections(BuildContext context) {
    final card = widget.card;
    final reading = widget.onLeaveOut == null;
    return [
      for (final (part, lines) in [
        (CasePart.complaints, card.complaints),
        (CasePart.history, card.history),
      ])
        if (lines.isNotEmpty)
          (
            part,
            _section(context, part, [
              for (final line in lines) _line(context, line),
            ]),
          ),
      if (card.labs.isNotEmpty)
        (
          CasePart.labs,
          _section(context, CasePart.labs, [
            for (final lab in card.labs) _lab(context, lab),
          ]),
        ),
      if (card.medicines.isNotEmpty)
        (
          CasePart.medicines,
          _section(context, CasePart.medicines, [
            if (reading)
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final m in card.medicines)
                    _Value(m.name.text(arabic: _arabic)),
                ],
              )
            else
              for (final m in card.medicines)
                _row(
                  context,
                  m.key,
                  m.name.text(arabic: _arabic),
                  Text(
                    m.name.text(arabic: _arabic),
                    style: context.nlType.small.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.nl.text,
                    ),
                  ),
                ),
          ]),
        ),
      if (card.outcome.isNotEmpty)
        (
          CasePart.outcome,
          _section(context, CasePart.outcome, [
            for (final line in card.outcome) _line(context, line),
          ]),
        ),
    ];
  }

  Widget _section(BuildContext context, String part, List<Widget> lines) {
    final c = context.nl;
    final title = context.tr(CasePart.title(part));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            _TintedTile(
              icon: CasePart.icon(part),
              tone: CasePart.tone(c, part),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: context.nlType.label.copyWith(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
            ),
            if (widget.onLeaveOut case final leaveOut?)
              NLLink(
                key: ValueKey('leave-out-$part'),
                label: context.tr('Leave out all'),
                icon: Icons.remove_circle_outline_rounded,
                fontSize: 14,
                onTap: () => leaveOut(part, CaseWord(en: title, ar: title)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: _inset(c),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, line) in lines.indexed) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    indent: 12,
                    endIndent: 12,
                    color: c.hairline,
                  ),
                Padding(
                  padding: widget.onLeaveOut == null
                      ? const EdgeInsets.symmetric(horizontal: 12, vertical: 10)
                      : const EdgeInsetsDirectional.fromSTEB(12, 8, 0, 8),
                  child: line,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, String key, String label, Widget child) =>
      widget.onLeaveOut == null
      ? child
      : Row(
          children: [
            Expanded(child: child),
            _leaveOutButton(context, key, label),
          ],
        );

  /// The question, then its answers: beside it when one short answer fits.
  Widget _line(BuildContext context, CaseLine line) {
    final values = [for (final v in line.values) v.text(arabic: _arabic)];
    final question = NLOwnText(
      line.label,
      style: context.nlType.small.copyWith(
        fontSize: 13.5,
        color: context.nl.muted,
      ),
    );
    final Widget child;
    if (line.label.isEmpty) {
      child = _values(values);
    } else if (values.length == 1 && values.single.length <= 14) {
      child = Row(
        children: [
          Expanded(child: question),
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: _Value(values.single),
          ),
        ],
      );
    } else {
      child = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [question, _values(values)],
      );
    }
    return _row(context, line.key, line.label, child);
  }

  Widget _values(List<String> values) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [for (final v in values) _Value(v)],
  );

  /// Some stored names end with the unit already ("K mEq/L").
  static String _labName(CaseLab lab) {
    final unit = lab.unit;
    if (unit == null) return lab.label;
    return lab.label.toLowerCase().endsWith(' ${unit.toLowerCase()}')
        ? lab.label.substring(0, lab.label.length - unit.length).trim()
        : lab.label;
  }

  Widget _lab(BuildContext context, CaseLab lab) => _row(
    context,
    lab.key,
    lab.label,
    _LabResult(name: _labName(lab), unit: lab.unit, points: lab.points),
  );
}

/// The wine head of a case: what it is, that nobody is named on it, and
/// whom it is about.
class _CaseHead extends StatelessWidget {
  const _CaseHead({
    required this.icon,
    required this.title,
    this.facts = const [],
  });

  final IconData icon;
  final String title;
  final List<(IconData, String)> facts;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return NLWinePanel(
      borderRadius: BorderRadius.zero,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: nlWineGlass(),
                child: Icon(icon, size: 22, color: c.panelText),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: type.label.copyWith(
                        fontSize: 16.5,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        color: c.panelText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 14,
                          color: c.panelMuted,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            context.tr('Case without patient identity'),
                            style: type.small.copyWith(
                              fontSize: 12.5,
                              height: 1.35,
                              color: c.panelMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (facts.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (icon, text) in facts)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: nlWineGlass(radius: 99),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 15, color: c.panelText),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            text,
                            style: type.label.copyWith(
                              fontSize: 13,
                              color: c.panelText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Opens or closes the rest of the card, and shows what it holds.
class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.whole,
    required this.hidden,
    required this.onTap,
  });

  final bool whole;

  /// The parts not shown now.
  final List<String> hidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      button: true,
      child: InkWell(
        key: const ValueKey('case-card-toggle'),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.hairline)),
          ),
          child: Row(
            children: [
              for (final part in hidden) ...[
                _TintedTile(
                  icon: CasePart.icon(part),
                  tone: CasePart.tone(c, part),
                ),
                const SizedBox(width: 5),
              ],
              if (hidden.isNotEmpty) const SizedBox(width: 5),
              Expanded(
                child: Text(
                  context.tr(whole ? 'Show less' : 'Show the whole case'),
                  textAlign: hidden.isEmpty ? TextAlign.start : TextAlign.end,
                  style: context.nlType.label.copyWith(
                    fontSize: 13.5,
                    color: c.accent,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                whole ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                size: 20,
                color: c.accent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The mark of one part, in its own colour.
class _TintedTile extends StatelessWidget {
  const _TintedTile({required this.icon, required this.tone});

  final IconData icon;
  final Color tone;

  @override
  Widget build(BuildContext context) => Container(
    width: 28,
    height: 28,
    decoration: BoxDecoration(
      color: tone.withValues(alpha: context.nl.isDark ? .2 : .1),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Icon(icon, size: 16, color: tone),
  );
}

/// One answer, or one medicine.
class _Value extends StatelessWidget {
  const _Value(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: c.hairline),
      ),
      child: NLOwnText(
        text,
        style: context.nlType.small.copyWith(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: c.text,
        ),
      ),
    );
  }
}

String? _labWhen(BuildContext context, CaseLabPoint point) => point.atDischarge
    ? context.tr('At discharge')
    : point.day == null
    ? null
    : context.tr('Day {n}').replaceAll('{n}', '${point.day}');

/// "Day 3 6.2 High", for a screen reader.
String _labSpoken(BuildContext context, CaseLabPoint point) => [
  ?_labWhen(context, point),
  '${point.value}',
  ?switch (point.range) {
    LabRange.high => context.tr('High'),
    LabRange.low => context.tr('Low'),
    null => null,
  },
].join(' ');

/// One test. A single reading is one line, its value at the end; more of
/// them are a chart under the name.
class _LabResult extends StatelessWidget {
  const _LabResult({
    required this.name,
    required this.unit,
    required this.points,
  });

  final String name;
  final String? unit;
  final List<CaseLabPoint> points;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final small = context.nlType.small;
    final quiet = small.copyWith(fontSize: 12, height: 1.35, color: c.muted);
    final single = points.length == 1 ? points.single : null;
    final when = single == null ? null : _labWhen(context, single);
    final measure = unit == null
        ? null
        : Text(
            unit!,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.end,
            style: quiet,
          );
    final head = Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              NLOwnText(
                name,
                style: small.copyWith(
                  fontSize: 13.5,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                  color: c.text,
                ),
              ),
              if (when != null) ...[
                const SizedBox(height: 2),
                ExcludeSemantics(child: Text(when, style: quiet)),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (single != null)
                Semantics(
                  label: _labSpoken(context, single),
                  excludeSemantics: true,
                  child: _LabValue(point: single, size: 18),
                ),
              ?measure,
            ],
          ),
        ),
      ],
    );
    if (single != null) return head;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        head,
        const SizedBox(height: 10),
        _LabChart(points: points),
      ],
    );
  }
}

/// "6.2 ↑": red with an arrow when it is out of range, plain otherwise. No
/// range is not the same as normal, so it never says so.
class _LabValue extends StatelessWidget {
  const _LabValue({required this.point, required this.size});

  final CaseLabPoint point;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final out = point.range != null;
    final value = Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.ltr,
      children: [
        Text(
          '${point.value}',
          style: context.nlType.small.copyWith(
            fontSize: size,
            height: 1.3,
            fontWeight: FontWeight.w700,
            color: out ? c.danger : c.text,
          ),
        ),
        if (out) ...[
          const SizedBox(width: 2),
          Icon(
            point.range == LabRange.high
                ? Icons.arrow_upward_rounded
                : Icons.arrow_downward_rounded,
            size: size * .85,
            color: c.danger,
          ),
        ],
      ],
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: out
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
              decoration: BoxDecoration(
                color: c.dangerFill,
                borderRadius: BorderRadius.circular(8),
              ),
              child: value,
            )
          : value,
    );
  }
}

/// The readings of one test in their order: the value over its dot, the day
/// under it. Too many for the width scroll sideways.
class _LabChart extends StatelessWidget {
  const _LabChart({required this.points});

  final List<CaseLabPoint> points;

  static const _narrowest = 50.0;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.hairline),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final fits = box.maxWidth ~/ _narrowest;
          if (points.length <= fits) return _plot(context, box.maxWidth);
          // Half a reading at the edge tells that there are more.
          final column = box.maxWidth / (fits - .5);
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: _plot(context, column * points.length),
          );
        },
      ),
    );
  }

  Widget _plot(BuildContext context, double width) {
    final c = context.nl;
    Widget columns(Widget Function(CaseLabPoint) cell) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final p in points)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: cell(p),
            ),
          ),
      ],
    );
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            columns(
              (p) => Semantics(
                label: _labSpoken(context, p),
                excludeSemantics: true,
                child: Center(
                  heightFactor: 1,
                  child: _LabValue(point: p, size: 14.5),
                ),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 44,
              child: CustomPaint(
                painter: _TrendPainter(
                  points: points,
                  line: c.info,
                  outside: c.danger,
                  ground: c.surface,
                  rtl: Directionality.of(context) == TextDirection.rtl,
                ),
              ),
            ),
            const SizedBox(height: 4),
            ExcludeSemantics(
              child: columns(
                (p) => Text(
                  _labWhen(context, p) ?? '',
                  textAlign: TextAlign.center,
                  style: context.nlType.small.copyWith(
                    fontSize: 11.5,
                    height: 1.25,
                    color: c.muted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// How the readings went, each dot in the middle of its own column.
class _TrendPainter extends CustomPainter {
  const _TrendPainter({
    required this.points,
    required this.line,
    required this.outside,
    required this.ground,
    required this.rtl,
  });

  final List<CaseLabPoint> points;
  final Color line;
  final Color outside;
  final Color ground;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    const edge = 7.0;
    final values = [for (final p in points) p.value.toDouble()];
    final low = values.reduce((a, b) => a < b ? a : b);
    final high = values.reduce((a, b) => a > b ? a : b);
    final column = size.width / values.length;
    final spots = [
      for (final (i, v) in values.indexed)
        Offset(
          column * ((rtl ? values.length - 1 - i : i) + .5),
          high == low
              ? size.height / 2
              : size.height -
                    edge -
                    (size.height - edge * 2) * (v - low) / (high - low),
        ),
    ];
    canvas
      ..drawPath(
        Path()..addPolygon([
          Offset(spots.first.dx, size.height),
          ...spots,
          Offset(spots.last.dx, size.height),
        ], true),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [line.withValues(alpha: .2), line.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      )
      ..drawPath(
        Path()..addPolygon(spots, false),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = line,
      );
    for (final (i, spot) in spots.indexed) {
      canvas
        ..drawCircle(spot, 6, Paint()..color = ground)
        ..drawCircle(
          spot,
          4,
          Paint()..color = points[i].range == null ? line : outside,
        );
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.points != points ||
      old.line != line ||
      old.outside != outside ||
      old.ground != ground ||
      old.rtl != rtl;
}

/// Shown instead of the card until the reader's syndicate card is verified.
class CaseCardLocked extends StatelessWidget {
  const CaseCardLocked({super.key, required this.pending, this.onUpload});

  /// The reader's card is with an admin already.
  final bool pending;
  final VoidCallback? onUpload;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    // A card alone does not open patients for a community account.
    final communityOnly = signedInIsCommunityOnly();
    return Material(
      key: const ValueKey('case-card-locked'),
      color: c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: c.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _CaseHead(
            icon: Icons.lock_outline_rounded,
            title: context.tr('Case'),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                Text(
                  context.tr(
                    communityOnly
                        ? 'Only doctors with an approved card see the case.'
                        : pending
                        ? 'Your syndicate card is being reviewed. The case opens for you once it is verified.'
                        : 'Verify your syndicate card to see the case.',
                  ),
                  style: context.nlType.small.copyWith(
                    height: 1.45,
                    color: c.text,
                  ),
                ),
                if (!communityOnly && !pending && onUpload != null)
                  NLSecondaryButton(
                    key: const ValueKey('case-card-upload'),
                    label: context.tr('Upload syndicate card'),
                    icon: Icons.badge_outlined,
                    height: 46,
                    onPressed: onUpload,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
