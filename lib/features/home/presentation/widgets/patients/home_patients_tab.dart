import 'package:egy_akin/features/v4_research/data/my_research_api.dart';
import 'package:egy_akin/features/v4_home/home_v4_navigation.dart';
import 'package:egy_akin/features/home/presentation/widgets/start/nothing_yet.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/patients_header.dart';
import 'package:egy_akin/features/all_doctors_patients/data/models/get_filters_options_model_response.dart';
import 'package:egy_akin/features/all_doctors_patients/data/models/patient_sort_models.dart';
import 'package:egy_akin/features/all_doctors_patients/domain/patient_filter_text.dart';
import 'package:egy_akin/features/all_doctors_patients/presentation/cubit/all_doctors_patients_state.dart';
import 'package:egy_akin/features/all_doctors_patients/presentation/pages/widgets/build_filter_widget.dart';
import 'package:egy_akin/features/all_doctors_patients/presentation/pages/widgets/build_patient_sort_sheet.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/home_patient_widgets.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/home_patients_loading.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/patients_list_header.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/patients_collapsing_header.dart';
import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/desktop/desktop_patients_list.dart';
import 'package:egy_akin/features/marked_patients/presentation/cubit/marked_patients_cubit.dart';
import 'package:egy_akin/features/marked_patients/presentation/cubit/marked_patients_state.dart';
import 'package:egy_akin/injection_container.dart' as di;
import 'package:egy_akin/features/v4_case_team/presentation/case_requests_notice.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:egy_akin/features/v4_research/data/research_api.dart';
import 'package:egy_akin/features/v4_research/presentation/spss_export_sheet.dart';

import '../../../../../exports.dart';

class HomePatientsTab extends StatefulWidget {
  final HomeCubit cubit;

  /// Draws the Patients title over the list, as the home tab needs.
  final bool withTitle;

  const HomePatientsTab({
    super.key,
    required this.cubit,
    this.withTitle = false,
  });

  @override
  State<HomePatientsTab> createState() => _HomePatientsTabState();
}

class _HomePatientsTabState extends State<HomePatientsTab> {
  bool _showMyPatients = true;

  /// Counts pulls to refresh: the notice about case requests asks again.
  int _refreshes = 0;

  /// Desktop only: the Marked tab is showing.
  bool _showMarked = false;
  bool _usingFilteredResults = false;
  bool _preparingFilters = false;
  bool _isSorting = false;
  bool _allPatientsLoaded = false;
  bool _myPatientsLoaded = false;
  int _lastHandledWithoutOutcomeSignal = 0;
  int _lastHandledDraftsSignal = 0;
  late final AllDoctorsPatientsCubit _filterCubit;
  late final CurrentDoctorPatientsCubit _myPatientsCubit;
  late final ScrollController _myScrollController;
  late final ScrollController _allScrollController;

  /// App-wide marked list (never closed here), fetched on first visit to
  /// the Marked tab.
  MarkedPatientsCubit? _markedCubit;

  /// Scroll distance before the header and the bottom bar react.
  static const double _chromeThreshold = 40;
  static const double _chromeNearTop = 48;
  double _chromeScroll = 0;
  double _chromeInset = 0;

  static const String _finalSubmitFilterId = '9901';
  static const String _outcomeFilterId = '9902';

  bool get _canViewAllPatients =>
      PermissionHelper.canPermission(AppPermissions.viewAllPatients);

  bool get _showMyOnly => !_canViewAllPatients || _showMyPatients;

  ScrollController get _activeScrollController =>
      _showMyOnly ? _myScrollController : _allScrollController;

  @override
  void initState() {
    super.initState();
    _filterCubit = sl<AllDoctorsPatientsCubit>();
    _myPatientsCubit = sl<CurrentDoctorPatientsCubit>();
    _myScrollController = ScrollController()..addListener(_onScroll);
    _allScrollController = ScrollController()..addListener(_onScroll);
    widget.cubit.withoutOutcomeFilterSignal
        .addListener(_onWithoutOutcomeFilterRequested);
    widget.cubit.draftsFilterSignal.addListener(_onDraftsFilterRequested);
    widget.cubit.patientsSignal.addListener(_onPatientsChanged);
    widget.cubit.markedTabSignal.addListener(_onMarkedRequested);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Prefer an explicit home-section filter request over a normal load.
      final draftsSignal = widget.cubit.draftsFilterSignal.value;
      final outcomeSignal = widget.cubit.withoutOutcomeFilterSignal.value;
      if (draftsSignal > 0 && draftsSignal != _lastHandledDraftsSignal) {
        _onDraftsFilterRequested();
      } else if (outcomeSignal > 0 &&
          outcomeSignal != _lastHandledWithoutOutcomeSignal) {
        _onWithoutOutcomeFilterRequested();
      } else {
        _loadMyPatients();
      }
      _onMarkedRequested();
    });
  }

  /// From the side menu, also while this page is already open.
  void _onMarkedRequested() {
    final marked = widget.cubit.markedTabSignal.value;
    if (marked == null || !mounted) return;
    widget.cubit.markedTabSignal.value = null;
    if (marked) {
      if (context.isDesktopLayout) _onDesktopScope(DesktopPatientScope.marked);
    } else if (_showMarked) {
      setState(() => _showMarked = false);
    }
  }

  @override
  void dispose() {
    widget.cubit.markedTabSignal.removeListener(_onMarkedRequested);
    widget.cubit.withoutOutcomeFilterSignal
        .removeListener(_onWithoutOutcomeFilterRequested);
    widget.cubit.draftsFilterSignal.removeListener(_onDraftsFilterRequested);
    widget.cubit.patientsSignal.removeListener(_onPatientsChanged);
    _myScrollController.removeListener(_onScroll);
    _allScrollController.removeListener(_onScroll);
    _myScrollController.dispose();
    _allScrollController.dispose();
    _filterCubit.close();
    _myPatientsCubit.close();
    super.dispose();
  }

  void _onWithoutOutcomeFilterRequested() {
    if (!mounted) return;
    final signal = widget.cubit.withoutOutcomeFilterSignal.value;
    if (signal <= 0 || signal == _lastHandledWithoutOutcomeSignal) return;
    _lastHandledWithoutOutcomeSignal = signal;
    _applyPendingOutcomeFilter();
  }

  void _onDraftsFilterRequested() {
    if (!mounted) return;
    final signal = widget.cubit.draftsFilterSignal.value;
    if (signal <= 0 || signal == _lastHandledDraftsSignal) return;
    _lastHandledDraftsSignal = signal;
    _applyDraftsFilter();
  }

  /// Body: {"9901":"Yes","9902":"No","only_my_patients":"true","page":"1"}
  Future<void> _applyPendingOutcomeFilter() async {
    if (_filterCubit.isClosed) return;

    _filterCubit.resetFormData();
    _filterCubit.isApplyFilterDone = false;
    _filterCubit.totalPatientInFilter = 0;
    _filterCubit.isLastPageFilter = false;
    _filterCubit.currentPageInFilter = 1;
    _filterCubit.isLoadingMoreForScrollForFilter = false;
    _filterCubit.formData[_finalSubmitFilterId] = 'Yes';
    _filterCubit.formData[_outcomeFilterId] = 'No';

    setState(() {
      _showMyPatients = true;
      _showMarked = false;
      _usingFilteredResults = true;
    });

    await _filterCubit.applyPatientFilters('true');
  }

  /// Body: {"9901":"No","only_my_patients":"true","page":"1"}
  /// Drafts = unfinished patients (final submit is No).
  Future<void> _applyDraftsFilter() async {
    if (_filterCubit.isClosed) return;

    _filterCubit.resetFormData();
    _filterCubit.isApplyFilterDone = false;
    _filterCubit.totalPatientInFilter = 0;
    _filterCubit.isLastPageFilter = false;
    _filterCubit.currentPageInFilter = 1;
    _filterCubit.isLoadingMoreForScrollForFilter = false;
    _filterCubit.formData[_finalSubmitFilterId] = 'No';

    setState(() {
      _showMyPatients = true;
      _showMarked = false;
      _usingFilteredResults = true;
    });

    await _filterCubit.applyPatientFilters('true');
  }

  void _setChromeHidden(bool hidden) {
    _chromeScroll = 0;
    if (!mounted || widget.cubit.isClosed) return;
    if (widget.cubit.tabsController.index != widget.cubit.patientsTabIndex) {
      return;
    }
    widget.cubit.setHideFloatingNavBar(hidden);
  }

  bool get _loadingMore =>
      _filterCubit.isLoadingMoreForScrollForFilter ||
      _filterCubit.isLoadingMoreForScroll ||
      _myPatientsCubit.isLoadingMoreForScroll;

  /// Hides the header and the bottom bar on the way down the list and
  /// brings them back on the way up, as Community does.
  bool _onChromeScroll(ScrollNotification notification) {
    final metrics = notification.metrics;
    if (notification.depth != 0 || metrics.axis != Axis.vertical) {
      return false;
    }
    if (notification is ScrollEndNotification) {
      _chromeScroll = 0;
      return false;
    }
    if (notification is! ScrollUpdateNotification) return false;

    final delta = notification.scrollDelta ?? 0;
    if (metrics.pixels <= _chromeNearTop) {
      _setChromeHidden(false);
      return false;
    }
    // The bounce at the end of the list is not a way back up.
    if (metrics.outOfRange || delta.abs() < 1) return false;
    // Nor are the small jumps of loading more near the end.
    if (delta < 0 &&
        notification.dragDetails == null &&
        (_loadingMore ||
            (metrics.maxScrollExtent - metrics.pixels < 420 &&
                delta.abs() < 90))) {
      return false;
    }
    if (_chromeScroll != 0 && _chromeScroll.sign != delta.sign) {
      _chromeScroll = 0;
    }
    _chromeScroll += delta;
    if (_chromeScroll > _chromeThreshold) {
      // A short list would leave an empty band under the hidden header.
      if (metrics.pixels > _chromeInset ||
          metrics.maxScrollExtent > _chromeInset + 200) {
        _setChromeHidden(true);
      }
    } else if (_chromeScroll < -_chromeThreshold) {
      _setChromeHidden(false);
    }
    return false;
  }

  void _onScroll() {
    final controller = _activeScrollController;
    if (!controller.hasClients) return;

    final position = controller.position;
    if (!position.hasContentDimensions) return;

    // Pull-to-refresh / top overscroll must not trigger pagination.
    if (position.pixels <= 0 || position.maxScrollExtent <= 0) return;

    const threshold = 200.0;
    if (position.maxScrollExtent - position.pixels > threshold) return;
    _loadNextPage();
  }

  /// Next page of the list on screen (scroll on phones, Load more on
  /// desktop).
  void _loadNextPage() {
    if (_showMarked) {
      final marked = _markedCubit;
      if (marked == null || marked.isClosed) return;
      marked.loadMoreMarkedPatients();
      return;
    }

    if (_usingFilteredResults) {
      if (_filterCubit.isClosed) return;
      if (_filterCubit.isLastPageFilter) return;
      if (_filterCubit.isLoadingMoreForScrollForFilter) return;
      _filterCubit.isLoadingMoreForScrollForFilter = true;
      _filterCubit.applyPatientFiltersLoadMore();
      return;
    }

    if (_showMyOnly) {
      if (_myPatientsCubit.isClosed) return;
      if (_myPatientsCubit.isLastPage) return;
      if (_myPatientsCubit.isLoadingMoreForScroll) return;
      _myPatientsCubit.isLoadingMoreForScroll = true;
      _myPatientsCubit.loadMorePatients();
      return;
    }

    if (_filterCubit.isClosed) return;
    if (_filterCubit.isLastPage) return;
    if (_filterCubit.isLoadingMoreForScroll) return;
    _filterCubit.isLoadingMoreForScroll = true;
    _filterCubit.loadMorePatients();
  }

  /// Read again without the grey placeholders; the other list when it opens.
  void _onPatientsChanged() {
    if (!mounted) return;
    if (_usingFilteredResults) {
      _myPatientsLoaded = false;
      _allPatientsLoaded = false;
      unawaited(
        _filterCubit.applyPatientFilters(_showMyOnly ? 'true' : 'false'),
      );
    } else if (_showMyOnly) {
      _allPatientsLoaded = false;
      unawaited(_loadMyPatients(force: true, showLoading: false));
    } else {
      _myPatientsLoaded = false;
      unawaited(_loadAllPatients(force: true, showLoading: false));
    }
  }

  Future<void> _onRefreshMyPatients() async {
    setState(() => _refreshes++);
    if (_usingFilteredResults && _showMyOnly) {
      await _filterCubit.applyPatientFilters('true');
      if (mounted) setState(() {});
      return;
    }
    if (!_myPatientsCubit.isClosed) {
      _myPatientsCubit.isLoadingMoreForScroll = false;
    }
    await _loadMyPatients(force: true, showLoading: true);
    if (mounted) setState(() {});
  }

  Future<void> _onRefreshAllPatients() async {
    if (!_canViewAllPatients) {
      await _onRefreshMyPatients();
      return;
    }
    if (_usingFilteredResults && !_showMyOnly) {
      await _filterCubit.applyPatientFilters('false');
      if (mounted) setState(() {});
      return;
    }
    if (!_filterCubit.isClosed) {
      _filterCubit.isLoadingMoreForScroll = false;
    }
    await _loadAllPatients(force: true, showLoading: true);
    if (mounted) setState(() {});
  }

  void _resetFilterFlags() {
    _filterCubit.resetFormData();
    _filterCubit.isApplyFilterDone = false;
    _filterCubit.totalPatientInFilter = 0;
    _filterCubit.isLastPageFilter = false;
    _filterCubit.currentPageInFilter = 1;
    _filterCubit.isLoadingMoreForScrollForFilter = false;
  }

  Future<void> _loadAllPatients({
    bool force = false,
    bool showLoading = true,
  }) async {
    if (_filterCubit.isClosed) return;
    if (!force && _allPatientsLoaded) return;

    await _filterCubit.getCurrentDoctorPatients(showLoading: showLoading);
    if (!mounted || _filterCubit.isClosed) return;

    final ok = _filterCubit.state.maybeWhen(
      loaded: (_, __, ___, ____, _____, ______, _______, ________) => true,
      orElse: () => false,
    );
    if (ok) {
      setState(() => _allPatientsLoaded = true);
    }
  }

  Future<void> _loadMyPatients({
    bool force = false,
    bool showLoading = true,
  }) async {
    if (_myPatientsCubit.isClosed) return;
    if (!force && _myPatientsLoaded) return;

    await _myPatientsCubit.getCurrentDoctorPatients(showLoading: showLoading);
    if (!mounted || _myPatientsCubit.isClosed) return;

    final ok = _myPatientsCubit.state.maybeWhen(
      loaded: (_, __, ___, ____, _____, ______, _______, ________, _________,
              __________) =>
          true,
      orElse: () => false,
    );
    if (ok) {
      setState(() => _myPatientsLoaded = true);
    }
  }

  void _clearFilters() {
    final wasFiltered = _usingFilteredResults;
    _resetFilterFlags();
    setState(() {
      _usingFilteredResults = false;
    });
    if (!wasFiltered) return;
    if (_showMyOnly) {
      _loadMyPatients(force: true);
    } else {
      _loadAllPatients(force: true);
    }
  }

  void _onToggleChanged(bool showMyPatients) {
    if (_showMarked) {
      _onDesktopScope(
        showMyPatients ? DesktopPatientScope.my : DesktopPatientScope.all,
      );
      return;
    }
    if (!_canViewAllPatients) return;
    if (showMyPatients == _showMyPatients) return;
    _setChromeHidden(false);
    final wasFiltered = _usingFilteredResults;
    _resetFilterFlags();
    setState(() {
      _usingFilteredResults = false;
      _showMyPatients = showMyPatients;
    });
    if (showMyPatients) {
      _loadMyPatients(force: wasFiltered || !_myPatientsLoaded);
    } else {
      _loadAllPatients(force: wasFiltered || !_allPatientsLoaded);
    }
  }

  void _openPatientSections(PatientHomeDataModel patient) {
    final homeData = widget.cubit.homeDataModel;
    final patientId = patient.id?.toString();
    if (patientId == null || patientId.isEmpty) return;

    navigatorKey.currentState?.pushNamed(
      AppRoutes.patientSections,
      arguments: AppRoutesArgs.patientSectionsRouteArguments(
        patientId: patientId,
        currentDoctorModel: widget.cubit.currentDoctorModel,
        currentDoctorPoints: int.tryParse(homeData.scoreValue ?? '0') ?? 0,
        currentDoctorRole: homeData.role.toString(),
        homeDataModel: homeData,
        isAllDataOpen: _canViewAllPatients && !_showMyOnly && !_showMarked,
      ),
    );
  }

  /// v4: at the section to fill next, as on Home.
  void _resumeDraft(PatientHomeDataModel patient) {
    final next = patient.nextSection?.id;
    if (!PatientApiSwitch.useV4 || next == null || patient.missingCount == 0) {
      _openPatientSections(patient);
      return;
    }
    unawaited(
      HomeV4Navigation(
        homeCubit: widget.cubit,
        doctor: widget.cubit.currentDoctorModel,
        homeData: widget.cubit.homeDataModel,
      ).openPlace(AnswerPlace(patientId: '${patient.id}', sectionId: '$next')),
    );
  }

  void _openOutcome(PatientHomeDataModel patient) {
    final homeData = widget.cubit.homeDataModel;
    final patientId = patient.id?.toString();
    if (patientId == null || patientId.isEmpty) return;

    navigatorKey.currentState?.pushNamed(
      AppRoutes.outcome,
      arguments: AppRoutesArgs.outcomeRouteArgs(
        verified: homeData.verified ?? false,
        outcomeStatus: patient.sections?.outcomeStatus ?? false,
        patientName: patient.name?.toString() ?? '',
        patientId: patientId,
        currentDoctorModel: widget.cubit.currentDoctorModel,
        doctorId: patient.doctor?.id?.toString() ??
            widget.cubit.currentDoctorModel.id.toString(),
        isSyndicateCardRequired: homeData.isSyndicateCardRequired ?? '',
        homeDataModel: homeData,
        currentDoctorPoints: int.tryParse(homeData.scoreValue ?? '0') ?? 0,
        currentDoctorRole: homeData.role.toString(),
      ),
    );
  }

  void _openComments(PatientHomeDataModel patient) {
    final homeData = widget.cubit.homeDataModel;
    final patientId = patient.id?.toString();
    if (patientId == null || patientId.isEmpty) return;

    navigatorKey.currentState?.pushNamed(
      AppRoutes.comments,
      arguments: AppRoutesArgs.patientCommentsRouteArgs(
        patientId: patientId,
        currentDoctorModel: widget.cubit.currentDoctorModel,
        verified: homeData.verified ?? false,
        patientName: patient.name?.toString() ?? '',
        currentDoctorPoints: int.tryParse(homeData.scoreValue ?? '0') ?? 0,
        homeDataModel: homeData,
        isSyndicateCardRequired: homeData.isSyndicateCardRequired ?? '',
        currentDoctorRole: homeData.role.toString(),
      ),
    );
  }

  Future<void> _openDoctorProfile(PatientHomeDataModel patient) async {
    final doctorId = patient.doctor?.id?.toString();
    if (doctorId == null || doctorId.isEmpty) return;

    final homeData = widget.cubit.homeDataModel;
    final currentDoctor = widget.cubit.currentDoctorModel;
    final isOwnProfile = currentDoctor.id.toString() == doctorId;

    final hasPermission = await PermissionHelper.hasPermission(
      AppPermissions.viewDoctorProfile,
    );

    if (!mounted) return;

    if (!hasPermission && !isOwnProfile) {
      showCustomDialog(
        context: context,
        title: context.tr(AppStrings.attention),
        description: context.tr(
          AppStrings.youDontHavePermissionToViewDoctorProfiles,
        ),
        coloredButtonText: context.tr(AppStrings.ok),
        coloredButtonOnTap: () => navigatorKey.currentState?.pop(),
        isNoColorShow: false,
      );
      return;
    }

    navigatorKey.currentState?.pushNamed(
      AppRoutes.doctorInfoView,
      arguments: AppRoutesArgs.doctorInfoViewRouteArgs(
        doctorId: doctorId,
        currentDoctorModel: currentDoctor,
        isSyndicateCardRequired: homeData.isSyndicateCardRequired ?? '',
        accountVerification: homeData.verified ?? false,
        currentDoctorRole: homeData.role.toString(),
        currentDoctorPoints: int.tryParse(homeData.scoreValue ?? '0') ?? 0,
        homeDataModel: homeData,
        initialIndex: 0,
        isNavigateToTheButtonOfInformationTab: false,
      ),
    );
  }

  /// Sort options and the current choice for the list on screen, loading
  /// the first page when the options are not known yet.
  Future<({
    List<SortOptionModelResponse> options,
    String? key,
    String? direction,
  })?> _sortState() async {
    final useFilterCubit = _usingFilteredResults || !_showMyOnly;
    if (useFilterCubit) {
      if (_filterCubit.sortOptions.isEmpty && !_usingFilteredResults) {
        await _filterCubit.getCurrentDoctorPatients(showLoading: false);
      }
      return (
        options: _filterCubit.sortOptions,
        key: _filterCubit.selectedSort,
        direction: _filterCubit.selectedDirection,
      );
    }
    if (_myPatientsCubit.sortOptions.isEmpty) {
      await _myPatientsCubit.getCurrentDoctorPatients(showLoading: false);
    }
    return (
      options: _myPatientsCubit.sortOptions,
      key: _myPatientsCubit.selectedSort,
      direction: _myPatientsCubit.selectedDirection,
    );
  }

  Future<void> _applySort(String key, String direction, {required bool isMy}) async {
    if (!mounted) return;
    setState(() => _isSorting = true);
    try {
      if (_usingFilteredResults) {
        _filterCubit.selectedSort = key;
        _filterCubit.selectedDirection = direction;
        await _filterCubit.applyPatientFilters(isMy ? 'true' : 'false');
      } else if (isMy) {
        await _myPatientsCubit.changeSort(key, direction);
      } else {
        await _filterCubit.changeSort(key, direction);
      }
    } finally {
      if (mounted) setState(() => _isSorting = false);
    }
  }

  Future<void> _openSort() async {
    final sort = await _sortState();
    if (!mounted) return;
    final options = sort?.options ?? const <SortOptionModelResponse>[];
    if (options.isEmpty) {
      customSnackBar(
        context: context,
        message: context.tr(AppStrings.somethingWentWrong),
      );
      return;
    }

    final isMy = _showMyOnly;
    showCustomBottomSheet(
      context: context,
      heightFactor: 0.64,
      builder: (sheetContext) {
        return BuildPatientSortSheet(
          options: List<SortOptionModelResponse>.from(options),
          selectedKey: sort?.key,
          selectedDirection: sort?.direction,
          onApply: (selection) =>
              _applySort(selection.key, selection.direction, isMy: isMy),
        );
      },
    );
  }

  /// Desktop: the sort fields and directions as a menu under the button.
  Future<void> _openSortMenu(BuildContext anchor) async {
    final sort = await _sortState();
    if (!mounted || !anchor.mounted) return;
    final options = sort?.options ?? const <SortOptionModelResponse>[];
    if (options.isEmpty) {
      customSnackBar(
        context: context,
        message: context.tr(AppStrings.somethingWentWrong),
      );
      return;
    }
    final currentKey = sort?.key;
    final currentDirection = sort?.direction ?? 'desc';
    final isMy = _showMyOnly;
    final picked = await showAppMenu<String>(
      context: context,
      anchor: anchor,
      items: [
        for (final option in options)
          if ((option.key ?? '').isNotEmpty)
            AppMenuItem(
              value: 'key:${option.key}',
              label: patientSortOptionLabel(context, option),
              checked: option.key == currentKey,
            ),
        AppMenuItem(
          value: 'dir:asc',
          label: context.tr(AppStrings.ascending),
          icon: Icons.arrow_upward_rounded,
          checked: currentDirection == 'asc',
          dividerBefore: true,
        ),
        AppMenuItem(
          value: 'dir:desc',
          label: context.tr(AppStrings.descending),
          icon: Icons.arrow_downward_rounded,
          checked: currentDirection == 'desc',
        ),
      ],
    );
    if (picked == null || !mounted) return;
    if (picked.startsWith('key:')) {
      final key = picked.substring(4);
      final option = options.firstWhere((o) => o.key == key);
      final direction = key == currentKey
          ? currentDirection
          : (option.defaultDirection ?? currentDirection);
      await _applySort(key, direction, isMy: isMy);
    } else {
      final key = currentKey ?? options.first.key;
      if (key == null) return;
      await _applySort(key, picked.substring(4), isMy: isMy);
    }
  }

  Future<void> _openFilter() async {
    if (_preparingFilters) return;

    final hasFilters =
        (_filterCubit.filtersOptions.data?.isNotEmpty ?? false) ||
            _filterCubit.state.maybeWhen(
              loaded: (response, _, __, ___, ____, _____, ______, _______) =>
                  response.filters?.isNotEmpty ?? false,
              orElse: () => false,
            );

    if (!hasFilters) {
      setState(() => _preparingFilters = true);
      final ok = await _filterCubit.prefetchFilterOptions();
      if (!mounted) return;
      setState(() => _preparingFilters = false);

      if (!ok) {
        customSnackBar(
          context: context,
          message: context.tr(AppStrings.somethingWentWrong),
        );
        return;
      }
    }

    if (!mounted) return;

    final filters = _filterCubit.filtersOptions.data ??
        _filterCubit.state.maybeWhen(
          loaded: (response, _, __, ___, ____, _____, ______, _______) =>
              response.filters,
          orElse: () => null,
        );

    Widget filterWidget(BuildContext sheetContext) {
      return BlocProvider<AllDoctorsPatientsCubit>.value(
        value: _filterCubit,
        child: BuildFilterWidget(
          filters: filters,
          cubit: _filterCubit,
          isCurrentDoctor: _showMyOnly,
          onReset: _clearFilters,
        ),
      );
    }

    // Desktop: the same filter form as a panel on the end edge.
    if (context.isDesktopLayout) {
      await showAppSidePanel<void>(
        context: context,
        width: 440,
        builder: filterWidget,
      );
      if (mounted) setState(() {});
      return;
    }

    showCustomBottomSheet(
      context: context,
      isFilter: true,
      builder: filterWidget,
    );
  }

  Future<void> _openExportedFile(String fileUrl) async {
    try {
      final uri = Uri.parse(fileUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else if (mounted) {
        customSnackBar(
          context: context,
          message: context.tr(AppStrings.cannotOpenUrl),
        );
      }
    } catch (_) {
      if (mounted) {
        customSnackBar(
          context: context,
          message: context.tr(AppStrings.errorOpeningFile),
        );
      }
    } finally {
      if (!_filterCubit.isClosed) {
        _filterCubit.resetExportState();
      }
    }
  }

  /// v4 only: own cases as an SPSS package (spec 5.4), next to today's
  /// export. Null on v3, so nothing changes there.
  VoidCallback? get _spssExport =>
      PatientApiSwitch.useV4 &&
              di.sl.isRegistered<ResearchApi>() &&
              // Own patients only: nothing to put in the file without any.
              (int.tryParse(widget.cubit.homeDataModel.doctorPatientCount ?? '') ??
                      1) >
                  0
          ? () => showSpssExportSheet(
                context,
                di.sl<ResearchApi>(),
                filters: _filterSheet,
                filteredCount: _filterCubit.totalPatientInFilter,
              )
          : null;

  void _downloadPatients() {
    if (_filterCubit.isClosed) return;
    _filterCubit.exportFilteredPatients(_showMyOnly);
  }

  bool get _canExport {
    return PermissionHelper.canPermission(
          AppPermissions.exportFilteredPatients,
        ) ||
        PermissionHelper.canPermission(
          AppPermissions.viewExportPatientsButtonInAllPatientsForAdmin,
        );
  }

  List<PatientHomeDataModel> _patientsFromFilterState() {
    return _filterCubit.state.maybeWhen(
      loaded: (response, _, __, ___, ____, _____, ______, _______) =>
          response.data?.data ?? const <PatientHomeDataModel>[],
      orElse: () => const <PatientHomeDataModel>[],
    );
  }

  List<PatientHomeDataModel> _patientsFromMyState() {
    return _myPatientsCubit.state.maybeWhen(
      loaded: (response, _, __, ___, ____, _____, ______, _______, ________,
              _________) =>
          response.data?.data ?? const <PatientHomeDataModel>[],
      orElse: () => const <PatientHomeDataModel>[],
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AllDoctorsPatientsCubit>.value(value: _filterCubit),
        BlocProvider<CurrentDoctorPatientsCubit>.value(value: _myPatientsCubit),
      ],
      child: BlocConsumer<AllDoctorsPatientsCubit, AllDoctorsPatientsState>(
        listener: (context, state) {
          state.maybeWhen(
            orElse: () {},
            error: (message) {
              if (message.isNotEmpty) {
                customSnackBar(context: context, message: message);
              }
            },
            loaded: (
              response,
              isSeeMore,
              message,
              isApplyFilterLoading,
              isApplyFilterLoaded,
              isExportLoading,
              isExportLoaded,
              fileUrl,
            ) {
              if (message.isNotEmpty) {
                customSnackBar(context: context, message: message);
              }
              if (isApplyFilterLoaded && _filterCubit.isApplyFilterDone) {
                setState(() {
                  _usingFilteredResults = true;
                });
              }
              if (!_showMyPatients && !_filterCubit.isApplyFilterDone) {
                _allPatientsLoaded = true;
              }
              if (isExportLoaded && fileUrl != null && fileUrl.isNotEmpty) {
                _openExportedFile(fileUrl);
              }
            },
          );
        },
        builder: (context, filterState) {
          return BlocConsumer<CurrentDoctorPatientsCubit,
              CurrentDoctorPatientsState>(
            listener: (context, state) {
              state.maybeWhen(
                orElse: () {},
                error: (message) {
                  if (message.isNotEmpty) {
                    customSnackBar(context: context, message: message);
                  }
                },
                loaded: (
                  response,
                  isSeeMore,
                  message,
                  isApplyFilterLoading,
                  isApplyFilterLoaded,
                  isExportLoading,
                  isExportLoaded,
                  fileUrl,
                  filters,
                  totalPatientInFilter,
                ) {
                  if (message.isNotEmpty) {
                    customSnackBar(context: context, message: message);
                  }
                  if (_showMyPatients && !_usingFilteredResults) {
                    _myPatientsLoaded = true;
                  }
                },
              );
            },
            builder: (context, myState) {
              return BlocBuilder<ThemeBloc, ThemeState>(
                builder: (context, themeState) {
                  final isDark =
                      themeState is ThemeLoaded && themeState.isDarkMode;
                  final primary = HomeDashboardColors.primary(isDark);

                  final isApplyFilterLoading = filterState.maybeWhen(
                    loading: () => true,
                    loaded:
                        (_, __, ___, loading, ____, _____, ______, _______) =>
                            loading,
                    orElse: () => false,
                  );

                  final isExportLoading = filterState.maybeWhen(
                    loaded:
                        (_, __, ___, ____, _____, loading, ______, _______) =>
                            loading,
                    orElse: () => false,
                  );

                  final filterSeeMore = filterState.maybeWhen(
                    loaded:
                        (_, seeMore, __, ___, ____, _____, ______, _______) =>
                            seeMore,
                    orElse: () => false,
                  );

                  final mySeeMore = myState.maybeWhen(
                    loaded: (_, seeMore, __, ___, ____, _____, ______, _______,
                            ________, _________) =>
                        seeMore,
                    orElse: () => false,
                  );

                  final isLoadingMyPatients = _showMyOnly &&
                      !_usingFilteredResults &&
                      myState.maybeWhen(
                        loading: () => true,
                        orElse: () => false,
                      );

                  final isLoadingFilteredMyPatients = _showMyOnly &&
                      _usingFilteredResults &&
                      isApplyFilterLoading;

                  final isLoadingAllPatients = _canViewAllPatients &&
                      !_showMyOnly &&
                      !_usingFilteredResults &&
                      filterState.maybeWhen(
                        loading: () => true,
                        orElse: () => false,
                      );

                  final filteredPatients = _patientsFromFilterState();
                  final myApiPatients = _patientsFromMyState();
                  final allApiPatients = filteredPatients;

                  final homeMyCount = int.tryParse(
                        widget.cubit.homeDataModel.doctorPatientCount ?? '',
                      ) ??
                      0;
                  final homeAllCount = int.tryParse(
                        widget.cubit.homeDataModel.allPatientCount ?? '',
                      ) ??
                      0;

                  final myApiTotal = myState.maybeWhen(
                    loaded: (response, _, __, ___, ____, _____, ______, _______,
                            ________, _________) =>
                        response.data?.total ??
                        int.tryParse(response.patientCount ?? ''),
                    orElse: () => null,
                  );
                  final allApiTotal = filterState.maybeWhen(
                    loaded:
                        (response, _, __, ___, ____, _____, ______, _______) =>
                            response.data?.total ??
                            int.tryParse(response.patientCount ?? ''),
                    orElse: () => null,
                  );

                  // Toggle badges prefer home totals; list header can use
                  // filter/API totals when a filter is active.
                  final v4 = PatientApiSwitch.useV4;
                  final myCount = v4 && myApiTotal != null
                      ? myApiTotal
                      : homeMyCount > 0
                      ? homeMyCount
                      : (myApiTotal ?? myApiPatients.length);
                  final allCount =
                      v4 && allApiTotal != null && !_usingFilteredResults
                      ? allApiTotal
                      : homeAllCount > 0
                      ? homeAllCount
                      : (allApiTotal ?? allApiPatients.length);

                  final patients = _usingFilteredResults
                      ? filteredPatients
                      : (_showMyOnly ? myApiPatients : allApiPatients);

                  final selectedLabel = _showMyOnly
                      ? context.tr(AppStrings.myPatients)
                      : context.tr(AppStrings.allPatients);

                  final showClearFilters = _usingFilteredResults;
                  final showDownloadButton = patients.isNotEmpty &&
                      showsPatientsDownload(
                        canExport: _canExport,
                        myPatients: _showMyOnly,
                        filtered: _usingFilteredResults,
                        role: widget.cubit.homeDataModel.role,
                      );
                  final isPendingOutcomeFilter = _usingFilteredResults &&
                      _filterCubit.formData[_finalSubmitFilterId] == 'Yes' &&
                      _filterCubit.formData[_outcomeFilterId] == 'No';
                  final isDraftsFilter = _usingFilteredResults &&
                      _filterCubit.formData[_finalSubmitFilterId] == 'No' &&
                      (_filterCubit.formData[_outcomeFilterId] == null ||
                          _filterCubit.formData[_outcomeFilterId]!
                              .toString()
                              .isEmpty);
                  final pendingOutcomeHomeCount = int.tryParse(
                        widget.cubit.homeDataModel.pendingOutcomeCount ?? '',
                      ) ??
                      0;
                  final draftsHomeCount = int.tryParse(
                        widget.cubit.homeDataModel.draftCount ?? '',
                      ) ??
                      0;

                  // Prefer filter total when ready. For pending-outcomes / drafts,
                  // use home counts until then — never flash page size.
                  final int? selectedCount;
                  if (_usingFilteredResults) {
                    if (_filterCubit.totalPatientInFilter > 0) {
                      selectedCount = _filterCubit.totalPatientInFilter;
                    } else if (isPendingOutcomeFilter &&
                        pendingOutcomeHomeCount > 0) {
                      selectedCount = pendingOutcomeHomeCount;
                    } else if (isDraftsFilter && draftsHomeCount > 0) {
                      selectedCount = draftsHomeCount;
                    } else if (isApplyFilterLoading) {
                      selectedCount = null;
                    } else {
                      selectedCount = filteredPatients.length;
                    }
                  } else {
                    selectedCount = _showMyOnly ? myCount : allCount;
                  }

                  // Nothing to search, sort or filter in an empty list.
                  final nothingYet = patients.isEmpty &&
                      !_usingFilteredResults &&
                      (selectedCount ?? 0) == 0;

                  final filterChips = _filterChips();

                  final showLoadMoreFooter = _usingFilteredResults
                      ? filterSeeMore
                      : (_showMyOnly ? mySeeMore : filterSeeMore);

                  if (context.isDesktopLayout) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CaseRequestsNotice(
                          key: ValueKey('requests-$_refreshes'),
                          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                        ),
                        Expanded(
                          child: _buildDesktop(
                              context,
                              patients: patients,
                              myCount: myCount,
                              allCount: allCount,
                              selectedCount: selectedCount,
                              isLoading: _isSorting ||
                                  isLoadingMyPatients ||
                                  isLoadingFilteredMyPatients ||
                                  isLoadingAllPatients ||
                                  (_usingFilteredResults && isApplyFilterLoading),
                              hasMore: showLoadMoreFooter ||
                                  (_usingFilteredResults
                                      ? !_filterCubit.isLastPageFilter
                                      : (_showMyOnly
                                          ? !_myPatientsCubit.isLastPage
                                          : !_filterCubit.isLastPage)),
                              isLoadingMore: showLoadMoreFooter,
                              showExport: showDownloadButton,
                              isExportLoading: isExportLoading,
                              isFilterBusy: _preparingFilters || isApplyFilterLoading,
                          ),
                        ),
                      ],
                    );
                  }

                  // Without a list there is nothing to scroll back up.
                  if (patients.isEmpty &&
                      widget.cubit.hideFloatingNavBar.value) {
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => _setChromeHidden(false),
                    );
                  }

                  final scaffold = HomeDashboardColors.scaffold(isDark);
                  return Material(
                    color: scaffold,
                    child: PatientsChrome(
                      hidden: widget.cubit.hideFloatingNavBar,
                      header: ColoredBox(
                        color: scaffold,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (widget.withTitle)
                              NewLookTheme(
                                isDark: isDark,
                                child: ColoredBox(
                                  color: HomeDashboardColors.header(isDark),
                                  child: SafeArea(
                                    bottom: false,
                                    child: Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        16.w,
                                        6.h,
                                        16.w,
                                        10.h,
                                      ),
                                      child: MaxWidthBox(
                                        maxWidth: ContentWidth.wide,
                                        child: PatientsHeader(
                                          cubit: widget.cubit,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            MaxWidthBox(
                              maxWidth: ContentWidth.wide,
                              child: Padding(
                              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  CaseRequestsNotice(
                                    key: ValueKey('requests-$_refreshes'),
                                    padding: EdgeInsets.only(bottom: 12.h),
                                  ),
                                  if (!nothingYet) ...[
                                    _PatientsSearchField(isDark: isDark),
                                    SizedBox(height: 12.h),
                                  ],
                                  HomePatientsToggle(
                                    isDark: isDark,
                                    showMyPatients: _showMyOnly,
                                    myPatientsCount: myCount,
                                    allPatientsCount: allCount,
                                    showAllPatientsTab: _canViewAllPatients,
                                    onChanged: _onToggleChanged,
                                  ),
                                  const SizedBox(height: 12),
                                  PatientsListHeader(
                                    isDark: isDark,
                                    title: showClearFilters
                                        ? context.tr(
                                          isPendingOutcomeFilter
                                              ? AppStrings.pendingOutcomesLabel
                                              : AppStrings.filteredLabel,
                                        )
                                        : selectedLabel,
                                    count: selectedCount,
                                    actions: [
                                      if (showClearFilters &&
                                          filterChips.isEmpty)
                                        PatientsListAction(
                                          label: context.tr(AppStrings.clear),
                                          icon: Icons.close_rounded,
                                          quiet: true,
                                          onTap: _clearFilters,
                                        ),
                                      if (showDownloadButton)
                                        PatientsListAction(
                                          label: context.tr(AppStrings.download),
                                          icon: Icons.download_rounded,
                                          busy: isExportLoading,
                                          onTap: (isExportLoading ||
                                                  isApplyFilterLoading ||
                                                  isLoadingAllPatients ||
                                                  patients.isEmpty)
                                              ? null
                                              : _downloadPatients,
                                        ),
                                      if (_showMyOnly &&
                                          !nothingYet &&
                                          _spssExport != null)
                                        PatientsListAction(
                                          key: const ValueKey(
                                            'patients-export-spss',
                                          ),
                                          label: 'SPSS',
                                          icon: Icons.table_chart_outlined,
                                          onTap: _spssExport,
                                        ),
                                    ],
                                    sort: nothingYet
                                        ? null
                                        : PatientsListAction(
                                            label: context.tr(AppStrings.sort),
                                            value: switch (_currentSortLabel()) {
                                              final by? when by.isNotEmpty => by,
                                              _ => null,
                                            },
                                            icon: Icons.swap_vert_rounded,
                                            look: PatientsActionLook.select,
                                            onTap: (_preparingFilters ||
                                                    isApplyFilterLoading)
                                                ? null
                                                : _openSort,
                                          ),
                                    filter: nothingYet
                                        ? null
                                        : PatientsListAction(
                                            label: context.tr(AppStrings.filter),
                                            icon: Icons.tune_rounded,
                                            look: PatientsActionLook.primary,
                                            badge: filterChips.length,
                                            busy: _preparingFilters ||
                                                isApplyFilterLoading,
                                            onTap: (_preparingFilters ||
                                                    isApplyFilterLoading)
                                                ? null
                                                : _openFilter,
                                          ),
                                  ),
                                  PatientsFilterChips(
                                    chips: filterChips,
                                    isDark: isDark,
                                    clearLabel: context.tr(AppStrings.clear),
                                    onClear: _clearFilters,
                                  ),
                                  if (_isSorting) ...[
                                    SizedBox(height: 10.h),
                                    _SortingStatusBanner(
                                      isDark: isDark,
                                      primary: primary,
                                    ),
                                  ],
                                  const SizedBox(height: 12),
                                ],
                              ),
                            ),
                            ),
                          ],
                        ),
                      ),
                      body: (context, inset) {
                        _chromeInset = inset;
                        return MaxWidthBox(
                          maxWidth: ContentWidth.wide,
                          child: NotificationListener<ScrollNotification>(
                              onNotification: _onChromeScroll,
                              child: _canViewAllPatients
                                  ? IndexedStack(
                                      index: _showMyOnly ? 0 : 1,
                                      sizing: StackFit.expand,
                                      children: [
                                        _PatientsRefreshList(
                                          topInset: inset,
                                          key: const PageStorageKey(
                                              'my_patients_list'),
                                          isDark: isDark,
                                          primary: primary,
                                          scrollController: _myScrollController,
                                          onRefresh: _onRefreshMyPatients,
                                          myDoctorId: widget.cubit.currentDoctorModel.id?.toString(),
                                          isInitialLoading: _isSorting ||
                                              isLoadingMyPatients ||
                                              isLoadingFilteredMyPatients,
                                          patients: _showMyOnly
                                              ? patients
                                              : (_usingFilteredResults
                                                  ? filteredPatients
                                                  : myApiPatients),
                                          showLoadMoreFooter:
                                              _showMyOnly && showLoadMoreFooter,
                                          showClearFilters: showClearFilters,
                                          onAddPatient: _openAddPatient,
                                          onOpenPatient: _openPatientSections,
                                          onOpenOutcome: _openOutcome,
                                          onOpenComments: _openComments,
                                          onOpenDoctor: _openDoctorProfile,
                                        ),
                                        _PatientsRefreshList(
                                          topInset: inset,
                                          key: const PageStorageKey(
                                              'all_patients_list'),
                                          isDark: isDark,
                                          primary: primary,
                                          scrollController: _allScrollController,
                                          onRefresh: _onRefreshAllPatients,
                                          isInitialLoading:
                                              _isSorting || isLoadingAllPatients,
                                          patients: !_showMyOnly
                                              ? patients
                                              : (_usingFilteredResults
                                                  ? filteredPatients
                                                  : allApiPatients),
                                          showLoadMoreFooter:
                                              !_showMyOnly && showLoadMoreFooter,
                                          showClearFilters: showClearFilters,
                                          onOpenPatient: _openPatientSections,
                                          onOpenOutcome: _openOutcome,
                                          onOpenComments: _openComments,
                                          onOpenDoctor: _openDoctorProfile,
                                        ),
                                      ],
                                    )
                                  : _PatientsRefreshList(
                                          topInset: inset,
                                      key: const PageStorageKey(
                                          'my_patients_list'),
                                      isDark: isDark,
                                      primary: primary,
                                      scrollController: _myScrollController,
                                      onRefresh: _onRefreshMyPatients,
                                      myDoctorId: widget.cubit.currentDoctorModel.id?.toString(),
                                      isInitialLoading: _isSorting ||
                                          isLoadingMyPatients ||
                                          isLoadingFilteredMyPatients,
                                      patients: patients,
                                      showLoadMoreFooter: showLoadMoreFooter,
                                      showClearFilters: showClearFilters,
                                          onAddPatient: _openAddPatient,
                                      onOpenPatient: _openPatientSections,
                                      onOpenOutcome: _openOutcome,
                                      onOpenComments: _openComments,
                                      onOpenDoctor: _openDoctorProfile,
                                    ),
                            ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Desktop (≥ 900px): one page with My / All / Marked and a table.

  MarkedPatientsCubit get _marked {
    final current = _markedCubit;
    if (current != null && !current.isClosed) return current;
    return _markedCubit = di.resolveMarkedPatientsCubit();
  }

  void _onDesktopScope(DesktopPatientScope scope) {
    if (scope == DesktopPatientScope.marked) {
      if (_showMarked) return;
      final marked = _marked;
      setState(() => _showMarked = true);
      marked.ensureMarkedPatientsLoaded();
      return;
    }
    final my = scope == DesktopPatientScope.my;
    if (_showMarked) {
      setState(() => _showMarked = false);
      if (my == _showMyOnly) return;
    }
    _onToggleChanged(my);
  }

  List<GetFiltersOptionsDataModelResponse> get _filterDefinitions =>
      _filterCubit.filtersOptions.data ?? const [];

  /// The filters on the list, as the search and the SPSS file take them.
  Map<String, Object?> get _filterSheet => _usingFilteredResults
      ? patientFilterSheet(_filterCubit.formData, _filterDefinitions)
      : const {};

  /// Active filters as chips, on the phone too: the filter's name and its
  /// value ("Date added: from 24 Dec 2026").
  List<DesktopFilterChipData> _filterChips() {
    if (!_usingFilteredResults) return const [];
    final dates = context.nlDates();
    return [
      for (final MapEntry(:key, :value)
          in patientFiltersInUse(_filterCubit.formData).entries)
        () {
          final filter = _filterDefinitions
              .where((f) => '${f.id}' == key)
              .firstOrNull;
          final name = filter?.condition?.trim() ??
              switch (key) {
                _finalSubmitFilterId => context.tr(
                  AppStrings.finalSubmitFilter,
                ),
                _outcomeFilterId => context.tr(AppStrings.outcomeFilter),
                _ => '',
              };
          final text = filterValueText(
            filter,
            value,
            tr: context.tr,
            date: dates.format,
          );
          return DesktopFilterChipData(
            label: name.isEmpty ? text : '$name: $text',
            onRemove: () => _removeFilter(key),
          );
        }(),
    ];
  }

  void _removeFilter(String key) {
    _filterCubit.formData.removeWhere(
      (k, _) => k == key || k.startsWith('${key}_'),
    );
    _filterCubit.controllers[key]?.clear();
    if (patientFiltersInUse(_filterCubit.formData).isEmpty) {
      _clearFilters();
      return;
    }
    _filterCubit.applyPatientFilters(_showMyOnly ? 'true' : 'false');
  }

  /// What a search in the table keeps: the filters and the sort above it.
  Map<String, Object?> get _searchWithin {
    final useFilterCubit = _usingFilteredResults || !_showMyOnly;
    final sheet = _filterSheet;
    return {
      if (sheet.isNotEmpty) 'sheet': sheet,
      'sort': useFilterCubit
          ? _filterCubit.selectedSort
          : _myPatientsCubit.selectedSort,
      'direction': useFilterCubit
          ? _filterCubit.selectedDirection
          : _myPatientsCubit.selectedDirection,
    };
  }

  String? _currentSortLabel() {
    final useFilterCubit = _usingFilteredResults || !_showMyOnly;
    final options =
        useFilterCubit ? _filterCubit.sortOptions : _myPatientsCubit.sortOptions;
    final key =
        useFilterCubit ? _filterCubit.selectedSort : _myPatientsCubit.selectedSort;
    for (final option in options) {
      if (option.key == key) return patientSortOptionLabel(context, option);
    }
    return null;
  }

  void _openAddPatient() {
    final navigatorContext = navigatorKey.currentContext;
    if (navigatorContext == null) return;
    HomeActions.openAddPatient(
      context: navigatorContext,
      homeCubit: widget.cubit,
      currentDoctorModel: widget.cubit.currentDoctorModel,
      homeData: widget.cubit.homeDataModel,
    );
  }

  void _openSearchPage() {
    final homeData = widget.cubit.homeDataModel;
    navigatorKey.currentState?.pushNamed(
      AppRoutes.search,
      arguments: AppRoutesArgs.searchRouteArgs(
        currentDoctorModel: widget.cubit.currentDoctorModel,
        verified: homeData.verified ?? false,
        isSyndicateCardRequired: homeData.isSyndicateCardRequired ?? 'Required',
        currentDoctorRole: homeData.role.toString(),
        currentDoctorPoints: int.tryParse(homeData.scoreValue ?? '0') ?? 0,
        homeDataModel: homeData,
        patientsOnly: true,
      ),
    );
  }

  Widget _buildDesktop(
    BuildContext context, {
    required List<PatientHomeDataModel> patients,
    required int myCount,
    required int allCount,
    required int? selectedCount,
    required bool isLoading,
    required bool hasMore,
    required bool isLoadingMore,
    required bool showExport,
    required bool isExportLoading,
    required bool isFilterBusy,
  }) {
    final homeData = widget.cubit.homeDataModel;
    final markedHomeCount = int.tryParse(homeData.markedPatientsCount ?? '');
    final scopes = [
      DesktopPatientScope.my,
      if (_canViewAllPatients) DesktopPatientScope.all,
      DesktopPatientScope.marked,
    ];
    final rowActions = DesktopPatientRowActions(
      onOpen: _openPatientSections,
      onResume: _resumeDraft,
      onOutcome: _openOutcome,
      onComment: _openComments,
      onDoctor: _openDoctorProfile,
    );
    // Always there for a doctor: it says what is still missing, if anything.
    final canAdd = !widget.cubit.hideClinicalTabs;

    DesktopPatientsList list({
      required DesktopPatientScope scope,
      required List<PatientHomeDataModel> rows,
      required bool loading,
      required int? total,
      required bool more,
      required bool loadingMore,
      required int? markedCount,
      bool listTools = true,
    }) {
      final chips = listTools ? _filterChips() : const <DesktopFilterChipData>[];
      final nothingYet = rows.isEmpty &&
          !loading &&
          (total ?? 0) == 0 &&
          !(listTools && _usingFilteredResults);
      return DesktopPatientsList(
        scope: scope,
        scopes: scopes,
        counts: {
          DesktopPatientScope.my: myCount,
          DesktopPatientScope.all: allCount,
          if (markedCount != null) DesktopPatientScope.marked: markedCount,
        },
        onScope: _onDesktopScope,
        onSearch: nothingYet ? null : _openSearchPage,
        onNewPatient: canAdd ? _openAddPatient : null,
        onExport: listTools && showExport && !isFilterBusy && !isLoading
            ? _downloadPatients
            : null,
        isExporting: isExportLoading,
        onFilter: listTools && !nothingYet ? _openFilter : null,
        isFilterLoading: listTools && isFilterBusy,
        activeFilterCount: chips.length,
        sortLabel: listTools ? _currentSortLabel() : null,
        onSort: listTools && !nothingYet ? _openSortMenu : null,
        filterChips: chips,
        searchWithin: listTools ? _searchWithin : const {},
        onResetFilters: chips.isEmpty ? null : _clearFilters,
        patients: rows,
        rowActions: rowActions,
        isLoading: loading,
        totalCount: total,
        hasMore: more && rows.isNotEmpty,
        isLoadingMore: loadingMore,
        onLoadMore: _loadNextPage,
        extraActions: [
          if (scope == DesktopPatientScope.my &&
              !nothingYet &&
              _spssExport != null)
            AppButton.secondary(
              key: const ValueKey('patients-export-spss'),
              label: context.tr('Export for SPSS'),
              icon: Icons.table_chart_outlined,
              onPressed: _spssExport,
            ),
        ],
        nothingYet: !nothingYet
            ? null
            : scope == DesktopPatientScope.marked
            ? const NothingYet.marked()
            : NothingYet.patients(
                onAddPatient: scope == DesktopPatientScope.my && canAdd
                    ? _openAddPatient
                    : null,
              ),
        emptyMessage: _usingFilteredResults && listTools
            ? context.tr(AppStrings.noPatientsMatchThisFilter)
            : context.tr(AppStrings.noPatientsYet),
      );
    }

    if (!_showMarked) {
      return list(
        scope: _showMyOnly ? DesktopPatientScope.my : DesktopPatientScope.all,
        rows: patients,
        loading: isLoading,
        total: selectedCount,
        more: hasMore,
        loadingMore: isLoadingMore,
        markedCount: markedHomeCount,
      );
    }

    return BlocBuilder<MarkedPatientsCubit, MarkedPatientsState>(
      bloc: _marked,
      builder: (context, state) {
        final rows = state.maybeWhen(
          loaded: (response, _) =>
              response.data?.data ?? const <PatientHomeDataModel>[],
          orElse: () => const <PatientHomeDataModel>[],
        );
        final total = state.maybeWhen(
          loaded: (response, _) => response.data?.total,
          orElse: () => null,
        );
        return list(
          scope: DesktopPatientScope.marked,
          rows: rows,
          loading: state.maybeWhen(
            loading: () => true,
            initial: () => true,
            orElse: () => false,
          ),
          total: total,
          more: !_marked.isLastPage,
          loadingMore: state.maybeWhen(
            loaded: (_, isSeeMore) => isSeeMore,
            orElse: () => false,
          ),
          markedCount: total ?? markedHomeCount,
          listTools: false,
        );
      },
    );
  }
}

class _SortingStatusBanner extends StatelessWidget {
  final bool isDark;
  final Color primary;

  const _SortingStatusBanner({
    required this.isDark,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 8),
            child: child,
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              primary.withOpacity(isDark ? 0.22 : 0.12),
              primary.withOpacity(isDark ? 0.08 : 0.04),
            ],
          ),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: primary.withOpacity(0.28)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 14.sp,
              height: 14.sp,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: primary,
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr(AppStrings.sortingPatients),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: HomeDashboardColors.title(isDark),
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    context.tr(AppStrings.sortingPatientsHint),
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      fontWeight: FontWeight.w500,
                      color: HomeDashboardColors.subtitle(isDark),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.swap_vert_rounded, size: 16.sp, color: primary),
          ],
        ),
      ),
    );
  }
}

class _PatientsRefreshList extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final ScrollController? scrollController;
  final Future<void> Function() onRefresh;

  final bool isInitialLoading;
  final List<PatientHomeDataModel> patients;
  final bool showLoadMoreFooter;
  final bool showClearFilters;

  /// The list is the doctor's own: they can add its first patient.
  final VoidCallback? onAddPatient;
  final ValueChanged<PatientHomeDataModel> onOpenPatient;
  final ValueChanged<PatientHomeDataModel> onOpenOutcome;
  final ValueChanged<PatientHomeDataModel> onOpenComments;
  final ValueChanged<PatientHomeDataModel> onOpenDoctor;

  /// Set in "My patients" only, see [HomePatientCard.myDoctorId].
  final String? myDoctorId;

  /// Room for the header floating over the list.
  final double topInset;

  const _PatientsRefreshList({
    super.key,
    required this.isDark,
    required this.primary,
    this.scrollController,
    required this.onRefresh,
    required this.isInitialLoading,
    required this.patients,
    required this.showLoadMoreFooter,
    required this.showClearFilters,
    this.onAddPatient,
    required this.onOpenPatient,
    required this.onOpenOutcome,
    required this.onOpenComments,
    required this.onOpenDoctor,
    this.myDoctorId,
    this.topInset = 0,
  });

  Widget _card(BuildContext context, int index) {
    final patient = patients[index];
    return HomePatientCard(
      isDark: isDark,
      patient: patient,
      onTap: () => onOpenPatient(patient),
      onOutcomeTap: () => onOpenOutcome(patient),
      onAddCommentTap: () => onOpenComments(patient),
      onDoctorTap: () => onOpenDoctor(patient),
      myDoctorId: myDoctorId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = context.isWideWindow;
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: primary,
      displacement: 40,
      edgeOffset: topInset,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = wide
              ? gridColumnsFor(
                  constraints.maxWidth - 32.w,
                  minCellWidth: 340,
                  maxColumns: 3,
                )
              : 1;
          final rowCount = gridRowCount(patients.length, columns);
          return ListView.builder(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            // Phones clear the floating bottom nav.
            padding: EdgeInsets.fromLTRB(
              16.w,
              topInset,
              16.w,
              wide ? 24.h : 100.h,
            ),
            itemCount: (patients.isEmpty ? 1 : rowCount) +
                (showLoadMoreFooter ? 1 : 0),
            itemBuilder: (context, index) {
              if (patients.isEmpty && index == 0) {
                if (isInitialLoading) {
                  return HomePatientsLoadingList(isDark: isDark);
                }
                if (!showClearFilters) {
                  return NothingYet.patients(onAddPatient: onAddPatient);
                }
                return SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.5,
                  child: Center(
                    child: Text(
                      context.tr(AppStrings.noPatientsMatchThisFilter),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: HomeDashboardColors.subtitle(isDark),
                      ),
                    ),
                  ),
                );
              }

              if (index < rowCount) {
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: columns == 1
                      ? _card(context, index)
                      : GridRow(
                          rowIndex: index,
                          columns: columns,
                          itemCount: patients.length,
                          spacing: 12.w,
                          itemBuilder: _card,
                        ),
                );
              }

              return HomePatientsLoadMoreFooter(isDark: isDark);
            },
          );
        },
      ),
    );
  }
}

class _PatientsSearchField extends StatelessWidget {
  final bool isDark;

  const _PatientsSearchField({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        return GestureDetector(
          onTap: () {
            state.maybeWhen(
              orElse: () {},
              loaded: (
                homeData,
                currentDoctorModel,
                _,
                __,
                ___,
                ____,
                _____,
                ______,
                _______,
                ________,
              ) {
                navigatorKey.currentState?.pushNamed(
                  AppRoutes.search,
                  arguments: AppRoutesArgs.searchRouteArgs(
                    currentDoctorModel: currentDoctorModel,
                    verified: homeData.verified ?? false,
                    isSyndicateCardRequired:
                        homeData.isSyndicateCardRequired ?? 'Required',
                    currentDoctorRole: homeData.role.toString(),
                    currentDoctorPoints: wholeNumber(homeData.scoreValue),
                    homeDataModel: homeData,
                    patientsOnly: true,
                  ),
                );
              },
            );
          },
          child: Container(
            height: 40.h,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              color:
                  isDark ? HomeDashboardColors.surfaceBg(isDark) : Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: HomeDashboardColors.border(isDark)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  size: 18.sp,
                  color: HomeDashboardColors.subtitle(isDark),
                ),
                SizedBox(width: 8.w),
                Text(
                  context.tr(AppStrings.searchPatients),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: HomeDashboardColors.subtitle(isDark),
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
