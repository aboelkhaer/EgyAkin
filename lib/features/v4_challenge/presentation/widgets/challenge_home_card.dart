import 'dart:async';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../../v4_doctor_profile/presentation/widgets/profile_parts.dart';
import '../../data/challenge_api.dart';
import '../../data/challenge_models.dart';

/// This week's challenge on home. Nothing at all while it loads, in a week
/// with no challenge, and on a server without challenges.
class ChallengeHomeCard extends StatefulWidget {
  const ChallengeHomeCard({
    super.key,
    required this.api,
    required this.onOpen,
    this.home,
    this.now,
  });

  final ChallengeApi api;

  /// Opens the challenge; done when the doctor comes back from it.
  final Future<void> Function() onOpen;

  /// The home answer this card is shown with: a newer one reads the
  /// challenge again.
  final Object? home;
  final DateTime Function()? now;

  @override
  State<ChallengeHomeCard> createState() => _ChallengeHomeCardState();
}

class _ChallengeHomeCardState extends State<ChallengeHomeCard> {
  static const _betweenReads = Duration(minutes: 1);

  Challenge? _challenge;
  DateTime? _readAt;
  int _request = 0;

  DateTime get _now => (widget.now ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(ChallengeHomeCard old) {
    super.didUpdateWidget(old);
    // Home answers change for small things too, such as a read notification.
    if (!identical(old.home, widget.home) &&
        _now.difference(_readAt!) >= _betweenReads) {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    final request = ++_request;
    _readAt = _now;
    try {
      final challenge = await widget.api.current();
      if (mounted && request == _request) {
        setState(() => _challenge = challenge);
      }
    } catch (_) {
      // What is on screen stays; the page itself says what is wrong.
    }
  }

  Future<void> _open() async {
    await widget.onOpen();
    if (mounted) await _load();
  }

  String _status(BuildContext context, Challenge challenge) {
    final result = challenge.result;
    if (challenge.stage == ChallengeStage.finished && result != null) {
      return [
        context
            .tr('{score} of {total} right')
            .replaceAll('{score}', '${result.score}')
            .replaceAll('{total}', '${result.total}'),
        if (result.rank != null)
          context.tr('Rank {rank}').replaceAll('{rank}', '${result.rank}'),
      ].join(' · ');
    }
    if (challenge.stage == ChallengeStage.started) {
      return context.tr('You opened it and the clock is running');
    }
    final lastDay = challenge.lastDay;
    return [
      context
          .tr('Questions: {count}')
          .replaceAll('{count}', '${challenge.questionsCount}'),
      if (lastDay != null)
        context
            .tr('Open until {date}')
            .replaceAll('{date}', context.nlDates('d MMM').format(lastDay)),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final challenge = _challenge;
    if (challenge == null || challenge.isOver(_now)) {
      return const SizedBox.shrink();
    }
    final c = context.nl;
    final type = context.nlType;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NLCard(
        key: const ValueKey('challenge-home-card'),
        padding: EdgeInsets.zero,
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: _open,
            borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.segmentTrack,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.emoji_events_outlined,
                      size: 22,
                      color: c.accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          context.tr('Weekly challenge'),
                          style: type.small.copyWith(color: c.muted),
                        ),
                        NLOwnText(
                          challenge.titleFor(profileLanguage(context)),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: type.label.copyWith(color: c.text),
                        ),
                        Text(
                          _status(context, challenge),
                          style: type.small.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right_rounded, color: c.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
