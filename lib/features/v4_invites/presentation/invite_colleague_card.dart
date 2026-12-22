import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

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
  });

  final MyInviteStore store;

  /// The system's share sheet unless a test gives its own.
  final ShareInvite? share;

  /// Around the card; there is no gap either while it is hidden.
  final EdgeInsetsGeometry padding;

  @override
  State<InviteColleagueCard> createState() => _InviteColleagueCardState();
}

class _InviteColleagueCardState extends State<InviteColleagueCard> {
  final _shareKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // New counts each time the tab is opened.
    unawaited(widget.store.load(refresh: true));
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
        (String text, Rect? origin) async {
          await SharePlus.instance.share(
            ShareParams(text: text, sharePositionOrigin: origin),
          );
        };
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
    builder: (context, invite, _) => invite == null
        ? const SizedBox.shrink()
        : Padding(padding: widget.padding, child: _card(context, invite)),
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
