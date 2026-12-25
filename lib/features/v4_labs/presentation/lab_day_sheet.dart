import '../../../exports.dart';
import '../domain/lab_table.dart';
import 'day_readings_sheet.dart';
import 'labs_table_cubit.dart';

/// A day's labs on one page: the usual kidney labs and the labs this patient
/// already has, with the others one press away.
Future<bool?> showLabDaySheet(
  BuildContext context, {
  required LabsTableCubit cubit,
  List<({String id, String name})> episodes = const [],
  String? patientName,
}) {
  final table = cubit.state.table;
  final known = {for (final r in table.rowsWithReadings) r.key};
  final labs = [
    for (final r in table.rows)
      if (!r.extra && !r.computed && r.isNumber) r,
  ];
  bool usual(LabRow r) =>
      !r.isVital && (r.labRank != null || known.contains(r.key));
  return showDayReadingsSheet(
    context,
    title: context.tr("Add a day's labs"),
    patientName: patientName,
    labs: [...labs.where(usual)],
    more: [...labs.where((r) => !usual(r))],
    episodes: episodes,
    save: cubit.addDay,
  );
}
