import 'package:egy_akin/features/v4_home/find_by_id_button.dart';
import 'package:egy_akin/app/shared/widgets/case_status_view.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_patients_table.dart';
import 'package:egy_akin/features/v4_patients_list/presentation/patients_list_cubit.dart';
import 'package:egy_akin/features/v4_patients_list/presentation/v4_patient_details.dart';

/// Which list the desktop patients page shows.
enum DesktopPatientScope { my, all, marked }

/// An active filter shown as a removable chip above the table.
class DesktopFilterChipData {
  const DesktopFilterChipData({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;
}

/// Row callbacks of the desktop patients table.
class DesktopPatientRowActions {
  const DesktopPatientRowActions({
    required this.onOpen,
    required this.onOutcome,
    required this.onComment,
    required this.onDoctor,
    this.onResume,
  });

  /// Opens the patient page.
  final ValueChanged<PatientHomeDataModel> onOpen;

  /// "Resume" of a draft: goes on at the next unfinished section. Without it
  /// the patient page opens.
  final ValueChanged<PatientHomeDataModel>? onResume;
  final ValueChanged<PatientHomeDataModel> onOutcome;
  final ValueChanged<PatientHomeDataModel> onComment;
  final ValueChanged<PatientHomeDataModel> onDoctor;
}

/// The desktop patients page: header with Export and New patient, then one
/// card with the My / All / Marked switch, search, filter and sort, the
/// active filter chips, the table and the Load more footer.
///
/// It only lays out what the patients tab already loaded; every control
/// calls back into the tab.
class DesktopPatientsList extends StatelessWidget {
  const DesktopPatientsList({
    super.key,
    required this.scope,
    required this.scopes,
    required this.counts,
    required this.onScope,
    this.onSearch,
    required this.patients,
    required this.rowActions,
    required this.isLoading,
    required this.totalCount,
    this.onNewPatient,
    this.onExport,
    this.isExporting = false,
    this.onFilter,
    this.isFilterLoading = false,
    this.activeFilterCount = 0,
    this.sortLabel,
    this.onSort,
    this.filterChips = const [],
    this.onResetFilters,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.onLoadMore,
    this.emptyMessage,
    this.nothingYet,
    this.title,
    this.breadcrumbs = const [],
    this.extraActions = const [],
    this.loadV4,
    this.searchWithin = const {},
  });

  /// The filters and the sort of the list, sent with a search too: the
  /// search looks inside the filtered patients, not past them.
  final Map<String, Object?> searchWithin;

  /// Reads `GET v4/patients`; null takes the app's own when the v4 patient
  /// file is on, else the table stays the v3 one.
  final LoadPatientsPage? loadV4;

  /// In place of [emptyMessage] when the list has nothing yet. The page has
  /// no search, filter or sort then: there is nothing to look through.
  final Widget? nothingYet;

  /// Page title; null shows "Patients".
  final String? title;

  /// Shown above the title, for pages pushed from elsewhere.
  final List<AppBreadcrumb> breadcrumbs;

  /// Header buttons before Export and New patient.
  final List<Widget> extraActions;

  final DesktopPatientScope scope;

  /// Tabs the doctor can see (All needs its permission).
  final List<DesktopPatientScope> scopes;
  final Map<DesktopPatientScope, int> counts;
  final ValueChanged<DesktopPatientScope> onScope;

  /// Opens the patient search page; null hides the search box.
  final VoidCallback? onSearch;
  final VoidCallback? onNewPatient;

  /// Null hides Export (no permission, or nothing to export).
  final VoidCallback? onExport;
  final bool isExporting;

  /// Null hides Filter (Marked has no filters).
  final VoidCallback? onFilter;
  final bool isFilterLoading;
  final int activeFilterCount;

  /// Current sort, shown on the Sort button. Null with [onSort] null hides
  /// Sort. The callback gets the button's context to anchor the menu.
  final String? sortLabel;
  final ValueChanged<BuildContext>? onSort;
  final List<DesktopFilterChipData> filterChips;
  final VoidCallback? onResetFilters;

  final List<PatientHomeDataModel> patients;
  final DesktopPatientRowActions rowActions;
  final bool isLoading;

  /// Total for "Showing x of y"; null shows only the loaded count.
  final int? totalCount;
  final bool hasMore;
  final bool isLoadingMore;
  final VoidCallback? onLoadMore;
  final String? emptyMessage;

  String _subtitle(BuildContext context) => switch (scope) {
    DesktopPatientScope.my => context.tr(AppStrings.patientsYouAdded),
    DesktopPatientScope.all => context.tr(AppStrings.allPatientsInNetwork),
    DesktopPatientScope.marked => context.tr(AppStrings.patientsYouMarked),
  };

  String _scopeLabel(BuildContext context, DesktopPatientScope s) {
    final label = switch (s) {
      DesktopPatientScope.my => context.tr(AppStrings.myPatients),
      DesktopPatientScope.all => context.tr(AppStrings.allPatients),
      DesktopPatientScope.marked => context.tr(AppStrings.marked),
    };
    final count = counts[s];
    return count == null ? label : '$label · $count';
  }

  @override
  Widget build(BuildContext context) {
    final load = loadV4 ?? defaultV4PatientsLoader();
    if (load == null) return _page(context, null);
    return V4PatientDetails(
      load: load,
      patients: patients,
      searchFilters: {
        ...switch (scope) {
          DesktopPatientScope.my => const {'scope': 'mine'},
          DesktopPatientScope.all => const {'scope': 'all'},
          DesktopPatientScope.marked => const {'marked': 1},
        },
        ...searchWithin,
      },
      builder: _page,
    );
  }

  Widget _page(BuildContext context, V4PatientDetailsView? v4) {
    final t = context.tokens;
    return ColoredBox(
      color: t.page,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xxl,
          AppSpace.xl,
          AppSpace.xxl,
          40,
        ),
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ContentWidth.dashboard),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppPageHeader(
                  title: title ?? context.tr(AppStrings.patients),
                  overline: _subtitle(context),
                  breadcrumbs: breadcrumbs,
                  actions: [
                    ...extraActions,
                    if (onExport != null)
                      AppButton.secondary(
                        label: context.tr(AppStrings.exportFiltered),
                        icon: Icons.download_rounded,
                        isLoading: isExporting,
                        onPressed: onExport,
                      ),
                    if (onNewPatient != null)
                      AppButton(
                        label: context.tr(AppStrings.newPatient),
                        icon: Icons.add_rounded,
                        onPressed: onNewPatient,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpace.lg),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_hasToolbar) _toolbar(context, v4),
                      if (filterChips.isNotEmpty) _chips(context),
                      _body(context, v4),
                      _footer(context, v4),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool get _hasToolbar =>
      scopes.length > 1 || onSearch != null || onFilter != null || onSort != null;

  Widget _toolbar(BuildContext context, V4PatientDetailsView? v4) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Wrap(
        spacing: AppSpace.md,
        runSpacing: AppSpace.md,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (scopes.length > 1)
            // Long translations shrink rather than overflow.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: AppSegmentedTabs(
                labels: [for (final s in scopes) _scopeLabel(context, s)],
                selectedIndex: scopes
                    .indexOf(scope)
                    .clamp(0, scopes.length - 1),
                onChanged: (i) => onScope(scopes[i]),
              ),
            ),
          if (onSearch != null)
            SizedBox(
              width: 360,
              child: v4 != null
                  ? V4PatientsSearchField(view: v4)
                  : _SearchBox(
                      label: context.tr(AppStrings.searchPatients),
                      onTap: onSearch!,
                    ),
            ),
          if (onFilter != null)
            _ToolbarButton(
              icon: Icons.tune_rounded,
              label: context.tr(AppStrings.filter),
              badge: activeFilterCount,
              isLoading: isFilterLoading,
              onTap: isFilterLoading ? null : onFilter,
            ),
          if (onSort != null)
            Builder(
              builder: (buttonContext) => _ToolbarButton(
                icon: Icons.sort_rounded,
                label: sortLabel == null || sortLabel!.isEmpty
                    ? context.tr(AppStrings.sort)
                    : '${context.tr(AppStrings.sort)}: $sortLabel',
                trailing: Icon(
                  Icons.expand_more_rounded,
                  size: 18,
                  color: t.muted,
                ),
                onTap: isFilterLoading ? null : () => onSort!(buttonContext),
              ),
            ),
        ],
      ),
    );
  }

  Widget _chips(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
      child: Wrap(
        spacing: AppSpace.sm,
        runSpacing: AppSpace.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            context.tr(AppStrings.filteredBy),
            style: AppText.secondary.copyWith(color: t.muted),
          ),
          for (final chip in filterChips) _FilterChip(data: chip),
          if (onResetFilters != null)
            AppLink(
              label: context.tr(AppStrings.reset),
              icon: Icons.filter_alt_off_outlined,
              onTap: onResetFilters,
            ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, V4PatientDetailsView? v4) {
    final t = context.tokens;
    final searching = v4?.searching == true;
    final patients = v4?.rows ?? this.patients;
    final isLoading = searching ? v4!.loading : this.isLoading;
    if (patients.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: t.divider)),
        ),
        padding: const EdgeInsets.all(18),
        child: isLoading
            ? const _LoadingRows()
            : nothingYet != null && !searching
            ? nothingYet!
            : AppEmptyState(
                message: searching
                    ? context.tr('No patients match this search')
                    : emptyMessage ?? context.tr(AppStrings.noPatientsToShow),
                action: searching && FindByIdButton.isFor(v4!.controller.text)
                    ? FindByIdButton(text: v4.controller.text)
                    : null,
              ),
      );
    }
    return Stack(
      children: [
        LayoutBuilder(
          builder: (context, constraints) =>
              _table(context, v4, patients, constraints.maxWidth),
        ),
        // Sorting or re-filtering keeps the old rows under a thin bar.
        if (isLoading)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(minHeight: 2),
          ),
      ],
    );
  }

  /// The narrowest table with every column, and without the doctor, the
  /// hospital and the last update, which leave in that order.
  static const double _withDoctorFrom = 1130;
  static const double _withHospitalFrom = 990;
  static const double _withUpdatedFrom = 840;

  Widget _table(
    BuildContext context,
    V4PatientDetailsView? v4,
    List<PatientHomeDataModel> patients,
    double width,
  ) {
    // The doctor's own list has one doctor: them.
    final doctor = scope != DesktopPatientScope.my && width >= _withDoctorFrom;
    final hospital = width >= _withHospitalFrom;
    final updated = width >= _withUpdatedFrom;
    return AppDataTable(
      semanticLabel: context.tr(AppStrings.patients),
      columns: [
        AppTableColumn(context.tr(AppStrings.patient), flex: 20, minWidth: 190),
        if (hospital)
          AppTableColumn(
            context.tr(AppStrings.sortByHospital),
            flex: 15,
            minWidth: 140,
          ),
        if (doctor)
          AppTableColumn(
            context.tr(AppStrings.doctorLabel),
            flex: 12,
            minWidth: 130,
          ),
        AppTableColumn(context.tr(AppStrings.egfrLabel), width: 104),
        AppTableColumn(
          v4 == null
              ? context.tr(AppStrings.sections)
              : context.tr('Completeness'),
          width: 112,
        ),
        AppTableColumn(context.tr(AppStrings.statusLabel), width: 96),
        if (updated)
          AppTableColumn(context.tr(AppStrings.updatedLabel), width: 112),
        AppTableColumn(
          context.tr(AppStrings.actionsLabel),
          width: 210,
          alignEnd: true,
        ),
      ],
      onRowTap: (i) => rowActions.onOpen(patients[i]),
      rows: [
        for (final p in patients)
          _row(
            context,
            p,
            v4,
            showHospital: hospital,
            showDoctor: doctor,
            showUpdated: updated,
          ),
      ],
    );
  }

  List<Widget> _row(
    BuildContext context,
    PatientHomeDataModel patient,
    V4PatientDetailsView? v4, {
    required bool showHospital,
    required bool showDoctor,
    required bool showUpdated,
  }) {
    final t = context.tokens;
    final name = desktopPatientName(patient);
    final submitted = patient.sections?.submitStatus == true;
    final outcomeDone = patient.sections?.outcomeStatus == true;
    final hospital = patient.hospital?.trim() ?? '';
    final doctor = [
      patient.doctor?.firstName?.trim() ?? '',
      patient.doctor?.lastName?.trim() ?? '',
    ].where((p) => p.isNotEmpty).join(' ');
    final meta = [
      if (patient.age != null) '${patient.age!.round()}y',
      if (patient.id != null) '#${patient.id}',
      ?v4?.registries[patient.id],
    ].join(' · ');
    final updated = desktopTimeAgo(
      context,
      (patient.updatedAt?.trim().isNotEmpty ?? false)
          ? patient.updatedAt
          : patient.sectionsLastUpdatedAt,
    );
    // Same rule as the phone card: Outcome once sections are submitted (or
    // to view one already added); drafts resume on the patient page.
    // On v4 the outcome is a section of the patient file itself.
    final showOutcome = v4 == null && (submitted || outcomeDone);
    return [
      Row(
        children: [
          AppInitialsAvatar(name: name),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.table.copyWith(
                          color: t.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (v4?.marked.contains(patient.id) == true) ...[
                      const SizedBox(width: 4),
                      Icon(
                        Icons.bookmark_rounded,
                        size: 14,
                        color: t.primaryText,
                        semanticLabel: context.tr(AppStrings.marked),
                      ),
                    ],
                  ],
                ),
                if (meta.isNotEmpty)
                  Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(color: t.muted),
                  ),
              ],
            ),
          ),
        ],
      ),
      if (showHospital)
        Text(
          hospital.isEmpty ? '—' : hospital,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      if (showDoctor)
        doctor.isEmpty
            ? const Text('—')
            : AppLink(
                label: doctor,
                onTap: () => rowActions.onDoctor(patient),
                style: AppText.secondary,
              ),
      DesktopEgfrCell(
        egfr: patient.egfr,
        delta: patient.egfrDelta,
        previous: patient.egfrPrevious,
      ),
      if (v4 == null)
        _SectionsCell(
          done: patient.sectionsCompleted,
          total: patient.sectionsTotal,
        )
      else
        _CompletenessCell(
          percent: patient.completenessPercent,
          minimumComplete: patient.minimumComplete,
        ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: CaseStatusPill(sections: patient.sections),
      ),
      if (showUpdated)
        Text(
          updated.isEmpty ? '—' : updated,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.secondary.copyWith(color: t.muted),
        ),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerEnd,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AppLink(
              minHeight: 44,
              icon: showOutcome
                  ? Icons.assignment_turned_in_outlined
                  : v4 != null && submitted
                  ? Icons.folder_open_rounded
                  : Icons.play_arrow_rounded,
              label: showOutcome
                  ? context.tr(AppStrings.outcome)
                  : context.tr(
                      v4 != null && submitted ? 'Open' : AppStrings.resumeLabel,
                    ),
              onTap: () => showOutcome
                  ? rowActions.onOutcome(patient)
                  : v4 != null && submitted
                  ? rowActions.onOpen(patient)
                  : (rowActions.onResume ?? rowActions.onOpen)(patient),
            ),
            const SizedBox(width: 16),
            AppLink(
              minHeight: 44,
              icon: Icons.add_comment_outlined,
              label: context.tr(AppStrings.commentLabel),
              onTap: () => rowActions.onComment(patient),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _footer(BuildContext context, V4PatientDetailsView? v4) {
    final t = context.tokens;
    final searching = v4?.searching == true;
    final shown = v4?.rows.length ?? patients.length;
    final total = searching ? v4!.total : totalCount;
    final hasMore = searching ? v4!.hasMore : this.hasMore;
    final showing = total == null || total < shown
        ? '$shown'
        : context
              .tr(AppStrings.showingOfTotal)
              .replaceAll('{shown}', '$shown')
              .replaceAll('{total}', '$total');
    if (shown == 0 && !hasMore) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              showing,
              style: AppText.secondary.copyWith(color: t.muted),
            ),
          ),
          if (hasMore)
            AppButton.tinted(
              label: context.tr(AppStrings.loadMore),
              icon: Icons.expand_more_rounded,
              size: AppButtonSize.small,
              isLoading: searching ? v4!.loading : isLoadingMore,
              onPressed: searching ? v4!.onLoadMore : onLoadMore,
            ),
        ],
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: BorderSide(color: t.inputBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: SizedBox(
          height: 40,
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(Icons.search_rounded, size: 18, color: t.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.table.copyWith(color: t.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge = 0,
    this.isLoading = false,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final int badge;
  final bool isLoading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: BorderSide(color: t.inputBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLoading)
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: t.primary,
                  ),
                )
              else
                Icon(icon, size: 16, color: t.ink),
              const SizedBox(width: 8),
              Text(label, style: AppText.buttonSmall.copyWith(color: t.ink)),
              if (badge > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  decoration: BoxDecoration(
                    color: t.primary,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    '$badge',
                    style: AppText.caption.copyWith(
                      color: t.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              if (trailing != null) ...[const SizedBox(width: 4), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.data});

  final DesktopFilterChipData data;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      height: 30,
      padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
      decoration: BoxDecoration(
        color: t.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              data.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.secondary.copyWith(
                color: t.primaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 2),
          SizedBox.square(
            dimension: 24,
            child: IconButton(
              padding: EdgeInsets.zero,
              iconSize: 14,
              tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
              onPressed: data.onRemove,
              icon: Icon(Icons.close_rounded, color: t.primaryText),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionsCell extends StatelessWidget {
  const _SectionsCell({required this.done, required this.total});

  final int? done;
  final int? total;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final all = total ?? 0;
    if (all <= 0) return const Text('—');
    final count = (done ?? 0).clamp(0, all);
    final complete = count == all;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context
              .tr(AppStrings.sectionsDoneOfTotal)
              .replaceAll('{done}', '$count')
              .replaceAll('{total}', '$all'),
          style: AppText.caption.copyWith(color: t.muted),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(
            value: count / all,
            minHeight: 6,
            backgroundColor: t.primarySoft,
            color: complete ? t.success : t.warning,
          ),
        ),
      ],
    );
  }
}

/// v4: how much of the case is filled in; amber below the minimum case.
class _CompletenessCell extends StatelessWidget {
  const _CompletenessCell({required this.percent, this.minimumComplete});

  final num? percent;
  final bool? minimumComplete;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final value = percent;
    if (value == null) return const Text('—');
    return Tooltip(
      message: minimumComplete == false
          ? context.tr('Below minimum case')
          : context.tr('Completeness'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${value.round()}%',
            style: AppText.caption.copyWith(color: t.muted),
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              value: (value / 100).clamp(0, 1).toDouble(),
              minHeight: 6,
              backgroundColor: t.primarySoft,
              color: minimumComplete == false ? t.warning : t.success,
            ),
          ),
        ],
      ),
    );
  }
}

/// Grey placeholder rows while the first page loads.
class _LoadingRows extends StatelessWidget {
  const _LoadingRows();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget bar(double widthFactor, Color color) => FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
    return Semantics(
      label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
      child: Column(
        children: [
          for (var i = 0; i < 6; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: t.surfaceMuted,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      children: [
                        bar(0.4, t.surfaceMuted),
                        const SizedBox(height: 8),
                        bar(0.75, t.surfaceMuted.withValues(alpha: 0.6)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
