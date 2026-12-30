import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../data/doctor_profile_models.dart';
import 'paper_parts.dart';

/// A soft inset tile for one paper or post.
class _Tile extends StatelessWidget {
  const _Tile({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final body = Padding(padding: const EdgeInsets.all(12), child: child);
    return Material(
      color: c.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? body
          : Semantics(
              button: true,
              child: InkWell(onTap: onTap, child: body),
            ),
    );
  }
}

/// Tiles with a little space between them.
class ProfileTiles extends StatelessWidget {
  const ProfileTiles({super.key, required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, tile) in tiles.indexed) ...[
        if (i > 0) const SizedBox(height: 8),
        tile,
      ],
    ],
  );
}

/// One paper, poster or thesis.
class ProfilePaperTile extends StatelessWidget {
  const ProfilePaperTile({super.key, required this.paper, this.onTap});

  final ProfilePaper paper;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final kind = paperKind(context, paper.type) ?? context.tr('Paper');
    final place = paperPlace([paper.journal, paper.year?.toString()]);
    return _Tile(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NLIconTile(paperIcon(paper.type), size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kind,
                  style: type.label.copyWith(fontSize: 11.5, color: c.accent),
                ),
                const SizedBox(height: 2),
                NLOwnText(
                  paper.title,
                  style: type.label.copyWith(
                    fontSize: 14.5,
                    height: 1.35,
                    color: c.text,
                  ),
                ),
                if (place != null) ...[
                  const SizedBox(height: 3),
                  NLOwnText(
                    place,
                    style: type.small.copyWith(fontSize: 13, color: c.muted),
                  ),
                ],
                if (paper.authors case final authors?)
                  NLOwnText(
                    authors,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.small.copyWith(fontSize: 12.5, color: c.muted),
                  ),
                if (paper.usedMyCases) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: c.successFill,
                      borderRadius: BorderRadius.circular(
                        NewLookMetrics.pillRadius,
                      ),
                    ),
                    child: Text(
                      context.tr('Used EGYAKIN cases'),
                      style: type.label.copyWith(
                        fontSize: 11.5,
                        color: c.success,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 8),
            Icon(Icons.open_in_new_rounded, size: 17, color: c.muted),
          ],
        ],
      ),
    );
  }
}

/// The doctor's ORCID iD.
class ProfileOrcidTile extends StatelessWidget {
  const ProfileOrcidTile({super.key, required this.orcid, required this.onTap});

  final String orcid;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return _Tile(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFA6CE39),
              shape: BoxShape.circle,
            ),
            child: const Text(
              'iD',
              textDirection: TextDirection.ltr,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'ORCID $orcid',
              textDirection: TextDirection.ltr,
              textAlign: Directionality.of(context) == TextDirection.rtl
                  ? TextAlign.right
                  : TextAlign.left,
              style: context.nlType.label.copyWith(fontSize: 14, color: c.text),
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.open_in_new_rounded, size: 17, color: c.muted),
        ],
      ),
    );
  }
}

/// No papers yet on my own profile.
class ProfilePapersInvite extends StatelessWidget {
  const ProfilePapersInvite({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Material(
      color: c.accent.withValues(alpha: c.isDark ? .1 : .04),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.accent.withValues(alpha: .22)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final (icon, label) in const [
                    (Icons.description_outlined, 'Paper'),
                    (Icons.school_outlined, 'Thesis'),
                    (Icons.slideshow_outlined, 'Poster'),
                  ])
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(
                          NewLookMetrics.pillRadius,
                        ),
                        border: Border.all(color: c.hairline),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, size: 13, color: c.muted),
                          const SizedBox(width: 4),
                          Text(
                            context.tr(label),
                            style: type.small.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: c.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('Add your papers, thesis or posters'),
                      style: type.label.copyWith(fontSize: 14.5, color: c.text),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: c.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      size: 20,
                      color: c.onPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One recent community post: its day at the start, then what it says and
/// how it was received.
class ProfilePostTile extends StatelessWidget {
  const ProfilePostTile({super.key, required this.post, required this.onTap});

  final ProfilePost post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    Widget chip(IconData icon, String text, Color tone, {String? label}) =>
        Semantics(
          label: label ?? text,
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: tone.withValues(alpha: c.isDark ? .18 : .08),
              borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: tone),
                const SizedBox(width: 5),
                Text(
                  text,
                  style: type.label.copyWith(fontSize: 12, color: tone),
                ),
              ],
            ),
          ),
        );
    return _Tile(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PostDay(post.createdAt?.toLocal()),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NLOwnText(
                  post.content ?? context.tr('A post with a photo'),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: type.body.copyWith(
                    fontSize: 14.5,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                    color: c.text,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    chip(
                      post.likes > 0
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      '${post.likes}',
                      post.likes > 0 ? c.accent : c.muted,
                      label: '${post.likes} ${context.tr('likes')}',
                    ),
                    chip(
                      Icons.chat_bubble_outline_rounded,
                      '${post.comments}',
                      post.comments > 0 ? c.info : c.muted,
                      label: '${post.comments} ${context.tr('Comments')}',
                    ),
                    if (post.hasMedia)
                      chip(
                        Icons.image_outlined,
                        context.tr('Photo'),
                        c.success,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(Icons.chevron_right_rounded, size: 20, color: c.muted),
        ],
      ),
    );
  }
}

/// The day of a post, as a leaf of a calendar.
class _PostDay extends StatelessWidget {
  const _PostDay(this.date);

  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final day = date;
    Widget line(String text, TextStyle style) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, style: style),
    );
    return Semantics(
      label: day == null
          ? context.tr('Community post')
          : context.nlDates().format(day),
      excludeSemantics: true,
      child: Container(
        width: 52,
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
        decoration: BoxDecoration(
          gradient: c.primaryGradient,
          borderRadius: BorderRadius.circular(14),
        ),
        child: day == null
            ? Icon(Icons.forum_outlined, size: 22, color: c.onPrimary)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  line(
                    context.nlDates('d').format(day),
                    type.label.copyWith(
                      fontSize: 19,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      color: c.onPrimary,
                    ),
                  ),
                  line(
                    context.nlDates('MMM').format(day),
                    type.label.copyWith(
                      fontSize: 12,
                      height: 1.3,
                      color: c.onPrimary,
                    ),
                  ),
                  line(
                    context.nlDates('yyyy').format(day),
                    type.small.copyWith(
                      fontSize: 10.5,
                      height: 1.3,
                      color: c.onPrimary.withValues(alpha: .75),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
