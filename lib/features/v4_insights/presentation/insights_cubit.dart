import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/network/page_reads.dart';
import '../../v4_completeness/domain/completeness.dart';
import '../data/insights_api.dart';

typedef InsightTrack = void Function(String event, Map<String, Object> props);

void _noTrack(String event, Map<String, Object> props) {}

class InsightsState {
  const InsightsState({this.byEpisode = const {}, this.footer});

  /// Open insights per episode; an episode not loaded yet is absent.
  final Map<String, List<ReviewWarning>> byEpisode;
  final String? footer;

  List<ReviewWarning> forSection(String episodeId, String sectionId) => [
    for (final i in byEpisode[episodeId] ?? const <ReviewWarning>[])
      if (i.sectionId == sectionId) i,
  ];
}

/// Insights of one patient (spec 4.11). Loads an episode once, hides a
/// rule after it is dismissed. A failed load shows nothing.
class InsightsCubit extends Cubit<InsightsState>
    with StopsReads<InsightsState> {
  InsightsCubit(
    this._api,
    this.patientId, {
    this.track = _noTrack,
    this.onDismissed,
    this.onRestored,
  }) : super(const InsightsState());

  final InsightsApi _api;
  final String patientId;
  final InsightTrack track;

  /// Told each rule the server took a dismissal of.
  final void Function(String rule)? onDismissed;

  /// Told once an alert is back, so what shows them can read them again.
  final VoidCallback? onRestored;
  final Set<String> _loading = {};
  final Set<String> _shown = {};

  Future<void> load(String episodeId, {bool force = false}) async {
    if (!force &&
        (state.byEpisode.containsKey(episodeId) ||
            _loading.contains(episodeId))) {
      return;
    }
    _loading.add(episodeId);
    try {
      final list = await reading(
        () => _api.insights(patientId, episodeId: episodeId),
      );
      if (isClosed) return;
      emit(
        InsightsState(
          byEpisode: {...state.byEpisode, episodeId: list.items},
          footer: list.footer ?? state.footer,
        ),
      );
    } catch (_) {
      // Insights never break the form.
    } finally {
      _loading.remove(episodeId);
    }
  }

  /// Read fresh, as medicines may have changed since the episode's insights
  /// were loaded. Null when there is none or it could not be read.
  Future<UnlinkedMedicinesNotice?> unlinkedMedicines(String episodeId) async {
    try {
      final list = await _api.insights(patientId, episodeId: episodeId);
      return list.unlinkedMedicines;
    } catch (_) {
      return null;
    }
  }

  /// `insight_shown`, once per rule and episode while this file is open.
  void shown(String episodeId, ReviewWarning insight) {
    final rule = insight.rule ?? insight.message;
    if (_shown.add('$episodeId|$rule')) {
      track('insight_shown', {'rule': rule});
    }
  }

  void wentToField(ReviewWarning insight) =>
      track('insight_go_to_field', {'rule': insight.rule ?? insight.message});

  /// True once the server took the dismissal.
  Future<bool> dismiss(
    String? episodeId,
    ReviewWarning insight,
    InsightDismissReason reason, {
    String? note,
  }) async {
    final rule = insight.rule;
    if (rule == null) return false;
    try {
      await _api.dismiss(
        patientId,
        rule,
        reason,
        note: note,
        episodeId: episodeId,
      );
    } catch (_) {
      return false;
    }
    track('insight_dismissed', {'rule': rule, 'reason': reason.value});
    onDismissed?.call(rule);
    if (!isClosed && episodeId != null) {
      emit(
        InsightsState(
          byEpisode: {
            ...state.byEpisode,
            episodeId: [
              for (final i in state.byEpisode[episodeId] ?? <ReviewWarning>[])
                if (i.rule != rule) i,
            ],
          },
          footer: state.footer,
        ),
      );
    }
    return true;
  }

  /// Undo of a dismissal: true once the alert is back.
  Future<bool> restore(String? episodeId, ReviewWarning insight) async {
    final rule = insight.rule;
    if (rule == null) return false;
    try {
      await _api.restore(patientId, rule, episodeId: episodeId);
    } catch (_) {
      return false;
    }
    track('insight_restored', {'rule': rule});
    onRestored?.call();
    if (episodeId != null) await load(episodeId, force: true);
    return true;
  }
}
