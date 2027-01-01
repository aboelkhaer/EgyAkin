import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/network/page_reads.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/report_links_api.dart';
import '../domain/report_link.dart';

class ReportLinksState {
  const ReportLinksState({
    this.links = const [],
    this.failed = false,
    this.stopping = const {},
    this.stoppingAll = false,
  });

  /// The links that still open the report first. Empty also when this doctor
  /// may not see them or the server is older.
  final List<ReportLink> links;

  /// The list could not be read; trying again may help.
  final bool failed;

  /// Links on their way to being stopped.
  final Set<int> stopping;
  final bool stoppingAll;

  int get working => links.where((l) => l.isActive).length;
}

/// The links already made to a patient's report, and stopping one.
class ReportLinksCubit extends Cubit<ReportLinksState>
    with StopsReads<ReportLinksState> {
  ReportLinksCubit(this._api, this.patientId) : super(const ReportLinksState());

  final ReportLinksApi _api;
  final String patientId;
  int _loads = 0;

  Future<void> load() async {
    final load = ++_loads;
    try {
      final links = await reading(() => _api.links(patientId));
      if (isClosed || load != _loads) return;
      emit(ReportLinksState(links: _ordered(links), stopping: state.stopping));
    } on PatientApiException catch (e) {
      if (isClosed || load != _loads) return;
      final hidden =
          e.failure == PatientApiFailure.forbidden ||
          e.failure == PatientApiFailure.notFound;
      emit(
        ReportLinksState(
          links: hidden ? const [] : state.links,
          failed: !hidden,
          stopping: state.stopping,
        ),
      );
    }
  }

  static List<ReportLink> _ordered(List<ReportLink> links) => [
    ...links.where((l) => l.isActive),
    ...links.where((l) => !l.isActive),
  ];

  /// Throws the API error for the screen to show.
  Future<void> stop(ReportLink link) async {
    if (state.stopping.contains(link.id)) return;
    _show(state.links, {...state.stopping, link.id});
    // A list asked for before this would show the link as it was.
    _loads++;
    try {
      final stopped = await _api.stop(patientId, link.id);
      if (isClosed) return;
      _show([
        for (final l in state.links) l.id == stopped.id ? stopped : l,
      ], state.stopping);
    } on PatientApiException catch (e) {
      // It is gone, or this doctor no longer owns the patient.
      if (!isClosed &&
          (e.failure == PatientApiFailure.notFound ||
              e.failure == PatientApiFailure.forbidden)) {
        await load();
      }
      rethrow;
    } finally {
      if (!isClosed) {
        _show(state.links, {...state.stopping}..remove(link.id));
      }
    }
  }

  /// Stops every link that still opens the report. Throws the API error for
  /// the screen to show.
  Future<void> stopAll() async {
    if (state.stoppingAll) return;
    emit(
      ReportLinksState(
        links: state.links,
        stopping: state.stopping,
        stoppingAll: true,
      ),
    );
    _loads++;
    var links = state.links;
    try {
      links = _ordered(await _api.stopAll(patientId));
    } finally {
      if (!isClosed) {
        emit(ReportLinksState(links: links, stopping: state.stopping));
      }
    }
  }

  void _show(List<ReportLink> links, Set<int> stopping) => emit(
    ReportLinksState(links: links, failed: state.failed, stopping: stopping),
  );
}
