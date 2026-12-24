import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_patients_table.dart';

import '../../../../../exports.dart';

enum _SearchScope { all, patients, doses }

/// Desktop search: a centred 1040px column with a large field, All /
/// Patients / Doses pills and the results grouped in a Patients card and a
/// Doses card. Runs the same [SearchCubit] requests as the phone page.
class DesktopSearchView extends StatefulWidget {
  const DesktopSearchView({
    super.key,
    required this.cubit,
    required this.patientsOnly,
    required this.showFilters,
    required this.hint,
    required this.onSearch,
    this.onSearchTyping,
    required this.onOpenPatient,
    required this.onOutcome,
    required this.onAddComment,
  });

  final SearchCubit cubit;
  final bool patientsOnly;

  /// All / Patients / Doses pills; only for doctors who may search patients.
  final bool showFilters;
  final String hint;

  /// Runs the search, with the same dose permission check as the phone.
  final VoidCallback onSearch;

  /// Runs the search while the doctor types: like [onSearch], but never
  /// opens a dialog over the field. Defaults to [onSearch].
  final VoidCallback? onSearchTyping;
  final ValueChanged<PatientHomeDataModel> onOpenPatient;
  final ValueChanged<PatientHomeDataModel> onOutcome;
  final ValueChanged<PatientHomeDataModel> onAddComment;

  @override
  State<DesktopSearchView> createState() => _DesktopSearchViewState();
}

class _DesktopSearchViewState extends State<DesktopSearchView> {
  final FocusNode _focus = FocusNode(debugLabel: 'desktop-search');

  @override
  void initState() {
    super.initState();
    DesktopShellController.instance.searchFocusHandler = _focusField;
    widget.cubit.searchController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    final shell = DesktopShellController.instance;
    if (shell.searchFocusHandler == _focusField) {
      shell.searchFocusHandler = null;
    }
    if (!widget.cubit.isClosed) {
      widget.cubit.searchController.removeListener(_onTextChanged);
    }
    _typing?.cancel();
    _focus.dispose();
    super.dispose();
  }

  Timer? _typing;
  late String _text = widget.cubit.searchController.text;

  /// Searches a moment after the last key.
  void _onTextChanged() {
    if (!mounted) return;
    final text = widget.cubit.searchController.text;
    // The cursor moving also calls this.
    if (text == _text) return;
    _text = text;
    _typing?.cancel();
    if (text.trim().isEmpty) {
      widget.cubit.showHint();
    } else {
      _typing = Timer(const Duration(milliseconds: 400), () {
        if (mounted) (widget.onSearchTyping ?? widget.onSearch)();
      });
    }
    setState(() {});
  }

  void _submit() {
    _typing?.cancel();
    widget.onSearch();
  }

  void _focusField() {
    _focus.requestFocus();
    final controller = widget.cubit.searchController;
    controller.selection =
        TextSelection(baseOffset: 0, extentOffset: controller.text.length);
  }

  _SearchScope? get _scope {
    final patients = widget.cubit.patientOrDoctorOrHospital;
    final doses = widget.cubit.dose;
    if (patients && doses) return _SearchScope.all;
    if (patients) return _SearchScope.patients;
    if (doses) return _SearchScope.doses;
    return null;
  }

  void _setScope(_SearchScope scope) {
    setState(() {
      widget.cubit.patientOrDoctorOrHospital = scope != _SearchScope.doses;
      widget.cubit.dose = scope != _SearchScope.patients;
    });
    if (widget.cubit.searchController.text.trim().isNotEmpty) {
      widget.onSearch();
    }
  }

  void _clear() {
    widget.cubit.clearSearchResults();
    setState(() {});
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ColoredBox(
      color: t.page,
      child: BlocBuilder<SearchCubit, SearchState>(
        bloc: widget.cubit,
        builder: (context, state) {
          final loaded = state.maybeWhen(
            loaded: (patients, doses) => (
              patients ?? const <PatientHomeDataModel>[],
              widget.patientsOnly
                  ? const <SearchDataForDosesModelResponse>[]
                  : doses ?? const <SearchDataForDosesModelResponse>[],
            ),
            orElse: () => null,
          );
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 32, 28, 40),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1040),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      context.tr(AppStrings.search),
                      style: AppText.pageTitle.copyWith(color: t.ink),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.patientsOnly
                          ? context.tr(AppStrings.searchPatientsByNameOrId)
                          : context.tr(
                              AppStrings.searchAcrossPatientsAndMedicationDoses,
                            ),
                      style: AppText.secondary.copyWith(color: t.muted),
                    ),
                    const SizedBox(height: 20),
                    _BigSearchField(
                      controller: widget.cubit.searchController,
                      focusNode: _focus,
                      hint: widget.hint,
                      onSubmit: _submit,
                      onClear: _clear,
                    ),
                    if (widget.showFilters) ...[
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: AppSpace.sm,
                        runSpacing: AppSpace.sm,
                        children: [
                          AppFilterPill(
                            key: const ValueKey('search-scope-all'),
                            label: context.tr(AppStrings.all),
                            selected: _scope == _SearchScope.all,
                            onTap: () => _setScope(_SearchScope.all),
                          ),
                          AppFilterPill(
                            key: const ValueKey('search-scope-patients'),
                            label: _withCount(
                              context.tr(AppStrings.patients),
                              loaded?.$1.length,
                            ),
                            selected: _scope == _SearchScope.patients,
                            onTap: () => _setScope(_SearchScope.patients),
                          ),
                          AppFilterPill(
                            key: const ValueKey('search-scope-doses'),
                            label: _withCount(
                              context.tr(AppStrings.doses),
                              loaded?.$2.length,
                            ),
                            selected: _scope == _SearchScope.doses,
                            onTap: () => _setScope(_SearchScope.doses),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 24),
                    state.maybeWhen(
                      loading: () => const _Loading(),
                      error: (message) => AppEmptyState(
                        message:
                            '$message\n${context.tr(AppStrings.tryDifferentSearchTerms)}',
                      ),
                      loaded: (_, __) {
                        final (patients, doses) = loaded!;
                        if (patients.isEmpty && doses.isEmpty) {
                          return AppEmptyState(
                            message:
                                '${context.tr(AppStrings.noResultsFound)}\n${context.tr(AppStrings.tryDifferentSearchTerms)}',
                          );
                        }
                        return _Results(
                          patients: patients,
                          doses: doses,
                          onOpenPatient: widget.onOpenPatient,
                          onOutcome: widget.onOutcome,
                          onAddComment: widget.onAddComment,
                        );
                      },
                      orElse: () => _text.trim().isNotEmpty
                          ? const _Loading()
                          : AppEmptyState(
                        message: context
                            .tr(AppStrings.typeAtLeastOneCharacterToSearch),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _withCount(String label, int? count) =>
      count == null ? label : '$label $count';
}

class _BigSearchField extends StatelessWidget {
  const _BigSearchField({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.onSubmit,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final VoidCallback onSubmit;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final isMac = defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: t.inputBorder),
    );
    return TextField(
      key: const ValueKey('desktop-search-field'),
      controller: controller,
      focusNode: focusNode,
      autofocus: true,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => onSubmit(),
      style: AppText.body.copyWith(color: t.ink, fontSize: 17),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppText.body.copyWith(color: t.muted, fontSize: 17),
        filled: true,
        fillColor: t.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        prefixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(start: 18, end: 10),
          child: Icon(Icons.search_rounded, color: t.muted, size: 22),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0),
        suffixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(end: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (controller.text.isNotEmpty)
                AppIconButton(
                  icon: Icons.close_rounded,
                  tooltip: context.tr(AppStrings.clear),
                  onPressed: onClear,
                ),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: t.surfaceMuted,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: t.border),
                ),
                child: Text(
                  isMac ? '⌘ K' : 'Ctrl K',
                  style: AppText.caption.copyWith(
                    color: t.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              AppButton(
                key: const ValueKey('desktop-search-submit'),
                label: context.tr(AppStrings.search),
                size: AppButtonSize.small,
                onPressed: onSubmit,
              ),
            ],
          ),
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: t.primary, width: 1.5),
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: t.primary),
          ),
          const SizedBox(height: 12),
          Text(
            context.tr(AppStrings.searching),
            style: AppText.secondary.copyWith(color: t.muted),
          ),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({
    required this.patients,
    required this.doses,
    required this.onOpenPatient,
    required this.onOutcome,
    required this.onAddComment,
  });

  final List<PatientHomeDataModel> patients;
  final List<SearchDataForDosesModelResponse> doses;
  final ValueChanged<PatientHomeDataModel> onOpenPatient;
  final ValueChanged<PatientHomeDataModel> onOutcome;
  final ValueChanged<PatientHomeDataModel> onAddComment;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (patients.isNotEmpty)
          AppSectionCard(
            key: const ValueKey('search-patients-card'),
            title: context.tr(AppStrings.patients),
            trailing: _Count(patients.length),
            child: Column(
              children: [
                for (final patient in patients)
                  _PatientRow(
                    patient: patient,
                    onTap: () => onOpenPatient(patient),
                    onOutcome: () => onOutcome(patient),
                    onAddComment: () => onAddComment(patient),
                  ),
              ],
            ),
          ),
        if (patients.isNotEmpty && doses.isNotEmpty)
          const SizedBox(height: 20),
        if (doses.isNotEmpty)
          AppSectionCard(
            key: const ValueKey('search-doses-card'),
            title: context.tr(AppStrings.doses),
            trailing: _Count(doses.length),
            child: Column(
              children: [for (final dose in doses) _DoseRow(dose: dose)],
            ),
          ),
      ],
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Text(
      '$count',
      style: AppText.caption.copyWith(
        color: t.muted,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _PatientRow extends StatelessWidget {
  const _PatientRow({
    required this.patient,
    required this.onTap,
    required this.onOutcome,
    required this.onAddComment,
  });

  final PatientHomeDataModel patient;
  final VoidCallback onTap;
  final VoidCallback onOutcome;
  final VoidCallback onAddComment;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final name = desktopPatientName(patient);
    final doctor = [
      patient.doctor?.firstName?.trim() ?? '',
      patient.doctor?.lastName?.trim() ?? '',
    ].where((part) => part.isNotEmpty).join(' ');
    final subtitle = [
      patient.hospital?.trim() ?? '',
      if (doctor.isNotEmpty) '${context.tr(AppStrings.doctorPrefix)} $doctor',
    ].where((part) => part.isNotEmpty).join(' · ');
    final submitted = patient.sections?.submitStatus == true;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        hoverColor: t.rowHover,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: t.divider)),
          ),
          child: Row(
            children: [
              AppInitialsAvatar(name: name, size: 36),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.table.copyWith(
                        color: t.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.secondary.copyWith(color: t.muted),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.md),
              SizedBox(
                width: 100,
                child: DesktopEgfrCell(
                  egfr: patient.egfr,
                  delta: patient.egfrDelta,
                  previous: patient.egfrPrevious,
                ),
              ),
              SizedBox(
                width: 104,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: submitted
                      ? AppStatusPill.submitted(
                          label: context.tr(AppStrings.submittedLabel),
                        )
                      : AppStatusPill.draft(
                          label: context.tr(AppStrings.draftLabel),
                        ),
                ),
              ),
              AppLink(
                label: context.tr(AppStrings.outcome),
                onTap: onOutcome,
              ),
              const SizedBox(width: 14),
              AppLink(
                label: context.tr(AppStrings.addComment),
                onTap: onAddComment,
              ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right_rounded, color: t.muted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _DoseRow extends StatelessWidget {
  const _DoseRow({required this.dose});

  final SearchDataForDosesModelResponse dose;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final title = dose.title?.trim() ?? '';
    final description = dose.description?.trim() ?? '';
    final text = dose.dose?.trim() ?? '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.divider)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: t.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.control),
            ),
            child: Text(
              'Rx',
              style: AppText.secondary.copyWith(
                color: t.primaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: title,
                        style: AppText.table.copyWith(
                          color: t.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (description.isNotEmpty)
                        TextSpan(
                          text: '  ·  $description',
                          style: AppText.secondary.copyWith(color: t.muted),
                        ),
                    ],
                  ),
                ),
                if (text.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  SelectableText(
                    text,
                    style: AppText.secondary.copyWith(color: t.inkSoft),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
