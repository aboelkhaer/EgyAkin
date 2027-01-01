import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/network/page_reads.dart';
import '../../v4_form/domain/form_models.dart' show FormQuestion, PatientForm;
import '../../v4_form/domain/reading_moment.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../../v4_patient_api/patient_api_models.dart' show Observation;
import '../../v4_patient_api/patient_api_v4.dart';
import '../domain/lab_table.dart';
import '../domain/lab_trends.dart' show LabSeries;
import '../domain/readings_api.dart';

class LabsTableState {
  const LabsTableState({
    this.table = const LabTable(),
    this.loading = true,
    this.failed = false,
    this.offline = false,
  });

  /// It failed because there is no connection.
  final bool offline;

  final LabTable table;
  final bool loading;
  final bool failed;
}

/// The lab × date table of one patient (spec 2.8).
class LabsTableCubit extends Cubit<LabsTableState>
    with StopsReads<LabsTableState>
    implements ReadingsApi {
  LabsTableCubit(
    this._api,
    this.patientId, {
    this.episodeIds = const [],
    this.onChanged,
    Future<LabSeries> Function()? egfr,
    void Function(String event, Map<String, Object> props)? track,
  }) : _egfr = egfr,
       _track = track ?? ((_, _) {}),
       super(const LabsTableState());

  final PatientApiV4 _api;

  /// The eGFR of every creatinine, for its row under it; null leaves it out.
  final Future<LabSeries> Function()? _egfr;
  final String patientId;

  /// The open episodes: the labs of every one's form are listed. With one or
  /// none the server picks the form.
  final List<String> episodeIds;
  final void Function(String event, Map<String, Object> props) _track;

  /// After a reading was added, corrected or deleted.
  final void Function()? onChanged;

  Future<List<PatientForm>> _forms() => Future.wait([
    if (episodeIds.length < 2)
      _api.form(patientId)
    else
      for (final id in episodeIds) _api.form(patientId, episodeId: id),
  ]);

  /// The table is read in turns: an answer that comes after a newer question
  /// is out of date and is not shown.
  int _turn = 0;

  Future<void> load() async {
    final turn = ++_turn;
    emit(LabsTableState(table: state.table));
    try {
      final (forms, obs, egfr) = await (
        reading(_forms),
        reading(() => _api.observations(patientId)),
        _egfrOrNone(),
      ).wait;
      if (isClosed || turn != _turn) return;
      final questions = [...forms.expand((f) => f.allQuestions)];
      final closed = await _closedQuestions(
        LabTable.withoutRow(questions, obs),
      );
      if (isClosed || turn != _turn) return;
      final episodesOf = <String, Set<String>>{};
      if (episodeIds.length > 1) {
        for (final (i, form) in forms.indexed) {
          for (final q in form.allQuestions) {
            (episodesOf[q.id] ??= {}).add(episodeIds[i]);
          }
        }
      }
      emit(
        LabsTableState(
          table: LabTable.build(
            questions,
            obs,
            episodesOf: episodesOf,
            closedQuestions: closed,
            egfr: egfr,
          ),
          loading: false,
        ),
      );
    } catch (e) {
      final causes = e is ParallelWaitError
          ? switch (e.errors) {
              (final a, final b, _) => [a, b],
              _ => const <Object?>[],
            }
          : [e];
      final offline = causes.any((x) {
        final cause = x is AsyncError ? x.error : x;
        return cause is PatientApiException &&
            cause.failure == PatientApiFailure.offline;
      });
      if (!isClosed && turn == _turn) {
        emit(
          LabsTableState(
            table: state.table,
            loading: false,
            failed: true,
            offline: offline,
          ),
        );
      }
    }
  }

  /// The names and units of labs that only a closed registry asked for, from
  /// the forms [readings] were saved in. What can't be read is left out.
  Future<List<FormQuestion>> _closedQuestions(
    List<Observation> readings,
  ) async {
    final ids = {
      for (final o in readings)
        if (!episodeIds.contains(o.episodeId)) ?o.episodeId,
    };
    final forms = await Future.wait([
      for (final id in ids)
        () async {
          try {
            return await reading(
              () => _api.form(patientId, episodeId: id),
            );
          } catch (_) {
            return null;
          }
        }(),
    ]);
    return [for (final f in forms) ...?f?.allQuestions];
  }

  /// The table stands without the eGFR when it can't be read.
  Future<LabSeries?> _egfrOrNone() async {
    try {
      final egfr = _egfr;
      return egfr == null ? null : await reading(egfr);
    } catch (_) {
      return null;
    }
  }

  /// Saves a reading in the unit the doctor chose; the server converts it
  /// to the main unit (G23). Returns the save warning, if any. Throws the
  /// API error for the sheet. [episodeId] is sent only when the doctor had
  /// more than one open episode to choose from; else the server decides.
  Future<String?> addReading({
    required LabRow row,
    required String value,
    required ReadingMoment at,
    String? unit,
    String? episodeId,
  }) => _add({
    'episode_id': ?episodeId,
    'question_id': row.questionId,
    'value': value.trim(),
    'unit': ?unit,
    'observed_at': at.stamp,
    if (row.extra) ...{'typed_name': row.name, 'typed_unit': ?row.unit},
  }, row.code ?? (row.extra ? 'additional_lab' : row.questionId ?? ''));

  /// A lab not in the list (G22). The server files it on its extra-lab
  /// question, pending until an admin maps it (P2-L13); the question id is
  /// sent only when the form has it.
  Future<String?> addExtraLab({
    required String name,
    required String unit,
    required String value,
    required ReadingMoment at,
    String? episodeId,
  }) {
    return _add({
      'episode_id': ?episodeId,
      'question_id': ?state.table.extraQuestionId,
      'value': value.trim(),
      'typed_name': name.trim(),
      if (unit.trim().isNotEmpty) 'typed_unit': unit.trim(),
      'observed_at': at.stamp,
    }, 'additional_lab');
  }

  @override
  Future<List<Observation>> readings(String questionId) =>
      _api.observations(patientId, questionId: questionId);

  @override
  Future<String?> update(String id, Map<String, dynamic> changes) async =>
      (await _api.updateObservation(patientId, id, changes))?.warning;

  @override
  Future<void> delete(String id) => _api.deleteObservation(patientId, id);

  /// A reading was corrected or deleted: the table and what is around it
  /// read again.
  void readingsChanged() {
    onChanged?.call();
    if (!isClosed) unawaited(load());
  }

  /// The readings of one day, saved together or not at all.
  Future<List<Observation>> addDay(Map<String, dynamic> body) async {
    final saved = await _api.addDayObservations(patientId, body);
    _track('observation_day_added', {'count': saved.length});
    onChanged?.call();
    if (!isClosed) unawaited(load());
    return saved;
  }

  Future<String?> _add(Map<String, dynamic> body, String code) async {
    final saved = await _api.addObservation(patientId, body);
    _track('observation_added', {'code': code});
    onChanged?.call();
    if (!isClosed) unawaited(load());
    return saved?.warning;
  }
}
