import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/desktop/desktop_patients_list.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/home_patient_widgets.dart';

import '../../../../exports.dart';
import '../cubit/marked_patients_cubit.dart';
import '../cubit/marked_patients_state.dart';

class MarkedPatientsScreen extends StatefulWidget {
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;

  const MarkedPatientsScreen({
    super.key,
    required this.currentDoctorModel,
    required this.homeDataModel,
  });

  @override
  State<MarkedPatientsScreen> createState() => _MarkedPatientsScreenState();
}

class _MarkedPatientsScreenState extends State<MarkedPatientsScreen> {
  MarkedPatientsCubit? _cubit;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cubit = context.read<MarkedPatientsCubit>();
      if (!_cubit!.isClosed) {
        _cubit!.scrollController = ScrollController();
        _cubit!.scrollController!.addListener(_onScroll);
        _cubit!.ensureMarkedPatientsLoaded();
      }
    });
  }

  @override
  void dispose() {
    if (_cubit != null && !_cubit!.isClosed) {
      _cubit!.scrollController?.removeListener(_onScroll);
      _cubit!.scrollController?.dispose();
      _cubit!.scrollController = null;
    }
    super.dispose();
  }

  void _onScroll() {
    final cubit = context.read<MarkedPatientsCubit>();

    if (cubit.isLastPage ||
        cubit.isLoadingMoreForScroll ||
        cubit.scrollController == null) {
      return;
    }

    final position = cubit.scrollController!.position;
    final maxScroll = position.maxScrollExtent;
    final currentScroll = position.pixels;
    const threshold = 200.0;

    if (maxScroll - currentScroll <= threshold) {
      cubit.isLoadingMoreForScroll = true;
      cubit.loadMoreMarkedPatients();
    }
  }

  int get _points => int.tryParse(widget.homeDataModel.scoreValue ?? '') ?? 0;

  void _openPatient(PatientHomeDataModel patient) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.patientSections,
      arguments: AppRoutesArgs.patientSectionsRouteArguments(
        patientId: patient.id.toString(),
        currentDoctorModel: widget.currentDoctorModel,
        currentDoctorPoints: _points,
        currentDoctorRole: widget.homeDataModel.role.toString(),
        homeDataModel: widget.homeDataModel,
        isAllDataOpen: false,
      ),
    );
  }

  void _openOutcome(PatientHomeDataModel patient) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.outcome,
      arguments: AppRoutesArgs.outcomeRouteArgs(
        verified: widget.homeDataModel.verified ?? false,
        outcomeStatus: patient.sections?.outcomeStatus ?? false,
        patientName: patient.name.toString(),
        patientId: patient.id.toString(),
        currentDoctorModel: widget.currentDoctorModel,
        doctorId: patient.doctor?.id.toString() ?? '',
        isSyndicateCardRequired:
            widget.homeDataModel.isSyndicateCardRequired ?? '',
        currentDoctorRole: widget.homeDataModel.role.toString(),
        currentDoctorPoints: _points,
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
        verified: widget.homeDataModel.verified ?? false,
        patientName: patient.name.toString(),
        currentDoctorPoints: _points,
        currentDoctorRole: widget.homeDataModel.role.toString(),
        isSyndicateCardRequired:
            widget.homeDataModel.isSyndicateCardRequired ?? '',
        homeDataModel: widget.homeDataModel,
      ),
    );
  }

  Future<void> _openDoctor(PatientHomeDataModel patient) async {
    final doctorId = patient.doctor?.id?.toString();
    if (doctorId == null || doctorId.isEmpty) return;
    final isOwnProfile = widget.currentDoctorModel.id.toString() == doctorId;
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
        currentDoctorModel: widget.currentDoctorModel,
        isSyndicateCardRequired:
            widget.homeDataModel.isSyndicateCardRequired ?? '',
        accountVerification: widget.homeDataModel.verified ?? false,
        currentDoctorRole: widget.homeDataModel.role.toString(),
        currentDoctorPoints: _points,
        homeDataModel: widget.homeDataModel,
        initialIndex: 0,
        isNavigateToTheButtonOfInformationTab: false,
      ),
    );
  }

  void _openSearch() {
    final homeData = widget.homeDataModel;
    navigatorKey.currentState?.pushNamed(
      AppRoutes.search,
      arguments: AppRoutesArgs.searchRouteArgs(
        currentDoctorModel: widget.currentDoctorModel,
        verified: homeData.verified ?? false,
        isSyndicateCardRequired: homeData.isSyndicateCardRequired ?? 'Required',
        currentDoctorRole: homeData.role.toString(),
        currentDoctorPoints: _points,
        homeDataModel: homeData,
        patientsOnly: true,
      ),
    );
  }

  /// Desktop: the patients table from the Patients page, Marked only.
  Widget _buildDesktop(MarkedPatientsCubit cubit) {
    return Scaffold(
      body: BlocConsumer<MarkedPatientsCubit, MarkedPatientsState>(
        listener: (context, state) {
          state.maybeWhen(
            orElse: () {},
            error: (message) =>
                customSnackBar(context: context, message: message),
          );
        },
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
          final failed = state.maybeWhen(
            error: (_) => true,
            orElse: () => false,
          );
          return DesktopPatientsList(
            title: context.tr(AppStrings.markedPatients),
            breadcrumbs: [
              AppBreadcrumb(
                context.tr(AppStrings.back),
                onTap: () => Navigator.of(context).maybePop(),
              ),
              AppBreadcrumb(context.tr(AppStrings.markedPatients)),
            ],
            extraActions: [
              if (failed)
                AppButton.secondary(
                  key: const ValueKey('marked-retry'),
                  label: context.tr(AppStrings.tryAgain),
                  icon: Icons.refresh_rounded,
                  onPressed: cubit.getMarkedPatients,
                ),
            ],
            scope: DesktopPatientScope.marked,
            scopes: const [DesktopPatientScope.marked],
            counts: {
              if (total != null) DesktopPatientScope.marked: total,
            },
            onScope: (_) {},
            onSearch: _openSearch,
            patients: rows,
            rowActions: DesktopPatientRowActions(
              onOpen: _openPatient,
              onOutcome: _openOutcome,
              onComment: _openComments,
              onDoctor: _openDoctor,
            ),
            isLoading: state.maybeWhen(
              loading: () => true,
              initial: () => true,
              orElse: () => false,
            ),
            totalCount: total,
            hasMore: !cubit.isLastPage && rows.isNotEmpty,
            isLoadingMore: state.maybeWhen(
              loaded: (_, isSeeMore) => isSeeMore,
              orElse: () => false,
            ),
            onLoadMore: cubit.loadMoreMarkedPatients,
            emptyMessage: state.maybeWhen(
              error: (message) => message,
              orElse: () => context.tr(AppStrings.noMarkedPatients),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    MarkedPatientsCubit cubit = MarkedPatientsCubit.get(context);
    if (context.isDesktopLayout) return _buildDesktop(cubit);
    final title = context.tr(AppStrings.markedPatients);
    final c = context.nl;

    return Scaffold(
      backgroundColor: c.background,
      body: BlocConsumer<MarkedPatientsCubit, MarkedPatientsState>(
        listener: (context, state) {
          state.maybeWhen(
            orElse: () {},
            error: (message) {
              customSnackBar(context: context, message: message);
            },
          );
        },
        builder: (context, state) {
          return Column(
            children: [
              NLWineHeader(
                title: title,
                showBack: ModalRoute.of(context)?.impliesAppBarDismissal ?? true,
                titleWidget: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (cubit.scrollController != null) {
                      animateToTopOfScreen(cubit.scrollController!);
                    }
                  },
                  child: PageFromLine(
                    name: title,
                    color: c.panelMuted,
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.nlType.label.copyWith(
                          fontSize: 18,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                          color: c.panelText,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: state.maybeWhen(
                  orElse: () {
                    return const NLSkeleton(kind: NLSkeletonKind.cards);
                  },
                  loading: () {
                    // return ShimmerLoadingPatientsCards(
                    //   ishorizontal: false,
                    //   numberOfShimmer: int.parse(
                    //       widget.homeDataModel.markedPatientsCount ?? '0'),
                    // );
                    return const NLSkeleton(kind: NLSkeletonKind.cards);
                  },
                  loaded: (response, isSeeMore) {
                    if (response.data?.data == null ||
                        response.data!.data!.isEmpty) {
                      return BlocBuilder<ThemeBloc, ThemeState>(
                        builder: (context, themeState) {
                          final isDark = themeState is ThemeLoaded &&
                              themeState.isDarkMode;
                          return PatientsListEmptyState(
                            isDark: isDark,
                            title: context.tr(AppStrings.noMarkedPatients),
                            subtitle: context.tr(
                              AppStrings.patientsYouAddWillShowUpHere,
                            ),
                            hint: context.tr(AppStrings.openPatientAndUseMark),
                          );
                        },
                      );
                    }

                    return ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      shrinkWrap: true,
                      controller: cubit.scrollController,
                      scrollDirection: Axis.vertical,
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                      itemCount: response.data!.data!.length,
                      itemBuilder: (BuildContext context, int index) {
                        var patient = response.data!.data![index];
                        return PatientCard(
                          patientName: patient.name ?? AppStrings.empty,
                          drFirstName:
                              patient.doctor?.firstName ?? AppStrings.empty,
                          isAllDataOpen: false,
                          doctorId: patient.doctor?.id.toString() ?? '',
                          homeDataModel: widget.homeDataModel,
                          width: double.infinity,
                          updatedAt: patient.updatedAt ?? AppStrings.empty,
                          drLastName:
                              patient.doctor?.lastName ?? AppStrings.empty,
                          currentDoctorPoints:
                              wholeNumber(widget.homeDataModel.scoreValue),
                          accountVerification:
                              widget.homeDataModel.verified ?? false,
                          currentDoctorModel: widget.currentDoctorModel,
                          hospital: patient.hospital ?? AppStrings.empty,
                          isSyndicateCardRequired: patient
                                  .doctor?.isSyndicateCardRequired
                                  ?.toString() ??
                              '',
                          currentDoctorRole:
                              widget.homeDataModel.role.toString(),
                          doctorImage: patient.doctor?.image,
                          isOutcomeStatus:
                              patient.sections?.outcomeStatus ?? false,
                          submitStatus: patient.sections?.submitStatus ?? false,
                          onOutcomeTap: () {
                            navigatorKey.currentState?.pushNamed(
                              AppRoutes.outcome,
                              arguments: AppRoutesArgs.outcomeRouteArgs(
                                verified:
                                    widget.homeDataModel.verified ?? false,
                                outcomeStatus:
                                    patient.sections?.outcomeStatus ?? false,
                                patientName: patient.name.toString(),
                                patientId: patient.id.toString(),
                                currentDoctorModel: widget.currentDoctorModel,
                                doctorId: patient.doctor?.id.toString() ?? '',
                                isSyndicateCardRequired: widget.homeDataModel
                                        .isSyndicateCardRequired ??
                                    '',
                                currentDoctorRole:
                                    widget.homeDataModel.role.toString(),
                                currentDoctorPoints:
                                    wholeNumber(widget.homeDataModel.scoreValue),
                                homeDataModel: widget.homeDataModel,
                              ),
                            );
                          },
                          onAddCommentTap: () {
                            navigatorKey.currentState?.pushNamed(
                              AppRoutes.comments,
                              arguments: AppRoutesArgs.patientCommentsRouteArgs(
                                patientId: patient.id.toString(),
                                currentDoctorModel: widget.currentDoctorModel,
                                verified:
                                    widget.homeDataModel.verified ?? false,
                                patientName: patient.name.toString(),
                                currentDoctorPoints:
                                    wholeNumber(widget.homeDataModel.scoreValue),
                                currentDoctorRole:
                                    widget.homeDataModel.role.toString(),
                                isSyndicateCardRequired: widget.homeDataModel
                                        .isSyndicateCardRequired ??
                                    '',
                                homeDataModel: widget.homeDataModel,
                              ),
                            );
                          },
                          onTap: () {
                            navigatorKey.currentState?.pushNamed(
                              AppRoutes.patientSections,
                              arguments:
                                  AppRoutesArgs.patientSectionsRouteArguments(
                                patientId: patient.id.toString(),
                                currentDoctorModel: widget.currentDoctorModel,
                                currentDoctorPoints:
                                    wholeNumber(widget.homeDataModel.scoreValue),
                                currentDoctorRole:
                                    widget.homeDataModel.role.toString(),
                                homeDataModel: widget.homeDataModel,
                                isAllDataOpen: false,
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                  error: (message) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: c.dangerFill,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Icon(
                              Icons.error_outline_rounded,
                              color: c.danger,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              message,
                              style: context.nlType.small.copyWith(
                                color: c.muted,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          SizedBox(height: 20.h),
                          ElevatedButton(
                            onPressed: () {
                              cubit.getMarkedPatients();
                            },
                            child: NLIconLabel(icon: Icons.refresh_rounded, child: Text(context.tr(AppStrings.tryAgain))),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 10.h),
              BlocBuilder<MarkedPatientsCubit, MarkedPatientsState>(
                builder: (context, state) {
                  return state.maybeWhen(
                    orElse: () => const SizedBox.shrink(),
                    loaded: (response, isSeeMore) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          isSeeMore
                              ? const NLMoreLoading(padding: 8)
                              : const SizedBox.shrink(),
                        ],
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 90),
            ],
          );
        },
      ),
    );
  }
}
