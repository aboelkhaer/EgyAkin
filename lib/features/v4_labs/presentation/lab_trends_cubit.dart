import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/network/page_reads.dart';
import '../../v4_form/domain/patient_calculations.dart';
import '../data/lab_trends_api.dart';
import '../domain/lab_trends.dart';

class LabTrendsState {
  const LabTrendsState({
    this.loading = true,
    this.failed = false,
    this.labs = const [],
    this.outOfRange = const [],
    this.calculations = const [],
    this.selected,
    this.range = LabRange.year,
    this.series,
    this.seriesLoading = false,
    this.seriesFailed = false,
  });

  final bool loading;
  final bool failed;
  final List<LabIndexItem> labs;
  final List<OutOfRangeLab> outOfRange;
  final List<PatientCalculation> calculations;
  final String? selected;
  final LabRange range;
  final LabSeries? series;
  final bool seriesLoading;
  final bool seriesFailed;

  /// Labs that can draw a line (2+ dated readings), for the "More…" list.
  List<LabIndexItem> get chartable => [
    for (final l in labs)
      if (l.count >= 2) l,
  ];

  LabTrendsState copyWith({
    bool? loading,
    bool? failed,
    List<LabIndexItem>? labs,
    List<OutOfRangeLab>? outOfRange,
    List<PatientCalculation>? calculations,
    String? selected,
    LabRange? range,
    LabSeries? series,
    bool clearSeries = false,
    bool? seriesLoading,
    bool? seriesFailed,
  }) => LabTrendsState(
    loading: loading ?? this.loading,
    failed: failed ?? this.failed,
    labs: labs ?? this.labs,
    outOfRange: outOfRange ?? this.outOfRange,
    calculations: calculations ?? this.calculations,
    selected: selected ?? this.selected,
    range: range ?? this.range,
    series: clearSeries ? null : series ?? this.series,
    seriesLoading: seriesLoading ?? this.seriesLoading,
    seriesFailed: seriesFailed ?? this.seriesFailed,
  );
}

/// Labs & trends tab (spec 4.10): chips, out-of-range strip, one series
/// at a time in 7 days, 30 days, 1 year or All, and the calculated values.
class LabTrendsCubit extends Cubit<LabTrendsState>
    with StopsReads<LabTrendsState> {
  LabTrendsCubit(
    this._api,
    this.patientId, {
    void Function(String event, Map<String, Object> props)? track,
  }) : _track = track ?? ((_, _) {}),
       super(const LabTrendsState());

  final LabTrendsApi _api;
  final String patientId;
  final void Function(String event, Map<String, Object> props) _track;
  int _seriesCall = 0;

  Future<T> _soft<T>(Future<T> call, T fallback) =>
      call.catchError((Object _) => fallback);

  Future<void> load() async {
    emit(state.copyWith(loading: true, failed: false));
    try {
      final (labs, out, calcs) = await (
        reading(() => _api.labs(patientId)),
        _soft(
          reading(() => _api.outOfRange(patientId)),
          const <OutOfRangeLab>[],
        ),
        _soft(
          reading(() => _api.calculations(patientId)),
          const <PatientCalculation>[],
        ),
      ).wait;
      if (isClosed) return;
      final keep =
          state.selected != null && labs.any((l) => l.code == state.selected);
      final first =
          labs.where((l) => l.count > 0).firstOrNull ?? labs.firstOrNull;
      final selected = keep ? state.selected : first?.code;
      emit(
        LabTrendsState(
          loading: false,
          labs: labs,
          outOfRange: out,
          calculations: calcs,
          selected: selected,
          range: state.range,
          series: keep ? state.series : null,
        ),
      );
      if (selected != null) await _loadSeries();
    } catch (_) {
      if (!isClosed) emit(state.copyWith(loading: false, failed: true));
    }
  }

  Future<void> select(String code) async {
    if (code == state.selected && state.series != null) return;
    _track('lab_trend_opened', {'code': code});
    emit(state.copyWith(selected: code, clearSeries: true));
    await _loadSeries();
  }

  Future<void> setRange(LabRange range) async {
    if (range == state.range) return;
    emit(state.copyWith(range: range));
    await _loadSeries();
  }

  Future<void> retrySeries() => _loadSeries();

  Future<void> _loadSeries() async {
    final code = state.selected;
    if (code == null) return;
    final call = ++_seriesCall;
    emit(state.copyWith(seriesLoading: true, seriesFailed: false));
    try {
      final range = state.range;
      final days = range.days;
      final all = await reading(() => _api.series(patientId, code, range));
      if (isClosed || call != _seriesCall) return;
      final now = DateTime.now();
      final series = days == null
          ? all
          : all.since(DateTime(now.year, now.month, now.day - days));
      emit(state.copyWith(series: series, seriesLoading: false));
    } catch (_) {
      if (isClosed || call != _seriesCall) return;
      emit(state.copyWith(seriesLoading: false, seriesFailed: true));
    }
  }
}
