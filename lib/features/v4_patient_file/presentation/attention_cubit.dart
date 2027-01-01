import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/network/page_reads.dart';
import '../../v4_completeness/domain/completeness.dart';
import '../domain/patient_attention.dart';
import '../domain/patient_overview.dart';

class AttentionState {
  const AttentionState({this.data, this.loading = false, this.failed = false});

  /// Null until the first answer.
  final PatientAttention? data;
  final bool loading;

  /// The last read failed, wholly or for one episode. The card says so and
  /// never shows "nothing to check" instead.
  final bool failed;
}

/// Reads the review of every open episode for the overview's attention card.
class AttentionCubit extends Cubit<AttentionState>
    with StopsReads<AttentionState> {
  AttentionCubit(this._review, {this.openQuestions})
    : super(const AttentionState(loading: true));

  /// `GET v4/patients/{id}/review`, null for a file without an episode.
  final Future<CompletenessReport> Function(String? episodeId) _review;

  /// The questions one submitted episode still takes: the others are not
  /// listed as missing, since nothing can be added there. Null lists all.
  final Future<Set<String>> Function(String episodeId)? openQuestions;

  PatientOverview? _overview;
  int _turn = 0;

  /// The main episode first, then the other open ones.
  static List<String?> episodesOf(PatientOverview o) =>
      {o.mainEpisode?.id, for (final e in o.readingEpisodes) e.id}.toList();

  Future<CompletenessReport> _read(PatientOverview o, String? id) async {
    final report = await reading(() => _review(id));
    final openOf = openQuestions;
    final closed = o.episodes.any((e) => e.id == id && !e.isOpen);
    if (id == null || openOf == null || !closed || report.missingCount == 0) {
      return report;
    }
    try {
      return report.onlyOpen(await reading(() => openOf(id)));
    } catch (_) {
      // The case is closed: rather nothing to add than a locked answer.
      return report.onlyOpen(const {});
    }
  }

  Future<void> load(PatientOverview overview) async {
    _overview = overview;
    final turn = ++_turn;
    emit(AttentionState(data: state.data, loading: true));
    var failed = false;
    final reports = await Future.wait([
      for (final id in episodesOf(overview))
        () async {
          try {
            return (episodeId: id, report: await _read(overview, id));
          } catch (_) {
            failed = true;
            return null;
          }
        }(),
    ]);
    // A newer read is on its way: its answer is the one to show.
    if (isClosed || turn != _turn) return;
    // Without the main episode there is nothing right to show as missing.
    emit(
      AttentionState(
        data: reports.first == null
            ? state.data
            : PatientAttention.fromReports(reports.nonNulls.toList()),
        failed: failed,
      ),
    );
  }

  Future<void> reload() async {
    final o = _overview;
    if (o != null) await load(o);
  }

  void dismissed(String rule) {
    final data = state.data;
    if (isClosed || data == null) return;
    emit(
      AttentionState(
        data: data.without(rule),
        loading: state.loading,
        failed: state.failed,
      ),
    );
  }
}
