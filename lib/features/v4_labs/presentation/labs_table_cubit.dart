import 'package:flutter_bloc/flutter_bloc.dart';

import '../../v4_patient_api/patient_api_models.dart' show Observation;
import '../../v4_patient_api/patient_api_v4.dart';
import '../domain/lab_table.dart';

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
class LabsTableCubit extends Cubit<LabsTableState> {
  LabsTableCubit(
    this._api,
    this.patientId, {
    void Function(String event, Map<String, Object> props)? track,
  }) : _track = track ?? ((_, _) {}),
       super(const LabsTableState());

  final PatientApiV4 _api;
  final String patientId;
  final void Function(String event, Map<String, Object> props) _track;

  Future<void> load() async {
    emit(LabsTableState(table: state.table));
    try {
      final (form, obs) = await (
        _api.form(patientId),
        _api.observations(patientId),
      ).wait;
      if (isClosed) return;
      emit(
        LabsTableState(
          table: LabTable.build(form.allQuestions, obs),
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

  Future<void> delete(Observation o) async {
    await _api.deleteObservation(patientId, o.id);
    await load();
  }

  Future<String?> _add(Map<String, dynamic> body, String code) async {
    final saved = await _api.addObservation(patientId, body);
    _track('observation_added', {'code': code});
    await load();
    return saved?.warning;
  }

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
