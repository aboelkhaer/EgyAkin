import 'dart:async';

import 'package:egy_akin/app/network/page_reads.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../../v4_account/presentation/points_guide_sheet.dart';
import '../../../v4_doctor_profile/data/doctor_profile_api.dart';
import '../../../v4_doctor_profile/data/doctor_profile_models.dart'
    show ProfileSection;
import '../../../v4_doctor_profile/presentation/widgets/profile_parts.dart';
import '../../../v4_patient_api/patient_api_exception.dart';
import '../../data/challenge_api.dart';
import '../../data/challenge_models.dart';
import 'challenge_parts.dart';

/// The doctors with the most right answers, my own place, and the switch
/// that shows or hides my name.
class LeaderboardView extends StatefulWidget {
  const LeaderboardView({
    super.key,
    required this.api,
    required this.profiles,
    required this.onOpenDoctor,
  });

  final ChallengeApi api;

  /// Saves whether my name shows.
  final DoctorProfileApi profiles;
  final ValueChanged<int> onOpenDoctor;

  @override
  State<LeaderboardView> createState() => _LeaderboardViewState();
}

class _LeaderboardViewState extends State<LeaderboardView>
    with StopsPageReads<LeaderboardView> {
  LeaderboardPeriod _period = LeaderboardPeriod.week;
  Leaderboard? _board;
  Object? _error;
  int _request = 0;

  /// The value the name switch is being saved with.
  bool? _showing;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final request = ++_request;
    if (_error != null) setState(() => _error = null);
    try {
      final board = await reading(() => widget.api.leaderboard(_period));
      if (mounted && request == _request) setState(() => _board = board);
    } catch (e) {
      if (mounted && request == _request) setState(() => _error = e);
    }
  }

  void _show(int index) {
    final period = LeaderboardPeriod.values[index];
    if (period == _period) return;
    setState(() {
      _period = period;
      _board = null;
    });
    unawaited(_load());
  }

  Future<void> _showMyName(bool show) async {
    if (_showing != null) return;
    setState(() => _showing = show);
    try {
      await widget.profiles.saveProfile(
        shownSections: {ProfileSection.leaderboard: show},
      );
      if (mounted) await _load();
    } catch (e) {
      if (mounted) showProfileSnack(context, profileErrorText(context, e));
    } finally {
      if (mounted) setState(() => _showing = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final board = _board;
    final error = _error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NLSegmented(
          key: const ValueKey('leaderboard-period'),
          options: [context.tr('This week'), context.tr('All time')],
          selected: _period.index,
          onSelect: _show,
        ),
        const SizedBox(height: 8),
        Text(
          context.tr('Most right answers first, then the shorter time.'),
          style: context.nlType.small.copyWith(color: context.nl.muted),
        ),
        const SizedBox(height: 12),
        if (error != null)
          ProfileLoadProblem(
            offline:
                error is PatientApiException &&
                error.failure == PatientApiFailure.offline,
            onRetry: _load,
          )
        else if (board == null)
          const ProfileSkeleton(
            key: ValueKey('leaderboard-loading'),
            heights: [56, 56, 56],
          )
        else ...[
          _mine(context, board),
          const SizedBox(height: 12),
          if (board.top.isEmpty)
            _empty(context, board)
          else ...[
            NLCard(
              padding: const EdgeInsets.all(4),
              child: Column(
                children: [
                  for (final (i, place) in board.top.indexed) ...[
                    if (i > 0) Divider(height: 1, color: context.nl.hairline),
                    _PlaceRow(place: place, onOpen: widget.onOpenDoctor),
                  ],
                ],
              ),
            ),
            if (board.hiddenCount > 0) ...[
              const SizedBox(height: 8),
              Text(
                _hiddenText(context, board.hiddenCount),
                key: const ValueKey('leaderboard-hidden'),
                style: context.nlType.small.copyWith(color: context.nl.muted),
              ),
            ],
          ],
          const SizedBox(height: 4),
          const PointsGuideLink(),
        ],
      ],
    );
  }

  String _hiddenText(BuildContext context, int count) => count == 1
      ? context.tr('1 doctor finished with a hidden name')
      : context
            .tr('{count} doctors finished with a hidden name')
            .replaceAll('{count}', '$count');

  Widget _empty(BuildContext context, Leaderboard board) => Padding(
    key: const ValueKey('leaderboard-empty'),
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Column(
      children: [
        Icon(Icons.emoji_events_outlined, size: 40, color: context.nl.muted),
        const SizedBox(height: 12),
        Text(
          board.hiddenCount > 0
              ? _hiddenText(context, board.hiddenCount)
              : context.tr(
                  _period == LeaderboardPeriod.week
                      ? 'No results this week yet'
                      : 'No results yet',
                ),
          textAlign: TextAlign.center,
          style: context.nlType.label.copyWith(color: context.nl.text),
        ),
      ],
    ),
  );

  /// My place, also when it is below the list, and the name switch.
  Widget _mine(BuildContext context, Leaderboard board) {
    final c = context.nl;
    final type = context.nlType;
    final rank = board.hidden ? null : board.myRank;
    final text = board.hidden
        ? context.tr('Your name is hidden, so you have no place here.')
        : rank == null
        ? context.tr('You have no right answers here yet.')
        : context.tr('Your place: {rank}').replaceAll('{rank}', '$rank');
    final label = context.tr('Show my name to other doctors');
    return NLCard(
      key: const ValueKey('leaderboard-me'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(text, style: type.label.copyWith(color: c.text)),
              ),
              if (rank != null)
                _Score(points: board.myPoints, seconds: board.mySeconds),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: Text(label, style: type.small.copyWith(color: c.muted)),
              ),
              Semantics(
                label: label,
                child: Switch.adaptive(
                  key: const ValueKey('leaderboard-show-me'),
                  value: _showing ?? !board.hidden,
                  onChanged: _showing != null ? null : _showMyName,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow({required this.place, required this.onOpen});

  final LeaderboardPlace place;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final center = place.center?.nameFor(profileLanguage(context));
    return Material(
      key: ValueKey('place-${place.doctorId}'),
      color: place.isMe ? c.segmentTrack : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => onOpen(place.doctorId),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 28),
                child: Text(
                  '${place.rank}',
                  semanticsLabel: context
                      .tr('Rank {rank}')
                      .replaceAll('{rank}', '${place.rank}'),
                  textAlign: TextAlign.center,
                  style: type.label.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: place.rank <= 3 ? c.accent : c.muted,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ProfileAvatar(name: place.name, image: place.image, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    NLOwnText(
                      place.isMe
                          ? '${place.name} (${context.tr('You')})'
                          : place.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: type.label.copyWith(color: c.text),
                    ),
                    if (center != null)
                      NLOwnText(
                        center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.small.copyWith(color: c.muted),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _Score(points: place.points, seconds: place.seconds),
            ],
          ),
        ),
      ),
    );
  }
}

/// Right answers over the time they took.
class _Score extends StatelessWidget {
  const _Score({required this.points, required this.seconds});

  final int points;
  final int seconds;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final time = challengeTime(seconds);
    return Semantics(
      label:
          '${context.tr('Right answers')}: $points, '
          '${context.tr('Time')}: $time',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_rounded, size: 16, color: c.success),
              const SizedBox(width: 2),
              Text(
                '$points',
                style: type.label.copyWith(
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
            ],
          ),
          Text(
            time,
            textDirection: TextDirection.ltr,
            style: type.small.copyWith(fontSize: 13, color: c.muted),
          ),
        ],
      ),
    );
  }
}
