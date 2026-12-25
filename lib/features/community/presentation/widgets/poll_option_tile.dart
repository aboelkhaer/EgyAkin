import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

/// One choice of a poll: its text, the share that chose it and my mark.
/// Used by every poll and by the case of the week.
class PollOptionTile extends StatelessWidget {
  const PollOptionTile({
    super.key,
    required this.text,
    required this.isMine,
    this.share,
    this.right = false,
    this.multiple = false,
    this.alwaysMark = false,
    this.onTap,
  });

  final String text;
  final bool isMine;

  /// From 0 to 1; null while the counts are hidden.
  final double? share;

  /// The right answer, once it shows.
  final bool right;

  /// Square marks: more than one can be chosen.
  final bool multiple;

  /// Draws the empty mark too, so it is clear that a choice can be made.
  final bool alwaysMark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final chosen = context.nlSelected;
    final line = right
        ? c.success
        : isMine
        ? chosen.line
        : c.border;
    final fill = right
        ? c.successFill
        : isMine
        ? chosen.fill
        : c.segmentTrack;
    final percent = share == null ? null : '${(share! * 100).round()}%';
    final mark = right
        ? Icon(Icons.check_circle_rounded, size: 18, color: line)
        : !isMine && !alwaysMark
        ? null
        : multiple
        ? NLCheckMark(selected: isMine, size: 18)
        : NLRadioMark(selected: isMine, size: 18);
    return Semantics(
      button: onTap != null,
      selected: isMine,
      label: [
        text,
        ?percent,
        if (isMine) context.tr('Your vote'),
        if (right) context.tr('Right answer'),
      ].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NewLookMetrics.radius),
          side: BorderSide(color: line, width: isMine || right ? 1.5 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              if (share case final share? when share > 0)
                Positioned.fill(
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: share.clamp(0.0, 1.0),
                    child: ColoredBox(color: fill),
                  ),
                ),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: NewLookMetrics.minTap,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      if (mark != null) ...[mark, const SizedBox(width: 8)],
                      Expanded(
                        child: NLOwnText(
                          text,
                          style: context.nlType.small.copyWith(
                            fontWeight: FontWeight.w600,
                            color: c.text,
                          ),
                        ),
                      ),
                      if (percent != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          percent,
                          style: context.nlType.small.copyWith(
                            fontWeight: FontWeight.w600,
                            color: c.text,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
