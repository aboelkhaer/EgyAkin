import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:egy_akin/app/services/share_text.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:egy_akin/features/profile/presentation/widgets/profile_tab_loading.dart';

import '../../../app/services/app_analytics.dart';
import '../../../app/theme/new_look/new_look.dart';
import '../../../app/utilities/custom_snack_bar.dart';
import '../../../app/utilities/translation_extension.dart';
import '../data/doctor_invite.dart';
import '../data/my_invite_store.dart';

typedef ShareInvite = Future<void> Function(String text, Rect? origin);

/// "Invite a colleague" on the Profile tab: share or copy my link, and how
/// many joined with it. Nothing until the server answers, so the tab is as it
/// was on a server without invites.
class InviteColleagueCard extends StatefulWidget {
  const InviteColleagueCard({
    super.key,
    required this.store,
    this.share,
    this.padding = EdgeInsets.zero,
    this.featured = false,
  });

  final MyInviteStore store;

  /// The system's share sheet unless a test gives its own.
  final ShareInvite? share;

  /// Around the card; there is no gap either while it is hidden.
  final EdgeInsetsGeometry padding;

  /// The wine card of the phone's Profile tab.
  final bool featured;

  @override
  State<InviteColleagueCard> createState() => _InviteColleagueCardState();
}

class _InviteColleagueCardState extends State<InviteColleagueCard> {
  final _shareKey = GlobalKey();
  late bool _waiting = widget.store.isWaiting;

  @override
  void initState() {
    super.initState();
    // New counts each time the tab is opened.
    unawaited(
      widget.store.load(refresh: true).whenComplete(() {
        if (mounted && _waiting) setState(() => _waiting = false);
      }),
    );
  }

  Future<void> _share(DoctorInvite invite) async {
    unawaited(AppAnalytics.track('colleague_invite_shared'));
    // iPads open the share sheet from the button.
    final box = _shareKey.currentContext?.findRenderObject();
    final origin = box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    final share =
        widget.share ??
        (String text, Rect? origin) =>
            shareTextOrCopy(context, text, origin: origin);
    await share(invite.text, origin);
  }

  Future<void> _copy(DoctorInvite invite) async {
    final copied = context.tr('Link copied');
    await Clipboard.setData(ClipboardData(text: invite.url));
    if (mounted) customSnackBar(context: context, message: copied);
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.store,
    builder: (context, invite, _) {
      if (widget.featured) {
        return ProfileTabSwap(
          padding: widget.padding,
          loading: invite == null && _waiting,
          skeleton: const InviteSkeleton(),
          child: invite == null ? null : _featured(context, invite),
        );
      }
      return invite == null
          ? const SizedBox.shrink()
          : Padding(padding: widget.padding, child: _card(context, invite));
    },
  );

  Widget _card(BuildContext context, DoctorInvite invite) {
    final c = context.nl;
    final type = context.nlType;
    final small = type.small.copyWith(color: c.muted);
    return NLCard(
      key: const ValueKey('invite-colleague'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.person_add_alt_1_outlined, color: c.accent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.tr('Invite a colleague'),
                  style: type.label.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            invite.joined == 0
                ? context.tr('Share your link with a doctor you know.')
                : context
                      .tr('{joined} joined · {verified} verified')
                      .replaceAll('{joined}', '${invite.joined}')
                      .replaceAll('{verified}', '${invite.verified}'),
            key: const ValueKey('invite-counts'),
            style: small,
          ),
          if (invite.points case final points?) ...[
            const SizedBox(height: 4),
            Text(
              key: const ValueKey('invite-points'),
              _pointsLine(context, points),
              style: small,
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: KeyedSubtree(
                  key: _shareKey,
                  child: NLSecondaryButton(
                    key: const ValueKey('invite-share'),
                    label: context.tr('Share link'),
                    height: 44,
                    fontSize: 14,
                    leading: Icon(
                      Icons.ios_share_rounded,
                      size: 18,
                      color: c.accent,
                    ),
                    onPressed: () => unawaited(_share(invite)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NLSecondaryButton(
                  key: const ValueKey('invite-copy'),
                  label: context.tr('Copy link'),
                  height: 44,
                  fontSize: 14,
                  leading: Icon(Icons.copy_rounded, size: 18, color: c.accent),
                  onPressed: () => unawaited(_copy(invite)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _featured(BuildContext context, DoctorInvite invite) {
    final c = context.nl;
    final type = context.nlType;
    final ink = c.onPrimary;
    final radius = BorderRadius.circular(20);
    final points = invite.points;
    final cap = points?.monthlyCap;
    Widget ring(double size) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ink.withValues(alpha: .1), width: 1.2),
      ),
    );
    return DecoratedBox(
      key: const ValueKey('invite-colleague'),
      decoration: BoxDecoration(
        gradient: c.primaryGradient,
        borderRadius: radius,
        boxShadow: homeShadow(c, tint: c.primary),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            PositionedDirectional(end: -50, top: -60, child: ring(170)),
            PositionedDirectional(end: -15, top: -25, child: ring(100)),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: ink.withValues(alpha: .14),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: ink.withValues(alpha: .18)),
                        ),
                        child: Icon(
                          Icons.person_add_alt_1_rounded,
                          size: 21,
                          color: ink,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('Invite a colleague'),
                              style: type.label.copyWith(
                                fontSize: 15.5,
                                height: 1.3,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              invite.joined == 0
                                  ? context.tr(
                                      'Share your link with a doctor you know.',
                                    )
                                  : context
                                        .tr(
                                          '{joined} joined · {verified} verified',
                                        )
                                        .replaceAll(
                                          '{joined}',
                                          '${invite.joined}',
                                        )
                                        .replaceAll(
                                          '{verified}',
                                          '${invite.verified}',
                                        ),
                              key: const ValueKey('invite-counts'),
                              style: type.small.copyWith(
                                fontSize: 12.5,
                                height: 1.35,
                                color: ink.withValues(alpha: .78),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (points != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: .16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.workspace_premium_rounded,
                                size: 17,
                                color: ink,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  key: const ValueKey('invite-points'),
                                  _pointsLine(context, points),
                                  style: type.small.copyWith(
                                    fontSize: 12,
                                    height: 1.4,
                                    color: ink.withValues(alpha: .88),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (cap != null && cap > 0) ...[
                            const SizedBox(height: 8),
                            ExcludeSemantics(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: (points.rewardedThisMonth / cap)
                                      .clamp(0, 1)
                                      .toDouble(),
                                  minHeight: 4,
                                  color: ink,
                                  backgroundColor: ink.withValues(alpha: .18),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    spacing: 10,
                    children: [
                      Expanded(
                        child: KeyedSubtree(
                          key: _shareKey,
                          child: _InviteButton(
                            key: const ValueKey('invite-share'),
                            icon: Icons.ios_share_rounded,
                            label: context.tr('Share link'),
                            filled: true,
                            onTap: () => unawaited(_share(invite)),
                          ),
                        ),
                      ),
                      Expanded(
                        child: _InviteButton(
                          key: const ValueKey('invite-copy'),
                          icon: Icons.copy_rounded,
                          label: context.tr('Copy link'),
                          onTap: () => unawaited(_copy(invite)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _pointsLine(BuildContext context, InvitePoints points) {
    final each = context
        .tr('Points for each colleague whose card is verified: {points}.')
        .replaceAll('{points}', '${points.perColleague}');
    final cap = points.monthlyCap;
    if (cap == null) return each;
    final month = context
        .tr('This month: {count} of {cap}.')
        .replaceAll('{count}', '${points.rewardedThisMonth}')
        .replaceAll('{cap}', '$cap');
    return '$each $month';
  }
}

class _InviteButton extends StatelessWidget {
  const _InviteButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final fg = filled ? c.primary : c.onPrimary;
    return HomePress(
      child: Semantics(
        button: true,
        child: Material(
          color: filled ? c.onPrimary : c.onPrimary.withValues(alpha: .12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
            side: filled
                ? BorderSide.none
                : BorderSide(color: c.onPrimary.withValues(alpha: .22)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 44,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 17, color: fg),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.nlType.label.copyWith(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: fg,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
