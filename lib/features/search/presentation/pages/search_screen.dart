import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/app/shared/functions/icon_semantic_label.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/home_patient_widgets.dart';
import 'package:egy_akin/features/search/presentation/widgets/desktop/desktop_search_view.dart';
import 'package:egy_akin/features/search/presentation/widgets/own_doses.dart';
import 'package:egy_akin/features/search/presentation/widgets/search_parts.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/doctor_profile_links.dart';
import 'package:egy_akin/features/v4_home/find_by_id_button.dart';

import '../../../../exports.dart';

class SearchScreen extends StatefulWidget {
  final DoctorModel currentDoctorModel;
  final bool accountVerification;
  final String isSyndicateCardRequired;
  final int currentDoctorPoints;
  final String currentDoctorRole;
  final HomeModelResponse homeDataModel;
  final bool patientsOnly;

  const SearchScreen({
    super.key,
    required this.currentDoctorModel,
    required this.accountVerification,
    required this.isSyndicateCardRequired,
    required this.currentDoctorRole,
    required this.currentDoctorPoints,
    required this.homeDataModel,
    this.patientsOnly = false,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with TickerProviderStateMixin {
  SearchCubit? cubit;
  late final AnimationController _introController;
  late final AnimationController _pulseController;

  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;
  late final Animation<double> _fieldFade;
  late final Animation<Offset> _fieldSlide;
  late final Animation<double> _filtersFade;
  late final Animation<Offset> _filtersSlide;
  late final Animation<double> _bodyFade;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _headerFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
      ),
    );
    _fieldFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.15, 0.55, curve: Curves.easeOut),
    );
    _fieldSlide = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.15, 0.58, curve: Curves.easeOutCubic),
      ),
    );
    _filtersFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.3, 0.7, curve: Curves.easeOut),
    );
    _filtersSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.3, 0.72, curve: Curves.easeOutCubic),
      ),
    );
    _bodyFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.45, 1.0, curve: Curves.easeOut),
    );

    _introController.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    cubit = context.read<SearchCubit>();
    if (!cubit!.isClosed) {
      cubit!.searchScrollController ??= ScrollController();
      if (widget.patientsOnly) {
        cubit!.configurePatientsOnlyMode();
      }
    }
  }

  @override
  void dispose() {
    _introController.dispose();
    _pulseController.dispose();
    if (cubit != null && !cubit!.isClosed) {
      cubit!.searchScrollController?.dispose();
      cubit!.searchScrollController = null;
    }
    super.dispose();
  }

  bool get _canSearchPatients =>
      PermissionHelper.canPermission(
          AppPermissions.viewPatientOptionInHomeSearch) &&
      _patientsOpen;

  /// Patients are for a doctor with an approved card.
  bool get _patientsOpen =>
      isVerifiedUser(widget.isSyndicateCardRequired) &&
      !signedInIsCommunityOnly();

  /// The pills; the page opened from Patients looks in patients only.
  List<SearchScope> get _scopes => widget.patientsOnly
      ? const []
      : [
          SearchScope.all,
          if (_canSearchPatients) SearchScope.patients,
          SearchScope.doctors,
          SearchScope.doses,
        ];

  void _runSearch() {
    cubit?.getSearchHome(
      canSeePatients: widget.patientsOnly ? _patientsOpen : _canSearchPatients,
      // Without the permission "All" leaves doses out.
      canSeeDoses: PermissionHelper.canPermission(AppPermissions.searchDoses),
    );
  }

  void _pickScope(SearchScope scope) {
    if (scope == SearchScope.doses &&
        !PermissionHelper.canPermission(AppPermissions.searchDoses)) {
      showCustomDialog(
        context: context,
        title: context.tr(AppStrings.attention),
        description: context.tr(AppStrings.youDontHavePermissionToSearchDoses),
        coloredButtonText: context.tr(AppStrings.ok),
        coloredButtonOnTap: () => Navigator.of(context).pop(),
        isNoColorShow: false,
      );
      return;
    }
    setState(() => cubit!.scope = scope);
    _runSearch();
  }

  String _hint(BuildContext context) => context.tr(
        widget.patientsOnly
            ? 'Name, hospital, case number or ID'
            : _canSearchPatients
                ? 'Patient, case number, doctor or dose'
                : 'Doctor or dose',
      );

  String _subtitle(BuildContext context) => context.tr(
        widget.patientsOnly
            ? AppStrings.searchPatientsByNameOrId
            : _canSearchPatients
                ? AppStrings.searchPatientsDoctorsAndDoses
                : AppStrings.searchDoctorsAndDoses,
      );

  void _openDoctor(DoctorModel doctor) {
    final id = doctor.id;
    if (id == null) return;
    unawaited(
      DoctorProfileLinks(
        doctor: widget.currentDoctorModel,
        homeData: widget.homeDataModel,
      ).openDoctor(id),
    );
  }

  void _openOutcome(PatientHomeDataModel patient) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.outcome,
      arguments: AppRoutesArgs.outcomeRouteArgs(
        verified: widget.accountVerification,
        outcomeStatus: patient.sections?.outcomeStatus ?? false,
        patientName: patient.name.toString(),
        patientId: patient.id.toString(),
        currentDoctorModel: widget.currentDoctorModel,
        doctorId: patient.doctor?.id.toString() ?? '',
        isSyndicateCardRequired: widget.isSyndicateCardRequired,
        currentDoctorRole: widget.currentDoctorRole,
        currentDoctorPoints: widget.currentDoctorPoints,
        homeDataModel: widget.homeDataModel,
      ),
    );
  }

  void _openComments(PatientHomeDataModel patient) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.comments,
      arguments: AppRoutesArgs.patientCommentsRouteArgs(
        patientId: patient.id.toString(),
        currentDoctorModel: widget.currentDoctorModel,
        currentDoctorRole: widget.currentDoctorRole,
        homeDataModel: widget.homeDataModel,
        verified: widget.accountVerification,
        patientName: patient.name.toString(),
        currentDoctorPoints: widget.currentDoctorPoints,
        isSyndicateCardRequired: widget.isSyndicateCardRequired,
      ),
    );
  }

  void _openPatient(PatientHomeDataModel patient) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.patientSections,
      arguments: AppRoutesArgs.patientSectionsRouteArguments(
        patientId: patient.id.toString(),
        currentDoctorModel: widget.currentDoctorModel,
        currentDoctorPoints: widget.currentDoctorPoints,
        currentDoctorRole: widget.homeDataModel.role.toString(),
        homeDataModel: widget.homeDataModel,
        isAllDataOpen: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = SearchCubit.get(context);
    if (context.isDesktopLayout) {
      return Scaffold(
        body: DesktopSearchView(
          cubit: cubit,
          scopes: _scopes,
          hint: _hint(context),
          subtitle: _subtitle(context),
          onSearch: _runSearch,
          onScope: _pickScope,
          onOpenDoctor: _openDoctor,
          onOpenPatient: _openPatient,
          onOutcome: _openOutcome,
          onAddComment: _openComments,
        ),
      );
    }
    final topInset = MediaQuery.paddingOf(context).top;

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final primary = HomeDashboardColors.primary(isDark);

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
            statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
          ),
          child: Scaffold(
            backgroundColor: HomeDashboardColors.scaffold(isDark),
            body: Column(
              children: [
                FadeTransition(
                  opacity: _headerFade,
                  child: SlideTransition(
                    position: _headerSlide,
                    child: _SearchHeader(
                      isDark: isDark,
                      primary: primary,
                      topInset: topInset,
                      subtitle: _subtitle(context),
                      onBack: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                ),
                FadeTransition(
                  opacity: _fieldFade,
                  child: SlideTransition(
                    position: _fieldSlide,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 0),
                      child: _SearchField(
                        isDark: isDark,
                        primary: primary,
                        cubit: cubit,
                        hintText: _hint(context),
                        onSearch: _runSearch,
                        pulse: _pulseController,
                      ),
                    ),
                  ),
                ),
                if (_scopes.isNotEmpty)
                  FadeTransition(
                    opacity: _filtersFade,
                    child: SlideTransition(
                      position: _filtersSlide,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 0),
                        child: BlocBuilder<SearchCubit, SearchState>(
                          builder: (context, state) => Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: SearchScopePills(
                              scopes: _scopes,
                              cubit: cubit,
                              state: state,
                              onScope: _pickScope,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                SizedBox(height: 12.h),
                Expanded(
                  child: FadeTransition(
                    opacity: _bodyFade,
                    child: BlocBuilder<SearchCubit, SearchState>(
                      builder: (context, state) {
                        return AnimatedSwitcher(
                          duration: const Duration(milliseconds: 320),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.04),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: state.maybeWhen(
                            // From the first key on, never "start typing".
                            orElse: () => ListenableBuilder(
                              key: const ValueKey('idle'),
                              listenable: cubit.searchController,
                              builder: (context, _) =>
                                  cubit.searchController.text.trim().isEmpty
                                      ? _SearchIdleState(
                                          isDark: isDark,
                                          primary: primary,
                                          subtitle: _subtitle(context),
                                        )
                                      : _SearchLoadingState(
                                          isDark: isDark,
                                          primary: primary,
                                        ),
                            ),
                            loading: () => _SearchLoadingState(
                              key: const ValueKey('loading'),
                              isDark: isDark,
                              primary: primary,
                            ),
                            loaded: (patients, doses, doctors) {
                              final patientList = patients ?? [];
                              final doseList = doses ?? [];
                              final doctorList = doctors ?? [];
                              if (patientList.isEmpty &&
                                  doseList.isEmpty &&
                                  doctorList.isEmpty) {
                                return _SearchEmptyState(
                                  key: const ValueKey('empty'),
                                  isDark: isDark,
                                  primary: primary,
                                  action: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (cubit.looksIn(SearchScope.patients))
                                        FindByIdButton(
                                          text: cubit.searchController.text,
                                        ),
                                      if (cubit.scope == SearchScope.doses)
                                        AddOwnDoseButton(
                                          text: cubit.searchController.text,
                                          onChanged: _runSearch,
                                        ),
                                    ],
                                  ),
                                );
                              }
                              return _SearchResults(
                                key: const ValueKey('results'),
                                isDark: isDark,
                                primary: primary,
                                patients: patientList,
                                doses: doseList,
                                doctors: doctorList,
                                onOpenDoctor: _openDoctor,
                                onDosesChanged: _runSearch,
                                searched: cubit.searchController.text,
                                scrollController: cubit.searchScrollController,
                                accountVerification: widget.accountVerification,
                                isSyndicateCardRequired:
                                    widget.isSyndicateCardRequired,
                                currentDoctorPoints: widget.currentDoctorPoints,
                                currentDoctorRole: widget.currentDoctorRole,
                                currentDoctorModel: widget.currentDoctorModel,
                                homeDataModel: widget.homeDataModel,
                              );
                            },
                            error: (message) => SingleChildScrollView(
                              key: const ValueKey('error'),
                              padding: EdgeInsets.fromLTRB(16.w, 24, 16.w, 24),
                              child: SearchFailed(
                                message: message,
                                onRetry: _runSearch,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SearchHeader extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final double topInset;
  final VoidCallback onBack;
  final String subtitle;

  const _SearchHeader({
    required this.isDark,
    required this.primary,
    required this.topInset,
    required this.onBack,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.fromSTEB(12.w, topInset + 8.h, 16.w, 12.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            HomeDashboardColors.header(isDark),
            HomeDashboardColors.scaffold(isDark),
          ],
        ),
      ),
      child: Row(
        children: [
          _RoundIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            isDark: isDark,
            onTap: onBack,
          ),
          SizedBox(width: 12.w),
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              color: primary.withOpacity(isDark ? 0.2 : 0.12),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.search_rounded, color: primary, size: 18.sp),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PageFromLine(
                  color: HomeDashboardColors.subtitle(isDark),
                  child: Text(
                    context.tr(AppStrings.search),
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: HomeDashboardColors.title(isDark),
                    ),
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w500,
                    color: HomeDashboardColors.subtitle(isDark),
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

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final bool isDark;
  final VoidCallback onTap;

  const _RoundIconButton({
    required this.icon,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: iconSemanticLabel(context, icon),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          width: 40.r,
          height: 40.r,
          decoration: BoxDecoration(
            color: HomeDashboardColors.cardBg(isDark),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: HomeDashboardColors.border(isDark).withOpacity(0.8),
            ),
          ),
          child: Icon(
            icon,
            size: 16.sp,
            color: HomeDashboardColors.title(isDark),
          ),
        ),
      ),
    ),
    );
  }
}

class _SearchField extends StatefulWidget {
  final bool isDark;
  final Color primary;
  final SearchCubit cubit;
  final String hintText;

  /// Runs the search: a moment after the last key, or at once from the
  /// keyboard and the arrow.
  final VoidCallback onSearch;
  final Animation<double> pulse;

  const _SearchField({
    required this.isDark,
    required this.primary,
    required this.cubit,
    required this.hintText,
    required this.onSearch,
    required this.pulse,
  });

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late final FocusNode _focusNode;
  Timer? _typing;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()..addListener(() => setState(() {}));
  }

  void _onChanged(String text) {
    _typing?.cancel();
    if (text.trim().isEmpty) {
      widget.cubit.showHint();
      return;
    }
    _typing = Timer(SearchCubit.typingDelay, widget.onSearch);
  }

  void _searchNow() {
    _typing?.cancel();
    widget.onSearch();
  }

  void _clear() {
    _typing?.cancel();
    widget.cubit.clearSearchResults();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _typing?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([widget.cubit.searchController, widget.pulse]),
      builder: (context, _) {
        final hasText = widget.cubit.searchController.text.trim().isNotEmpty;
        final isFocused = _focusNode.hasFocus;
        final highlighted = hasText || isFocused;
        final glow = 0.12 + (widget.pulse.value * 0.1);

        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 54,
          decoration: BoxDecoration(
            color: HomeDashboardColors.cardBg(widget.isDark),
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: highlighted
                  ? widget.primary.withOpacity(0.55)
                  : HomeDashboardColors.border(widget.isDark).withOpacity(0.8),
              width: highlighted ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.primary.withOpacity(highlighted ? glow : 0.04),
                blurRadius: highlighted ? 16 : 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              SizedBox(width: 14.w),
              Icon(
                Icons.search_rounded,
                size: 20.sp,
                color: highlighted
                    ? widget.primary
                    : HomeDashboardColors.subtitle(widget.isDark),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Theme(
                  data: Theme.of(context).copyWith(
                    inputDecorationTheme: const InputDecorationTheme(
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      filled: false,
                    ),
                  ),
                  child: TextField(
                    controller: widget.cubit.searchController,
                    focusNode: _focusNode,
                    autofocus: true,
                    cursorColor: widget.primary,
                    textInputAction: TextInputAction.search,
                    onTapOutside: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    onChanged: _onChanged,
                    onSubmitted: (_) => _searchNow(),
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(SearchCubit.maxLength),
                    ],
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: HomeDashboardColors.title(widget.isDark),
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      isCollapsed: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      hintText: widget.hintText,
                      hintStyle: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: HomeDashboardColors.subtitle(widget.isDark),
                      ),
                    ),
                  ),
                ),
              ),
              if (hasText)
                IconButton(tooltip: context.tr(AppStrings.clear), 
                  onPressed: _clear,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18.sp,
                    color: HomeDashboardColors.subtitle(widget.isDark),
                  ),
                ),
              Padding(
                padding: EdgeInsetsDirectional.only(end: 6.w),
                child: Material(
                  color: Colors.transparent,
                  child: Semantics(
                    button: true,
                    label: context.tr('Search'),
                    child: InkWell(
                    onTap: _searchNow,
                    borderRadius: BorderRadius.circular(14.r),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14.r),
                        gradient: LinearGradient(
                          colors: AppColors.brandGradientColors(context),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: widget.primary.withOpacity(0.28),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                        size: 18.sp,
                        textDirection: Directionality.of(context),
                      ),
                    ),
                  ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SearchIdleState extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final String subtitle;

  const _SearchIdleState({
    required this.isDark,
    required this.primary,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return _StatusPanel(
      isDark: isDark,
      primary: primary,
      icon: Icons.manage_search_rounded,
      title: context.tr(AppStrings.typeAtLeastOneCharacterToSearch),
      subtitle: subtitle,
    );
  }
}

class _SearchEmptyState extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final Widget? action;

  const _SearchEmptyState({
    super.key,
    required this.isDark,
    required this.primary,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return _StatusPanel(
      isDark: isDark,
      primary: primary,
      icon: Icons.search_off_rounded,
      title: context.tr(AppStrings.noResultsFound),
      subtitle: context.tr(AppStrings.tryDifferentSearchTerms),
      action: action,
    );
  }
}

class _SearchLoadingState extends StatelessWidget {
  final bool isDark;
  final Color primary;

  const _SearchLoadingState({
    super.key,
    required this.isDark,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 28.r,
            height: 28.r,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: primary,
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            context.tr(AppStrings.searching),
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: HomeDashboardColors.subtitle(isDark),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPanel extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  const _StatusPanel({
    required this.isDark,
    required this.primary,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 28.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 78.r,
              height: 78.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    primary.withOpacity(isDark ? 0.28 : 0.16),
                    primary.withOpacity(isDark ? 0.1 : 0.05),
                  ],
                ),
              ),
              child: Icon(icon, size: 34.sp, color: primary),
            ),
            SizedBox(height: 16.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: HomeDashboardColors.title(isDark),
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                height: 1.4,
                color: HomeDashboardColors.subtitle(isDark),
              ),
            ),
            if (action != null) ...[SizedBox(height: 16.h), action!],
          ],
        ),
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final List<PatientHomeDataModel> patients;
  final List<SearchDataForDosesModelResponse> doses;
  final VoidCallback onDosesChanged;
  final String searched;
  final List<DoctorModel> doctors;
  final ValueChanged<DoctorModel> onOpenDoctor;
  final ScrollController? scrollController;
  final bool accountVerification;
  final String isSyndicateCardRequired;
  final int currentDoctorPoints;
  final String currentDoctorRole;
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;

  const _SearchResults({
    super.key,
    required this.isDark,
    required this.primary,
    required this.patients,
    required this.doses,
    required this.onDosesChanged,
    required this.searched,
    required this.doctors,
    required this.onOpenDoctor,
    required this.scrollController,
    required this.accountVerification,
    required this.isSyndicateCardRequired,
    required this.currentDoctorPoints,
    required this.currentDoctorRole,
    required this.currentDoctorModel,
    required this.homeDataModel,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: scrollController,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 28.h),
      children: [
        if (patients.isNotEmpty) ...[
          _SectionLabel(
            isDark: isDark,
            primary: primary,
            icon: Icons.people_alt_outlined,
            label: context.tr(AppStrings.patients),
            count: patients.length,
          ),
          SizedBox(height: 10.h),
          ...List.generate(patients.length, (index) {
            final patient = patients[index];
            return _StaggeredItem(
              index: index,
              child: Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: HomePatientCard(
                  isDark: isDark,
                  patient: patient,
                  onOutcomeTap: () {
                    navigatorKey.currentState?.pushNamed(
                      AppRoutes.outcome,
                      arguments: AppRoutesArgs.outcomeRouteArgs(
                        verified: accountVerification,
                        outcomeStatus: patient.sections?.outcomeStatus ?? false,
                        patientName: patient.name.toString(),
                        patientId: patient.id.toString(),
                        currentDoctorModel: currentDoctorModel,
                        doctorId: patient.doctor?.id.toString() ?? '',
                        isSyndicateCardRequired: isSyndicateCardRequired,
                        currentDoctorRole: currentDoctorRole,
                        currentDoctorPoints: currentDoctorPoints,
                        homeDataModel: homeDataModel,
                      ),
                    );
                  },
                  onAddCommentTap: () {
                    navigatorKey.currentState?.pushNamed(
                      AppRoutes.comments,
                      arguments: AppRoutesArgs.patientCommentsRouteArgs(
                        patientId: patient.id.toString(),
                        currentDoctorModel: currentDoctorModel,
                        currentDoctorRole: currentDoctorRole,
                        homeDataModel: homeDataModel,
                        verified: accountVerification,
                        patientName: patient.name.toString(),
                        currentDoctorPoints: currentDoctorPoints,
                        isSyndicateCardRequired: isSyndicateCardRequired,
                      ),
                    );
                  },
                  onTap: () {
                    navigatorKey.currentState?.pushNamed(
                      AppRoutes.patientSections,
                      arguments: AppRoutesArgs.patientSectionsRouteArguments(
                        patientId: patient.id.toString(),
                        currentDoctorModel: currentDoctorModel,
                        currentDoctorPoints: currentDoctorPoints,
                        currentDoctorRole: homeDataModel.role.toString(),
                        homeDataModel: homeDataModel,
                        isAllDataOpen: false,
                      ),
                    );
                  },
                ),
              ),
            );
          }),
        ],
        if (doctors.isNotEmpty) ...[
          _SectionLabel(
            isDark: isDark,
            primary: primary,
            icon: Icons.badge_outlined,
            label: context.tr(AppStrings.doctors),
            count: doctors.length,
          ),
          SizedBox(height: 10.h),
          _group(isDark, [
            for (final doctor in doctors)
              SearchDoctorRow(
                doctor: doctor,
                onTap: () => onOpenDoctor(doctor),
              ),
          ]),
          SizedBox(height: 16.h),
        ],
        if (doses.isNotEmpty) ...[
          _SectionLabel(
            isDark: isDark,
            primary: primary,
            icon: Icons.medication_liquid_outlined,
            label: context.tr(AppStrings.doses),
            count: doses.length,
          ),
          SizedBox(height: 10.h),
          _group(isDark, [
            for (final dose in doses)
              SearchDoseRow(dose: dose, onChanged: onDosesChanged),
          ]),
          SizedBox(height: 10.h),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AddOwnDoseButton(text: searched, onChanged: onDosesChanged),
          ),
        ],
      ],
    );
  }

  static Widget _group(bool isDark, List<Widget> rows) => Container(
        decoration: HomeDashboardDecor.card(isDark).copyWith(
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: rows),
      );
}

class _SectionLabel extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final IconData icon;
  final String label;
  final int count;

  const _SectionLabel({
    required this.isDark,
    required this.primary,
    required this.icon,
    required this.label,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16.sp, color: primary),
        SizedBox(width: 6.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w800,
            color: HomeDashboardColors.title(isDark),
          ),
        ),
        SizedBox(width: 8.w),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2),
          decoration: BoxDecoration(
            color: primary.withOpacity(isDark ? 0.2 : 0.12),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              fontSize: 10.5.sp,
              fontWeight: FontWeight.w800,
              color: primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _StaggeredItem extends StatefulWidget {
  final int index;
  final Widget child;

  const _StaggeredItem({
    required this.index,
    required this.child,
  });

  @override
  State<_StaggeredItem> createState() => _StaggeredItemState();
}

class _StaggeredItemState extends State<_StaggeredItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    final delay = (widget.index.clamp(0, 8) * 45);
    Future.delayed(Duration(milliseconds: delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}
