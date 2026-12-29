import 'dart:async';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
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
    this.featured = false,
  });

  final ChallengeApi api;

  /// Opens the challenge; done when the doctor comes back from it.
  final Future<void> Function() onOpen;

  /// The home answer this card is shown with: a newer one reads the
  /// challenge again.
  final Object? home;
  final DateTime Function()? now;

  /// Drawn as the phone Home's wine banner.
  final bool featured;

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
    final open = challenge != null && !challenge.isOver(_now);
    if (widget.featured) {
      return AnimatedSize(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        child: open
            ? _featured(context, challenge)
            : const SizedBox(width: double.infinity),
      );
    }
    if (!open) {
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

  Widget _featured(BuildContext context, Challenge challenge) {
    final c = context.nl;
    final type = context.nlType;
    final ink = c.onPrimary;
    final radius = BorderRadius.circular(20);
    Widget ring(double size, double alpha) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ink.withValues(alpha: alpha), width: 1.2),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: HomePress(
        scale: .98,
        child: DecoratedBox(
          key: const ValueKey('challenge-home-card'),
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: homeShadow(c, tint: c.primary),
          ),
          child: Semantics(
            button: true,
            child: Material(
              color: c.primary,
              borderRadius: radius,
              clipBehavior: Clip.antiAlias,
              child: Ink(
                decoration: BoxDecoration(gradient: c.primaryGradient),
                child: InkWell(
                  onTap: _open,
                  child: Stack(
                    children: [
                      PositionedDirectional(
                        end: -40,
                        top: -50,
                        child: ring(150, .1),
                      ),
                      PositionedDirectional(
                        end: -10,
                        top: -20,
                        child: ring(90, .08),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: ink.withValues(alpha: .14),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: ink.withValues(alpha: .18),
                                ),
                              ),
                              child: Icon(
                                Icons.emoji_events_rounded,
                                size: 24,
                                color: ink,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    context.tr('Weekly challenge'),
                                    style: type.small.copyWith(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: ink.withValues(alpha: .75),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  NLOwnText(
                                    challenge.titleFor(
                                      profileLanguage(context),
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: type.label.copyWith(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: ink,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    _status(context, challenge),
                                    style: type.small.copyWith(
                                      fontSize: 12,
                                      color: ink.withValues(alpha: .8),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: ink,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.arrow_forward_rounded,
                                size: 17,
                                color: c.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
