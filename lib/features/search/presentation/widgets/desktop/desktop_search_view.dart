import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/shared/widgets/case_status_view.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_patients_table.dart';
import 'package:egy_akin/features/search/presentation/widgets/own_doses.dart';
import 'package:egy_akin/features/search/presentation/widgets/search_parts.dart';
import 'package:egy_akin/features/v4_home/find_by_id_button.dart';

import '../../../../../exports.dart';

/// Desktop search: a centred 1040px column with a large field, All /
/// Patients / Doctors / Doses pills and the results in a card per group. Runs the same [SearchCubit] requests as the phone page.
class DesktopSearchView extends StatefulWidget {
  const DesktopSearchView({
    super.key,
    required this.cubit,
    required this.scopes,
    required this.hint,
    required this.subtitle,
    required this.onSearch,
    required this.onScope,
    required this.onOpenDoctor,
    required this.onOpenPatient,
    required this.onOutcome,
    required this.onAddComment,
  });

  final SearchCubit cubit;

  /// The pills offered; empty on the patients-only page.
  final List<SearchScope> scopes;
  final String hint;
  final String subtitle;

  /// Runs the search, also a moment after the last key.
  final VoidCallback onSearch;
  final ValueChanged<SearchScope> onScope;
  final ValueChanged<DoctorModel> onOpenDoctor;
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
      _typing = Timer(SearchCubit.typingDelay, () {
        if (mounted) widget.onSearch();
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
            loaded: (patients, doses, doctors) => (
              patients ?? const <PatientHomeDataModel>[],
              doses ?? const <SearchDataForDosesModelResponse>[],
              doctors ?? const <DoctorModel>[],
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
                      widget.subtitle,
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
                    if (widget.scopes.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      SearchScopePills(
                        scopes: widget.scopes,
                        cubit: widget.cubit,
                        state: state,
                        onScope: widget.onScope,
                      ),
                    ],
                    const SizedBox(height: 24),
                    state.maybeWhen(
                      loading: () => const _Loading(),
                      error: (message) => SearchFailed(
                        message: message,
                        onRetry: _submit,
                      ),
                      loaded: (_, __, ___) {
                        final (patients, doses, doctors) = loaded!;
                        if (patients.isEmpty &&
                            doses.isEmpty &&
                            doctors.isEmpty) {
                          return AppEmptyState(
                            message:
                                '${context.tr(AppStrings.noResultsFound)}\n${context.tr(AppStrings.tryDifferentSearchTerms)}',
                            action: widget.cubit.looksIn(SearchScope.patients) &&
                                    FindByIdButton.isFor(_text)
                                ? FindByIdButton(text: _text)
                                : widget.cubit.scope == SearchScope.doses &&
                                        mayWriteOwnDoses()
                                    ? AddOwnDoseButton(
                                        text: _text,
                                        onChanged: widget.onSearch,
                                      )
                                    : null,
                          );
                        }
                        return _Results(
                          patients: patients,
                          doses: doses,
                          onDosesChanged: widget.onSearch,
                          searched: _text,
                          doctors: doctors,
                          onOpenPatient: widget.onOpenPatient,
                          onOutcome: widget.onOutcome,
                          onAddComment: widget.onAddComment,
                          onOpenDoctor: widget.onOpenDoctor,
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
      inputFormatters: [
        LengthLimitingTextInputFormatter(SearchCubit.maxLength),
      ],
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
                icon: Icons.search_rounded,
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
    required this.onDosesChanged,
    required this.searched,
    required this.doctors,
    required this.onOpenPatient,
    required this.onOutcome,
    required this.onAddComment,
    required this.onOpenDoctor,
  });

  final List<PatientHomeDataModel> patients;
  final List<SearchDataForDosesModelResponse> doses;
  final VoidCallback onDosesChanged;
  final String searched;
  final List<DoctorModel> doctors;
  final ValueChanged<DoctorModel> onOpenDoctor;
  final ValueChanged<PatientHomeDataModel> onOpenPatient;
  final ValueChanged<PatientHomeDataModel> onOutcome;
  final ValueChanged<PatientHomeDataModel> onAddComment;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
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
        if (doctors.isNotEmpty)
          AppSectionCard(
            key: const ValueKey('search-doctors-card'),
            title: context.tr(AppStrings.doctors),
            trailing: _Count(doctors.length),
            child: Column(
              children: [
                for (final doctor in doctors)
                  SearchDoctorRow(
                    doctor: doctor,
                    onTap: () => onOpenDoctor(doctor),
                  ),
              ],
            ),
          ),
        if (doses.isNotEmpty)
          AppSectionCard(
            key: const ValueKey('search-doses-card'),
            title: context.tr(AppStrings.doses),
            trailing: _Count(doses.length),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final dose in doses)
                  SearchDoseRow(dose: dose, onChanged: onDosesChanged),
                if (mayWriteOwnDoses())
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: AddOwnDoseButton(
                        text: searched,
                        onChanged: onDosesChanged,
                      ),
                    ),
                  ),
              ],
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
                  child: CaseStatusPill(sections: patient.sections),
                ),
              ),
              // One under the other where the row has no room for both.
              Flex(
                direction: MediaQuery.sizeOf(context).width < 760
                    ? Axis.vertical
                    : Axis.horizontal,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 14,
                children: [
                  AppLink(
                    label: context.tr(AppStrings.outcome),
                    icon: Icons.assignment_turned_in_outlined,
                    onTap: onOutcome,
                  ),
                  AppLink(
                    label: context.tr(AppStrings.addComment),
                    icon: Icons.add_comment_outlined,
                    onTap: onAddComment,
                  ),
                ],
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
