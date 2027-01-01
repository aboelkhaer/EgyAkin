import 'package:egy_akin/app/shared/widgets/case_status_view.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';
import 'package:egy_akin/features/v4_patients_list/presentation/patients_list_cubit.dart';
import 'package:egy_akin/features/v4_patients_list/presentation/v4_patient_details.dart';

/// eGFR colour: under 30 red, 30–59 amber, 60 and over green.
Color egfrColor(AppPalette t, num egfr) {
  if (egfr < 30) return t.danger;
  if (egfr < 60) return t.warningText;
  return t.successText;
}

/// Patients table with My / All tabs over `current_patient` and
/// `all_patients`.
class DesktopPatientsTable extends StatefulWidget {
  const DesktopPatientsTable({
    super.key,
    required this.myPatients,
    required this.allPatients,
    required this.actions,
    this.myCount,
    this.allCount,
    this.maxRows = 8,
    this.showAllTab = true,
    this.loadV4,
  });

  /// As on [DesktopPatientsList.loadV4].
  final LoadPatientsPage? loadV4;

  /// Totals from home (`doctor_patient_count`, `all_patient_count`); the
  /// lists hold only the latest few.
  final int? myCount;
  final int? allCount;

  /// False for a doctor without view-all-patients: no All tab, no total.
  final bool showAllTab;

  final List<PatientHomeDataModel> myPatients;
  final List<PatientHomeDataModel> allPatients;
  final DesktopHomeActions actions;
  final int maxRows;

  @override
  State<DesktopPatientsTable> createState() => _DesktopPatientsTableState();
}

class _DesktopPatientsTableState extends State<DesktopPatientsTable> {
  static const double _compactWidth = 840;

  /// Under this the hospital goes below the patient's name, so both keep
  /// their words.
  static const double _stackedWidth = 960;

  int _tab = 0;

  bool get _isAll => widget.showAllTab && _tab == 1;

  late List<PatientHomeDataModel> _shown = _pick();

  List<PatientHomeDataModel> _pick() =>
      (_isAll ? widget.allPatients : widget.myPatients)
          .take(widget.maxRows)
          .toList();

  @override
  void didUpdateWidget(DesktopPatientsTable old) {
    super.didUpdateWidget(old);
    if (!identical(old.myPatients, widget.myPatients) ||
        !identical(old.allPatients, widget.allPatients) ||
        old.maxRows != widget.maxRows ||
        old.showAllTab != widget.showAllTab) {
      _shown = _pick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final load = widget.loadV4 ?? defaultV4PatientsLoader();
    if (load == null) return _card(context, _shown, v4: false);
    return V4PatientDetails(
      load: load,
      patients: _shown,
      builder: (context, view) => _card(context, view.rows, v4: true),
    );
  }

  Widget _card(
    BuildContext context,
    List<PatientHomeDataModel> patients, {
    required bool v4,
  }) {
    final t = context.tokens;

    final myTotal = widget.myCount ?? widget.myPatients.length;
    final allTotal = widget.allCount ?? widget.allPatients.length;
    final total = _isAll ? allTotal : myTotal;
    String withCount(String label, int count) =>
        count > 0 ? '$label  $count' : label;

    return AppSectionCard(
      title: context.tr(AppStrings.patients),
      // "Showing 3 of 12" when home returns only the latest few.
      subtitle: total > patients.length && patients.isNotEmpty
          ? context
              .tr(AppStrings.showingOfTotal)
              .replaceAll('{shown}', '${patients.length}')
              .replaceAll('{total}', '$total')
          : null,
      actionLabel: context.tr(AppStrings.seeAllPatients),
      onAction: widget.actions.onSeeAllPatients,
      trailing: widget.showAllTab
          ? AppSegmentedTabs(
              labels: [
                withCount(context.tr(AppStrings.myPatients), myTotal),
                withCount(context.tr(AppStrings.allPatients), allTotal),
              ],
              selectedIndex: _tab,
              onChanged: (index) => setState(() {
                _tab = index;
                _shown = _pick();
              }),
            )
          : null,
      child: patients.isEmpty
          ? Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              child: AppEmptyState(
                message: context.tr(AppStrings.noPatientsToShow),
              ),
            )
          : LayoutBuilder(
              // Narrow tables drop Updated so the rest fits without
              // scrolling sideways.
              builder: (context, constraints) {
                final compact = constraints.maxWidth < _compactWidth;
                final stacked = constraints.maxWidth < _stackedWidth;
                return AppDataTable(
                  semanticLabel: context.tr(AppStrings.patients),
                  columns: [
                    AppTableColumn(
                      context.tr(AppStrings.patient),
                      flex: 3,
                      minWidth: 130,
                    ),
                    if (!stacked)
                      AppTableColumn(
                        context.tr(AppStrings.sortByHospital),
                        flex: 2,
                        minWidth: 100,
                      ),
                    AppTableColumn(context.tr(AppStrings.egfrLabel), width: 100),
                    AppTableColumn(context.tr(AppStrings.bmiUpper), width: 48),
                    AppTableColumn(
                      context.tr(AppStrings.statusLabel),
                      width: 92,
                    ),
                    if (!compact)
                      AppTableColumn(
                        context.tr(AppStrings.updatedLabel),
                        width: 112,
                      ),
                    AppTableColumn('', width: 200, alignEnd: true),
                  ],
                  onRowTap: (i) => widget.actions.onPatientTap(
                    patients[i],
                    isAllDataOpen: _isAll,
                  ),
                  rows: [
                    for (final patient in patients)
                      _row(
                        context,
                        t,
                        patient,
                        compact: compact,
                        stacked: stacked,
                        v4: v4,
                      ),
                  ],
                );
              },
            ),
    );
  }

  List<Widget> _row(
    BuildContext context,
    AppPalette t,
    PatientHomeDataModel patient, {
    required bool compact,
    required bool stacked,
    required bool v4,
  }) {
    final hospital = patient.hospital?.trim() ?? '';
    final submitted = patient.sections?.submitStatus == true;
    final outcomeDone = patient.sections?.outcomeStatus == true;
    final age = patient.age;
    final bmi = patient.bmi;
    final details = [
      if (age != null) '${context.tr(AppStrings.age)} ${age.round()}',
      if (stacked && hospital.isNotEmpty) hospital,
    ].join(' · ');
    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            desktopPatientName(patient),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.table.copyWith(
              color: t.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (details.isNotEmpty)
            Text(
              details,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(color: t.muted),
            ),
        ],
      ),
      if (!stacked)
        Text(
          hospital.isEmpty ? '—' : hospital,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      DesktopEgfrCell(
        egfr: patient.egfr,
        delta: patient.egfrDelta,
        previous: patient.egfrPrevious,
      ),
      Text(bmi == null ? '—' : bmi.toStringAsFixed(1)),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: CaseStatusPill(sections: patient.sections),
      ),
      if (!compact)
        Text(
          desktopTimeAgo(
            context,
            (patient.updatedAt?.trim().isNotEmpty ?? false)
                ? patient.updatedAt
                : patient.sectionsLastUpdatedAt,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      // Scales down rather than overflow with long translations.
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerEnd,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // Same rule as the phone card: Outcome opens once sections are
            // submitted, or to view an outcome already added.
            // On v4 it is a section of the patient file.
            Opacity(
              opacity: submitted || outcomeDone || v4 ? 1 : 0.4,
              child: AppLink(
                minHeight: 44,
                icon: v4
                    ? Icons.folder_open_rounded
                    : Icons.assignment_turned_in_outlined,
                label: context.tr(v4 ? 'Open' : AppStrings.outcome),
                onTap: v4
                    ? () => widget.actions.onPatientTap(
                          patient,
                          isAllDataOpen: _isAll,
                        )
                    : submitted || outcomeDone
                    ? () => widget.actions.onOutcomeTap(
                          patient,
                          isAllDataOpen: _isAll,
                        )
                    : null,
              ),
            ),
            const SizedBox(width: 16),
            AppLink(
              minHeight: 44,
              icon: Icons.add_comment_outlined,
              label: context.tr(AppStrings.commentLabel),
              onTap: () =>
                  widget.actions.onCommentTap(patient, isAllDataOpen: _isAll),
            ),
          ],
        ),
      ),
    ];
  }
}

/// The last eGFR and where it came from: "16 ↓ was 80".
class DesktopEgfrCell extends StatelessWidget {
  const DesktopEgfrCell({
    super.key,
    required this.egfr,
    required this.delta,
    this.previous,
  });

  final num? egfr;
  final num? delta;

  /// The first eGFR of the same case; without it the change itself shows.
  final num? previous;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final value = egfr;
    if (value == null) return const Text('—');
    final color = egfrColor(t, value);
    final change = delta ?? 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value.round().toString(),
          style: AppText.table.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (change != 0) ...[
          const SizedBox(width: 2),
          Icon(
            change > 0
                ? Icons.arrow_upward_rounded
                : Icons.arrow_downward_rounded,
            size: 13,
            color: change > 0 ? t.successText : t.danger,
          ),
          const SizedBox(width: 2),
          Flexible(
            child: Text(
              previous == null
                  ? change.abs().round().toString()
                  : context
                        .tr('was {n}')
                        .replaceAll('{n}', '${previous!.round()}'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(
                color: change > 0 ? t.successText : t.danger,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
