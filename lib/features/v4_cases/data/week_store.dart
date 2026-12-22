import 'package:flutter/foundation.dart';

import '../../v4_patient_api/patient_api_exception.dart';
import 'case_models.dart';
import 'cases_api.dart';

/// Votes cast on this device since the app started. The same poll can be on
/// screen in the feed, in its post and among the past cases; they all read
/// the vote here, on top of the counts each of them loaded.
abstract final class WeekVotes {
  static final ValueNotifier<int> changes = ValueNotifier(0);
  static final Map<(int, int), int?> _mine = {};
  static final Set<(int, int)> _sending = {};

  static bool isSending(int doctorId, int pollId) =>
      _sending.contains((doctorId, pollId));

  /// [options] as they are after this doctor's last vote.
  static List<WeekOption> apply(
    int doctorId,
    int pollId,
    List<WeekOption> options,
  ) {
    final poll = (doctorId, pollId);
    if (!_mine.containsKey(poll)) return options;
    final mine = _mine[poll];
    return [
      for (final o in options)
        WeekOption(
          id: o.id,
          text: o.text,
          votes: o.votes - (o.isMine ? 1 : 0) + (o.id == mine ? 1 : 0),
          isMine: o.id == mine,
        ),
    ];
  }

  /// Votes for [optionId], or takes the vote back when it is [current].
  /// Shown at once and undone when the server refuses, which throws.
  static Future<void> vote(
    CasesApi api, {
    required int doctorId,
    required int pollId,
    required int optionId,
    required int? current,
  }) async {
    final poll = (doctorId, pollId);
    if (!_sending.add(poll)) return;
    _set(poll, optionId == current ? null : optionId);
    try {
      final voted = await api.vote(pollId, optionId);
      _mine[poll] = voted ? optionId : null;
    } catch (_) {
      _mine[poll] = current;
      rethrow;
    } finally {
      _sending.remove(poll);
      changes.value++;
    }
  }

  static void _set((int, int) poll, int? option) {
    _mine[poll] = option;
    changes.value++;
  }

  @visibleForTesting
  static void clear() {
    _mine.clear();
    _sending.clear();
  }
}

/// What the community shows about the case of the week, and whether the
/// server has it at all.
class WeekCaseNews {
  const WeekCaseNews({this.current, this.hasPast = false, this.waiting});

  final WeekCase? current;
  final bool hasPast;

  /// A case of mine that waits for my answer.
  final WeekRequest? waiting;

  bool get isEmpty => current == null && !hasPast && waiting == null;

  /// Null while it is switched off or can't be read: the community then
  /// looks as it did before.
  static Future<WeekCaseNews?> load(CasesApi api) async {
    try {
      final current = await api.weekCase();
      final (past, requests) = await (
        _optional(() => api.pastCases(1), const WeekCasePage()),
        _optional(api.requests, const <WeekRequest>[]),
      ).wait;
      return WeekCaseNews(
        current: current,
        hasPast: past.items.isNotEmpty,
        waiting: requests.where((r) => r.canAgree).firstOrNull,
      );
    } on PatientApiException {
      return null;
    }
  }

  static Future<T> _optional<T>(Future<T> Function() read, T none) async {
    try {
      return await read();
    } on PatientApiException {
      return none;
    }
  }

  /// Asks every open community page to read it again.
  static final ValueNotifier<int> refreshes = ValueNotifier(0);
  static void refresh() => refreshes.value++;
}

/// Requests answered since the app started: a post loaded before still says
/// that it waits for the doctor.
abstract final class AnsweredRequests {
  static final ValueNotifier<Set<int>> ids = ValueNotifier(const {});

  static void add(int id) => ids.value = {...ids.value, id};
}
