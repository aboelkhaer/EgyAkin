import 'dart:async';
import 'dart:convert';

import 'package:egy_akin/app/services/kept_drafts.dart';
import 'package:egy_akin/app/utilities/text_fingerprint.dart';
import 'package:flutter/widgets.dart';

import '../domain/form_models.dart';
import 'data_tab_cubit.dart';

/// What was put back in a form: how many answers, and how many were left out
/// because the stored answer changed meanwhile.
typedef PutBack = ({int count, int changed});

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
    var changed = 0;
    final back = <String, Map<String, FormAnswer?>>{};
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
        final stored = _mark(question.answer);
        if (stored == _mark(answer)) return; // It was saved after all.
        if (section.locked ||
            !cubit.isEditable(question) ||
            stored != entry['b']) {
          changed++;
          return;
        }
        (back[target] ??= {})[id] = answer;
      });
    });
    final count = back.values.fold(0, (n, answers) => n + answers.length);
    if (count + changed == 0) {
      // Forget what was already saved.
      _seen = null;
      return;
    }
    _restored.addAll(back);
    putBack.value = (count: count, changed: changed);
    back.forEach(cubit.setAnswers);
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
          'b': _mark(question.answer),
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
    await (answers.isEmpty ? slot.remove() : slot.write(answers));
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

  /// Tells whether two answers say the same, whatever form the server gives
  /// them back in (5 or "5").
  static String _mark(FormAnswer? a) {
    Object? plain(Object? v) => switch (v) {
      null => null,
      final Map m => {
        // A reading; the rest of it is the server's own.
        for (final k in const ['timestamp', 'value'])
          if (m[k] != null) k: '${m[k]}',
      },
      final List l => [for (final x in l) plain(x)],
      _ => '$v',
    };
    if (a == null || (!a.hasValue && !a.isPickedState)) return '';
    return textFingerprint(
      jsonEncode([
        a.isPickedState ? null : plain(a.value),
        a.isPickedState ? null : a.other,
        a.state,
        a.isCarriedUnconfirmed,
      ]),
    );
  }
}
