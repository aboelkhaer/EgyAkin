import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../v4_form/domain/form_models.dart' show PatientForm;
import '../../v4_patient_api/patient_api_models.dart' show Observation;
import '../../v4_patient_api/patient_api_v4.dart';
import '../domain/lab_table.dart';
import '../domain/readings_api.dart';

class LabsTableState {
  const LabsTableState({
    this.table = const LabTable(),
    this.loading = true,
    this.failed = false,
  });

  final LabTable table;
  final bool loading;
  final bool failed;
}

/// The lab × date table of one patient (spec 2.8).
class LabsTableCubit extends Cubit<LabsTableState> implements ReadingsApi {
  LabsTableCubit(
    this._api,
    this.patientId, {
    this.episodeIds = const [],
    this.onChanged,
    void Function(String event, Map<String, Object> props)? track,
  }) : _track = track ?? ((_, _) {}),
       super(const LabsTableState());

  final PatientApiV4 _api;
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

  Future<void> load() async {
    emit(LabsTableState(table: state.table));
    try {
      final (forms, obs) = await (_forms(), _api.observations(patientId)).wait;
      if (isClosed) return;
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
            forms.expand((f) => f.allQuestions),
            obs,
            episodesOf: episodesOf,
          ),
          loading: false,
        ),
      );
    } catch (_) {
      if (!isClosed) {
        emit(LabsTableState(table: state.table, loading: false, failed: true));
      }
    }
  }

  /// Saves a reading in the unit the doctor chose; the server converts it
  /// to the main unit (G23). Returns the save warning, if any. Throws the
  /// API error for the sheet. [episodeId] is sent only when the doctor had
  /// more than one open episode to choose from; else the server decides.
  Future<String?> addReading({
    required LabRow row,
    required String value,
    required DateTime date,
    String? unit,
    String? episodeId,
  }) => _add({
    'episode_id': ?episodeId,
    'question_id': row.questionId,
    'value': value.trim(),
    'unit': ?unit,
    'observed_at': _day(date),
    if (row.extra) ...{'typed_name': row.name, 'typed_unit': ?row.unit},
  }, row.code ?? (row.extra ? 'additional_lab' : row.questionId ?? ''));

  /// A lab not in the list (G22). The server files it on its extra-lab
  /// question, pending until an admin maps it (P2-L13); the question id is
  /// sent only when the form has it.
  Future<String?> addExtraLab({
    required String name,
    required String unit,
    required String value,
    required DateTime date,
    String? episodeId,
  }) {
    return _add({
      'episode_id': ?episodeId,
      'question_id': ?state.table.extraQuestionId,
      'value': value.trim(),
      'typed_name': name.trim(),
      if (unit.trim().isNotEmpty) 'typed_unit': unit.trim(),
      'observed_at': _day(date),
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

  Future<String?> _add(Map<String, dynamic> body, String code) async {
    final saved = await _api.addObservation(patientId, body);
    _track('observation_added', {'code': code});
    onChanged?.call();
    await load();
    return saved?.warning;
  }

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
