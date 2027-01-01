import 'dart:async';
import 'dart:convert';

import 'package:egy_akin/app/services/kept_drafts.dart';
import 'package:flutter/widgets.dart';

import '../domain/answer_mark.dart';
import '../domain/form_models.dart';
import 'data_tab_cubit.dart';

/// What was put back in a form: how many answers, how many were left out
/// because the stored answer changed meanwhile, and where the ones that are
/// back are (the first question of each section).
typedef PutBack = ({
  int count,
  int changed,

  /// Those left out, with what was typed.
  List<({FormQuestion question, FormAnswer? typed})> leftOut,
  List<({String episodeId, FormSection section, String questionId})> places,
});

/// Keeps the unsaved answers of [cubit] on the device and puts them back when
/// the form opens again: after a crash, a refresh, or a session that ended.
///
/// An answer comes back only over the stored answer it was typed over. When
/// someone changed that one since, theirs stays.
class DraftKeeper {
  DraftKeeper({
    required this.cubit,
    required Future<KeptDraftSlot?> slot,
    this.delay = const Duration(seconds: 1),
  }) {
    _lifecycle = AppLifecycleListener(onHide: () => unawaited(flush()));
    unawaited(_open(slot));
  }

  final DataTabCubit cubit;

  /// Waits for typing to pause.
  final Duration delay;

  /// Null when there is nothing to tell the doctor.
  final ValueNotifier<PutBack?> putBack = ValueNotifier(null);

  late final AppLifecycleListener _lifecycle;
  KeptDraftSlot? _slot;
  StreamSubscription<DataTabState>? _states;
  Timer? _timer;
  bool _closed = false;

  /// Kept answers whose form is not here yet: episode → question → entry.
  Map<String, Map<String, dynamic>> _waiting = {};
  final Map<String, Map<String, FormAnswer?>> _restored = {};
  Map<String, Map<String, FormAnswer?>>? _seen;
  String _written = _nothing;
  static const _nothing = '{}';

  Future<void> _open(Future<KeptDraftSlot?> pending) async {
    final slot = await pending;
    if (slot == null || _closed) return;
    final kept = await slot.read();
    if (_closed || cubit.isClosed) return;
    _slot = slot;
    if (kept != null) {
      _waiting = {
        for (final e in kept.entries)
          if (e.value is Map) e.key: Map<String, dynamic>.from(e.value as Map),
      };
      _written = jsonEncode(_waiting);
    }
    _states = cubit.stream.listen(_onState);
    _onState(cubit.state);
  }

  void _onState(DataTabState state) {
    if (_closed) return;
    _restore(state);
    final told = putBack.value;
    if (told != null && told.count > 0 && !cubit.hasUnsaved) {
      putBack.value = null;
    }
    if (identical(_seen, state.drafts)) return;
    _seen = state.drafts;
    _timer?.cancel();
    _timer = Timer(delay, () => unawaited(flush()));
  }

  void _restore(DataTabState state) {
    if (_waiting.isEmpty || state.episodes.isEmpty) return;
    if (state.episodes.any(
      (e) =>
          state.forms[e.id] is! EpisodeFormReady &&
          state.forms[e.id] is! EpisodeFormFailed,
    )) {
      return;
    }
    final failed = {
      for (final e in state.episodes)
        if (state.forms[e.id] is EpisodeFormFailed) e.id,
    };
    final patient = state.patientLevelEpisodeId;
    if (patient == null) return;
    final patientLevel = {
      for (final s in state.formOf(patient)!.sections)
        if (s.isPatientLevel)
          for (final q in s.allQuestions) q.id,
    };

    final waiting = _waiting;
    _waiting = {};
    final leftOut = <({FormQuestion question, FormAnswer? typed})>[];
    final back = <String, Map<String, FormAnswer?>>{};
    final seen = <String, Map<String, DateTime?>>{};
    final places =
        <String, ({String episodeId, FormSection section, String questionId})>{};
    waiting.forEach((episode, answers) {
      answers.forEach((id, entry) {
        // The patient's own answers belong to no episode.
        final target = patientLevel.contains(id) ? patient : episode;
        if (failed.contains(target)) {
          (_waiting[episode] ??= {})[id] = entry;
          return;
        }
        if (entry is! Map || state.drafts[target]?.containsKey(id) == true) {
          return;
        }
        final section = cubit.sectionWithQuestion(target, id);
        final question = section?.allQuestions
            .where((q) => q.id == id)
            .firstOrNull;
        if (section == null || question == null) return;
        final answer = FormAnswer.fromJson(entry['a']);
        final stored = answerMark(question.answer);
        if (stored == answerMark(answer)) return; // It was saved after all.
        if (section.locked ||
            !cubit.isEditable(question) ||
            stored != entry['b']) {
          leftOut.add((question: question, typed: answer));
          return;
        }
        (back[target] ??= {})[id] = answer;
        if (entry.containsKey('s')) {
          (seen[target] ??= {})[id] = DateTime.tryParse('${entry['s']}');
        }
        places['$target:${section.id}'] ??= (
          episodeId: target,
          section: section,
          questionId: id,
        );
      });
    });
    final count = back.values.fold(0, (n, answers) => n + answers.length);
    if (count + leftOut.length == 0) {
      // Forget what was already saved.
      _seen = null;
      return;
    }
    _restored.addAll(back);
    putBack.value = (
      count: count,
      changed: leftOut.length,
      leftOut: leftOut,
      places: [...places.values],
    );
    back.forEach(cubit.setAnswers);
    seen.forEach(cubit.setSeen);
    _seen = null;
  }

  /// The doctor does not want them back.
  void undoPutBack() {
    putBack.value = null;
    for (final e in _restored.entries.toList()) {
      final drafts = cubit.state.drafts[e.key] ?? const {};
      cubit.discard(e.key, [
        for (final a in e.value.entries)
          // Not what was edited again since.
          if (drafts.containsKey(a.key) && identical(drafts[a.key], a.value))
            a.key,
      ]);
    }
    _restored.clear();
  }

  void dismiss() => putBack.value = null;

  Map<String, dynamic> _snapshot() {
    final state = cubit.state;
    final answers = <String, Map<String, dynamic>>{
      for (final e in _waiting.entries) e.key: {...e.value},
    };
    if (!cubit.hasUnsaved) return answers;
    state.drafts.forEach((episode, drafts) {
      if (drafts.isEmpty) return;
      final questions = {
        for (final q
            in state.formOf(episode)?.allQuestions ?? const <FormQuestion>[])
          q.id: q,
      };
      for (final d in drafts.entries) {
        final question = questions[d.key];
        if (question == null) continue;
        (answers[episode] ??= {})[d.key] = {
          'a': d.value?.toJson(),
          'b': answerMark(question.answer),
          // Which stored answer the doctor was looking at when typing.
          if (cubit.seenOf(episode, d.key) case (:final at))
            's': at?.toUtc().toIso8601String(),
        };
      }
    });
    return answers;
  }

  /// Writes now what [delay] was holding back.
  Future<void> flush() async {
    _timer?.cancel();
    final slot = _slot;
    if (slot == null || cubit.isClosed) return;
    final answers = _snapshot();
    final text = jsonEncode(answers, toEncodable: (o) => '$o');
    if (text == _written) return;
    _written = text;
    await (answers.isEmpty ? slot.remove() : slot.write(_fitting(answers)));
  }

  /// The device keeps only so much of one form: the longest answers stay out,
  /// so that the others are kept.
  static Map<String, dynamic> _fitting(Map<String, dynamic> answers) {
    int length(Object? o) => jsonEncode(o, toEncodable: (o) => '$o').length;
    // Room for the time that is written with them.
    final over = length(answers) - (KeptDrafts.maxLength - 200);
    if (over <= 0) return answers;
    final sizes = [
      for (final e in answers.entries)
        for (final a in (e.value as Map).entries)
          (episode: e.key, id: a.key, size: length(a.value)),
    ]..sort((a, b) => b.size.compareTo(a.size));
    final out = <(String, Object?)>{};
    var freed = 0;
    for (final s in sizes) {
      if (freed >= over) break;
      out.add((s.episode, s.id));
      freed += s.size;
    }
    return {
      for (final e in answers.entries)
        e.key: {
          for (final a in (e.value as Map).entries)
            if (!out.contains((e.key, a.key))) a.key: a.value,
        },
    };
  }

  /// "Leave without saving": gone, unless the doctor stays and types on.
  void forget() {
    _timer?.cancel();
    _waiting = {};
    _written = _nothing;
    _seen = cubit.state.drafts;
    unawaited(_slot?.remove());
    _forgotten = true;
  }

  bool _forgotten = false;

  /// Before [cubit] is closed.
  void dispose() {
    if (_closed) return;
    if (!_forgotten || !identical(_seen, cubit.state.drafts)) {
      unawaited(flush());
    }
    _closed = true;
    _timer?.cancel();
    unawaited(_states?.cancel());
    _lifecycle.dispose();
    putBack.dispose();
  }
}
