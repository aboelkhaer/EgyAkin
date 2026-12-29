import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart' show HomeSurface;
import 'package:egy_akin/app/shared/widgets/custom_cached_network_image.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../data/doctor_profile_models.dart';
import 'profile_parts.dart';

/// "2018 – Present", "2015 – 2018", "2018"; null when no year is known.
String? positionYears(BuildContext context, ProfilePosition p) {
  final to = p.current ? context.tr('Until now') : p.toYear?.toString();
  final from = p.fromYear?.toString();
  if (from == null) return to;
  if (to == null || to == from) return from;
  // Two years stay in their order on an Arabic page.
  return p.current ? '$from – $to' : context.ltr('$from – $to');
}

/// The doctor's own words; long texts open with "Show more".
class ProfileAboutText extends StatefulWidget {
  const ProfileAboutText(this.text, {super.key});

  final String text;

  @override
  State<ProfileAboutText> createState() => _ProfileAboutTextState();
}

class _ProfileAboutTextState extends State<ProfileAboutText> {
  static const _lines = 6;
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final style = context.nlType.body.copyWith(
      fontSize: 15,
      color: context.nl.text,
    );
    return LayoutBuilder(
      builder: (context, box) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: _lines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: box.maxWidth);
        final long = painter.didExceedMaxLines;
        painter.dispose();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NLOwnText(
              widget.text,
              style: style,
              maxLines: long && !_open ? _lines : null,
              overflow: long && !_open ? TextOverflow.ellipsis : null,
            ),
            if (long)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: NLLink(
                  key: const ValueKey('about-more'),
                  label: context.tr(_open ? 'Show less' : 'Show more'),
                  icon: _open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                  onTap: () => setState(() => _open = !_open),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Rows separated by thin lines.
class ProfileRows extends StatelessWidget {
  const ProfileRows({super.key, required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, row) in rows.indexed) ...[
        if (i > 0) Divider(height: 1, color: context.nl.hairline),
        row,
      ],
    ],
  );
}

/// A title with up to two quieter lines under it, and an optional action.
class ProfileRow extends StatelessWidget {
  const ProfileRow({
    super.key,
    required this.title,
    this.lines = const [],
    this.leading,
    this.trailing,
    this.onTap,
    this.maxTitleLines,
  });

  final String title;
  final List<String> lines;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final int? maxTitleLines;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NLOwnText(
                    title,
                    maxLines: maxTitleLines,
                    overflow: maxTitleLines == null
                        ? null
                        : TextOverflow.ellipsis,
                    style: type.label.copyWith(color: c.text),
                  ),
                  for (final line in lines)
                    NLOwnText(line, style: type.small.copyWith(color: c.muted)),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          ],
        ),
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        child: row,
      ),
    );
  }
}

/// Interests as small labels.
class ProfileInterests extends StatelessWidget {
  const ProfileInterests(this.interests, {super.key});

  final List<ProfileLabel> interests;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final lang = profileLanguage(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final interest in interests)
          Container(
            key: ValueKey('interest-${interest.key}'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: c.accent.withValues(alpha: c.isDark ? 0.14 : 0.07),
              borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
            ),
            child: Text(
              interest.labelFor(lang),
              style: context.nlType.small.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.isDark ? c.text : c.primary,
              ),
            ),
          ),
      ],
    );
  }
}

/// Research counts: how many cases, how complete, how many studies.
class ProfileResearchNumbers extends StatelessWidget {
  const ProfileResearchNumbers(this.research, {super.key, this.onCases});

  final ProfileResearch research;
  final VoidCallback? onCases;

  @override
  Widget build(BuildContext context) {
    final pct = research.completenessPct;
    final cells = [
      _cell(
        context,
        'cases',
        '${research.cases}',
        context.tr('Cases'),
        onTap: onCases,
      ),
      _cell(
        context,
        'complete',
        '${research.completeCases}',
        context.tr('Minimum data reached'),
      ),
      if (pct != null)
        _cell(
          context,
          'completeness',
          '$pct%',
          context.tr('Average filled'),
        ),
      _cell(context, 'studies', '${research.studies}', context.tr('Studies')),
    ];
    return Column(
      children: [
        for (var i = 0; i < cells.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 8),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: cells[i]),
                if (i + 1 < cells.length) ...[
                  const SizedBox(width: 8),
                  Expanded(child: cells[i + 1]),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _cell(
    BuildContext context,
    String key,
    String value,
    String label, {
    VoidCallback? onTap,
  }) {
    final c = context.nl;
    final type = context.nlType;
    return Material(
      key: ValueKey('research-$key'),
      color: c.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                textDirection: TextDirection.ltr,
                style: type.label.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
              Text(
                label,
                style: type.small.copyWith(
                  fontSize: 13,
                  color: c.muted,
                  decoration: onTap == null ? null : TextDecoration.underline,
                  decorationColor: c.border,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A badge picture, or a medal when there is none.
class ProfileBadgeImage extends StatelessWidget {
  const ProfileBadgeImage(this.image, {super.key});

  final String? image;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final url = image;
    return ClipRRect(
      borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      child: Container(
        width: 44,
        height: 44,
        color: c.segmentTrack,
        alignment: Alignment.center,
        child: url == null
            ? Icon(Icons.emoji_events_outlined, color: c.accent)
            : CustomCachedNetworkImage(
                imageUrl: url,
                width: 44,
                height: 44,
                showLoaderPlaceholder: false,
              ),
      ),
    );
  }
}

/// How full my profile is and what to add next.
class ProfileCompletenessCard extends StatelessWidget {
  const ProfileCompletenessCard({
    super.key,
    required this.completeness,
    required this.onItem,
    this.shown = 3,
  });

  final ProfileCompleteness completeness;

  /// Gets the item's key, e.g. `headline`.
  final ValueChanged<String> onItem;
  final int shown;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = profileLanguage(context);
    final missing = completeness.missing.take(shown).toList();
    return HomeSurface(
      key: const ValueKey('profile-completeness'),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: 46,
                height: 46,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: completeness.percent / 100,
                      strokeWidth: 5,
                      strokeCap: StrokeCap.round,
                      color: c.accent,
                      backgroundColor: c.segmentTrack,
                      semanticsLabel: context.tr('Complete your profile'),
                      semanticsValue: '${completeness.percent}%',
                    ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: FittedBox(
                          child: Text(
                            '${completeness.percent}%',
                            textDirection: TextDirection.ltr,
                            style: type.label.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: c.text,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  context.tr('Complete your profile'),
                  style: type.label.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
            ],
          ),
          if (missing.isNotEmpty) ...[
            const SizedBox(height: 12),
            Material(
              color: c.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: c.hairline),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (i, item) in missing.indexed) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        indent: 46,
                        endIndent: 12,
                        color: c.hairline,
                      ),
                    InkWell(
                      key: ValueKey('complete-${item.key}'),
                      onTap: () => onItem(item.key),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 44),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: c.accent.withValues(
                                    alpha: c.isDark ? 0.18 : 0.1,
                                  ),
                                ),
                                child: Icon(
                                  Icons.add_rounded,
                                  size: 16,
                                  color: c.accent,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  item.labelFor(lang),
                                  style: type.label.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: c.text,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 20,
                                color: c.muted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ProfileProgressBar extends StatelessWidget {
  const ProfileProgressBar({super.key, required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(4),
    child: LinearProgressIndicator(
      value: percent / 100,
      minHeight: 6,
      color: context.nl.accent,
      backgroundColor: context.nl.segmentTrack,
      semanticsLabel: context.tr('Complete your profile'),
      semanticsValue: '$percent%',
    ),
  );
}
