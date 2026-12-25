import 'package:flutter/foundation.dart';

import '../data/models/get_posts_community_model_response.dart';
import '../data/polls_api.dart';

/// The polls as the server last answered them. One poll can be on screen in
/// the feed, in a search, among the saved posts and in its own post; every
/// card reads it here, so a vote on one shows on all.
abstract final class PollVotes {
  static final ValueNotifier<int> changes = ValueNotifier(0);
  static final Map<(int, int), PollModelResponse> _answers = {};

  /// Shown while votes are on their way.
  static final Map<(int, int), PollModelResponse> _hoped = {};
  static final Map<(int, int), Future<void>> _last = {};
  static final Map<(int, int), int> _waiting = {};

  /// [poll] as this doctor should see it now: the newest answer wins.
  static PollModelResponse latest(int doctorId, PollModelResponse poll) {
    final key = (doctorId, poll.id ?? 0);
    if (_hoped[key] case final hoped?) return hoped;
    final answer = _answers[key];
    if (answer == null) return poll;
    return (answer.readOrder ?? 0) >= (poll.readOrder ?? 0) ? answer : poll;
  }

  /// Shown at once; the server's answer then decides. Votes on one poll go
  /// one after the other. Throws what the server refused, with the vote
  /// taken back.
  static Future<void> vote(
    PollsApi api, {
    required int doctorId,
    required PollModelResponse poll,
    required int optionId,
    required bool voted,
  }) async {
    final key = (doctorId, poll.id!);
    _hoped[key] = withVote(latest(doctorId, poll), optionId, voted: voted);
    _waiting[key] = (_waiting[key] ?? 0) + 1;
    changes.value++;
    final sent = _send(api, key, _last[key], optionId, voted);
    _last[key] = sent.then((_) {}, onError: (_) {});
    await sent;
  }

  static Future<void> _send(
    PollsApi api,
    (int, int) key,
    Future<void>? before,
    int optionId,
    bool voted,
  ) async {
    try {
      await before;
      _answers[key] = await api.vote(key.$2, optionId, voted: voted);
    } finally {
      final left = _waiting[key]! - 1;
      if (left == 0) {
        _waiting.remove(key);
        _hoped.remove(key);
        _last.remove(key);
      } else {
        _waiting[key] = left;
      }
      changes.value++;
    }
  }

  static Future<void> addOption(
    PollsApi api, {
    required int doctorId,
    required int pollId,
    required String text,
  }) async {
    _answers[(doctorId, pollId)] = await api.addOption(pollId, text);
    changes.value++;
  }

  @visibleForTesting
  static PollModelResponse withVote(
    PollModelResponse poll,
    int optionId, {
    required bool voted,
  }) {
    final many = poll.allowMultipleChoice ?? false;
    final before = poll.options ?? const <PollOptionsModelResponse>[];
    final after = [
      for (final o in before)
        if (o.id == optionId)
          _set(o, voted)
        else if (!many && voted)
          _set(o, false)
        else
          o,
    ];
    bool any(List<PollOptionsModelResponse> options) =>
        options.any((o) => o.isVoted ?? false);
    final change = (any(after) ? 1 : 0) - (any(before) ? 1 : 0);
    return poll.copyWith(
      options: after,
      votersCount: (poll.votersCount ?? 0) + change,
    );
  }

  static PollOptionsModelResponse _set(PollOptionsModelResponse o, bool mine) {
    if ((o.isVoted ?? false) == mine) return o;
    return o.copyWith(
      isVoted: mine,
      votesCount: (o.votesCount ?? 0) + (mine ? 1 : -1),
    );
  }

  @visibleForTesting
  static void clear() {
    _answers.clear();
    _hoped.clear();
    _last.clear();
    _waiting.clear();
  }
}
