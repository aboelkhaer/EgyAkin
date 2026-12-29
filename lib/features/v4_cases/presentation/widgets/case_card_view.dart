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
}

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
  Widget build(BuildContext context) {
    final c = context.nl;
    final card = widget.card;
    final sections = _sections(context);
    final shown = _whole ? sections : sections.take(1).toList();
    final editing = widget.onLeaveOut != null;
    return Material(
      key: const ValueKey('case-card'),
      color: editing
          ? (c.isDark ? c.text.withValues(alpha: .05) : c.background)
          : c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          editing ? 16 : NewLookMetrics.radius,
        ),
        side: BorderSide(color: editing ? c.hairline : c.border),
      ),
      child: Padding(
        padding: editing
            ? const EdgeInsets.all(12)
            : const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (editing)
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: c.successFill,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.verified_user_outlined,
                      size: 15,
                      color: c.success,
                    ),
                  )
                else
                  Icon(Icons.shield_outlined, size: 18, color: c.success),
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
            for (final section in shown) ...[
              const SizedBox(height: 14),
              section,
            ],
            if (card.isEmpty) ...[
              const SizedBox(height: 10),
              Text(
                context.tr('There is nothing on this card.'),
                style: context.nlType.small.copyWith(color: c.muted),
              ),
            ],
            if (widget.collapsible && sections.length > 1)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: NLLink(
                  key: const ValueKey('case-card-toggle'),
                  label: context.tr(
                    _whole ? 'Show less' : 'Show the whole case',
                  ),
                  icon: _whole
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  onTap: () => setState(() => _whole = !_whole),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Sex, age and classification.
  Widget? _person(BuildContext context) {
    final card = widget.card;
    final sex = switch (card.sex) {
      'male' => context.tr('Male'),
      'female' => context.tr('Female'),
      _ => null,
    };
    final facts = [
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
    if (facts.isEmpty) return null;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [for (final (part, text) in facts) _chip(context, part, text)],
    );
  }

  Widget _chip(BuildContext context, String part, String text) {
    final c = context.nl;
    final leaveOut = widget.onLeaveOut;
    return Container(
      decoration: leaveOut == null
          ? BoxDecoration(
              color: c.segmentTrack,
              borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
            )
          : BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.border),
            ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                12,
                6,
                leaveOut == null ? 12 : 0,
                6,
              ),
              child: Text(
                text,
                style: context.nlType.small.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.text,
                ),
              ),
            ),
          ),
          if (leaveOut != null) _leaveOutButton(context, part, text),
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

  List<Widget> _sections(BuildContext context) {
    final card = widget.card;
    return [
      if (card.complaints.isNotEmpty)
        _section(context, CasePart.complaints, [
          for (final line in card.complaints) _line(context, line),
        ]),
      if (card.history.isNotEmpty)
        _section(context, CasePart.history, [
          for (final line in card.history) _line(context, line),
        ]),
      if (card.labs.isNotEmpty)
        _section(context, CasePart.labs, [
          for (final lab in card.labs) _lab(context, lab),
        ]),
      if (card.medicines.isNotEmpty)
        _section(context, CasePart.medicines, [
          if (widget.onLeaveOut == null)
            Text(
              [
                for (final m in card.medicines) m.name.text(arabic: _arabic),
              ].join(_arabic ? '، ' : ', '),
              style: context.nlType.small.copyWith(color: context.nl.text),
            )
          else
            for (final m in card.medicines)
              _row(
                context,
                m.key,
                m.name.text(arabic: _arabic),
                Text(
                  m.name.text(arabic: _arabic),
                  style: context.nlType.small.copyWith(color: context.nl.text),
                ),
              ),
        ]),
      if (card.outcome.isNotEmpty)
        _section(context, CasePart.outcome, [
          for (final line in card.outcome) _line(context, line),
        ]),
    ];
  }

  Widget _section(BuildContext context, String part, List<Widget> lines) {
    final title = context.tr(CasePart.title(part));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: context.nlType.small.copyWith(
                    fontWeight: FontWeight.w700,
                    color: context.nl.muted,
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
        for (final (i, line) in lines.indexed) ...[
          SizedBox(height: i == 0 ? 4 : 6),
          line,
        ],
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

  Widget _line(BuildContext context, CaseLine line) {
    final c = context.nl;
    final style = context.nlType.small;
    return _row(
      context,
      line.key,
      line.label,
      Text.rich(
        TextSpan(
          children: [
            if (line.label.isNotEmpty)
              TextSpan(
                text: '${line.label}: ',
                style: style.copyWith(color: c.muted),
              ),
            TextSpan(
              text: [
                for (final v in line.values) v.text(arabic: _arabic),
              ].join(_arabic ? '، ' : ', '),
              style: style.copyWith(fontWeight: FontWeight.w600, color: c.text),
            ),
          ],
        ),
      ),
    );
  }

  /// Some stored names end with the unit already ("K mEq/L").
  static String _labName(CaseLab lab) {
    final unit = lab.unit;
    if (unit == null) return lab.label;
    final name = lab.label.toLowerCase().endsWith(' ${unit.toLowerCase()}')
        ? lab.label.substring(0, lab.label.length - unit.length).trim()
        : lab.label;
    return '$name ($unit)';
  }

  Widget _lab(BuildContext context, CaseLab lab) => _row(
    context,
    lab.key,
    lab.label,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        NLOwnText(
          _labName(lab),
          style: context.nlType.small.copyWith(color: context.nl.muted),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [for (final p in lab.points) _LabPoint(point: p)],
        ),
      ],
    ),
  );
}

/// "Day 3  6.2 ↑"
class _LabPoint extends StatelessWidget {
  const _LabPoint({required this.point});

  final CaseLabPoint point;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final style = context.nlType.small;
    final when = point.atDischarge
        ? context.tr('At discharge')
        : point.day == null
        ? null
        : context.tr('Day {n}').replaceAll('{n}', '${point.day}');
    final range = switch (point.range) {
      LabRange.high => context.tr('High'),
      LabRange.low => context.tr('Low'),
      null => null,
    };
    final value = '${point.value}';
    return Semantics(
      label: [?when, value, ?range].join(' '),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: range == null ? c.segmentTrack : c.dangerFill,
          borderRadius: BorderRadius.circular(8),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (when != null) ...[
                Text(when, style: style.copyWith(color: c.muted)),
                const SizedBox(width: 6),
              ],
              Text(
                value,
                style: style.copyWith(
                  fontWeight: FontWeight.w700,
                  color: range == null ? c.text : c.danger,
                ),
              ),
              if (range != null)
                Icon(
                  point.range == LabRange.high
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  size: 14,
                  color: c.danger,
                ),
            ],
          ),
        ),
      ),
    );
  }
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
    return Container(
      key: const ValueKey('case-card-locked'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_outline_rounded, size: 20, color: c.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.tr(
                    communityOnly
                        ? 'Only doctors with an approved card see the case.'
                        : pending
                        ? 'Your syndicate card is being reviewed. The case opens for you once it is verified.'
                        : 'Verify your syndicate card to see the case.',
                  ),
                  style: context.nlType.small.copyWith(color: c.text),
                ),
              ),
            ],
          ),
          if (!communityOnly && !pending && onUpload != null) ...[
            const SizedBox(height: 12),
            NLSecondaryButton(
              key: const ValueKey('case-card-upload'),
              label: context.tr('Upload syndicate card'),
              icon: Icons.badge_outlined,
              height: 46,
              onPressed: onUpload,
            ),
          ],
        ],
      ),
    );
  }
}
