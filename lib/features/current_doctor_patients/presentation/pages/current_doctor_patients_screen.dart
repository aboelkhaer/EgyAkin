import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/widgets/load_error_view.dart';
import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/shared/functions/icon_semantic_label.dart';
import 'package:egy_akin/features/all_doctors_patients/presentation/pages/widgets/build_filter_widget.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/home_patient_widgets.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/home_patients_loading.dart';

import '../../../../exports.dart';

class CurrentDoctorPatientsScreen extends StatefulWidget {
  final DoctorModel currentDoctorModel;
  final bool accountVerification;
  final String isSyndicateCardRequired;
  final String currentDoctorRole;
  final int currentDoctorPoints;
  final HomeModelResponse homeDataModel;
  const CurrentDoctorPatientsScreen(
      {super.key,
      required this.currentDoctorModel,
      required this.accountVerification,
      required this.isSyndicateCardRequired,
      required this.currentDoctorRole,
      required this.currentDoctorPoints,
      required this.homeDataModel});

  @override
  State<CurrentDoctorPatientsScreen> createState() =>
      _CurrentDoctorPatientsScreenState();
}

class _CurrentDoctorPatientsScreenState
    extends State<CurrentDoctorPatientsScreen> {
  CurrentDoctorPatientsCubit? _cubit;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cubit = context.read<CurrentDoctorPatientsCubit>();

      if (!_cubit!.isClosed) {
        _cubit!.scrollController = ScrollController();
        _cubit!.scrollController!.addListener(_onScroll);
      }
    });
  }

  @override
  void dispose() {
    if (_cubit != null && !_cubit!.isClosed) {
      _cubit!.scrollController!.dispose();
    }
    super.dispose();
  }

  void _onScroll() {
    final cubit = context.read<CurrentDoctorPatientsCubit>();

    // Early return conditions in a single check
    if (cubit.isLastPage ||
        cubit.isLoadingMoreForScroll ||
        cubit.scrollController == null) {
      return;
    }

    final position = cubit.scrollController!.position;
    final maxScroll = position.maxScrollExtent;
    final currentScroll = position.pixels;
    const threshold = 200.0;

    // Trigger load more when near bottom
    if (maxScroll - currentScroll <= threshold) {
      cubit.isLoadingMoreForScroll = true;
      cubit.loadMorePatients();
    }
  }

  @override
  Widget build(BuildContext context) {
    CurrentDoctorPatientsCubit cubit = CurrentDoctorPatientsCubit.get(context);

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final primary = HomeDashboardColors.primary(isDark);
        final scaffold = HomeDashboardColors.scaffold(isDark);

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: isDark
              ? SystemUiOverlayStyle.light
                  .copyWith(statusBarColor: Colors.transparent)
              : SystemUiOverlayStyle.dark
                  .copyWith(statusBarColor: Colors.transparent),
          child: Scaffold(
            backgroundColor: scaffold,
            body: Column(
              children: [
                _PatientsScreenHeader(
                  title: context.tr(AppStrings.yourPatients),
                  onBack: () => Navigator.of(context).maybePop(),
                  onTitleTap: () {
                    if (cubit.scrollController != null) {
                      animateToTopOfScreen(cubit.scrollController!);
                    }
                  },
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BlocBuilder<CurrentDoctorPatientsCubit,
                          CurrentDoctorPatientsState>(
                        builder: (context, state) {
                          return state.maybeWhen(
                            orElse: () => const SizedBox.shrink(),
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
                              if (cubit.totalPatientInFilter == 0) {
                                return const SizedBox.shrink();
                              }
                              final shown = response.data?.data?.length ?? 0;
                              return Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 6,
                                ),
                                child: FadeIn(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: nlWineGlass(radius: 12),
                                    child: Text(
                                      '$shown ${context.tr(AppStrings.of)} ${cubit.totalPatientInFilter}',
                                      style: context.nlType.small.copyWith(
                                        color: context.nl.panelText,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                      BlocBuilder<CurrentDoctorPatientsCubit,
                          CurrentDoctorPatientsState>(
                        builder: (context, state) {
                          return state.maybeWhen(
                            orElse: () {
                              return _HeaderIconButton(
                                icon: Icons.tune_rounded,
                                onTap: () {},
                              );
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
                              return _HeaderIconButton(
                                icon: cubit.isApplyFilterDone
                                    ? Icons.filter_alt_rounded
                                    : Icons.tune_rounded,
                                color: cubit.isApplyFilterDone
                                    ? context.nl.panelAccent
                                    : null,
                                onTap: () {
                                  showCustomBottomSheet(
                                    context: context,
                                    isFilter: true,
                                    builder: (context) {
                                      return BuildFilterWidget(
                                        filters: response.filters,
                                        cubit: cubit,
                                        isCurrentDoctor: true,
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
        children: [
          Expanded(
            child: BlocBuilder<CurrentDoctorPatientsCubit,
                CurrentDoctorPatientsState>(
              builder: (context, state) {
                return state.maybeWhen(
                  orElse: () {
                    return ListView(
                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                      children: [
                        HomePatientsLoadingList(isDark: isDark),
                      ],
                    );
                  },
                  error: (message) => LoadErrorView(
                    message: message,
                    onRetry: cubit.getCurrentDoctorPatients,
                  ),
                  loaded: (
                    data,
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
                    if (isApplyFilterLoading) {
                      return NLSkeleton(
                        kind: NLSkeletonKind.cards,
                        isDark: isDark,
                      );
                    }

                    final patients = data.data?.data ?? [];
                    if (patients.isEmpty) {
                      return RefreshIndicator(
                        onRefresh: () async {
                          await cubit.getCurrentDoctorPatients();
                        },
                        color: primary,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          children: [
                            SizedBox(
                              height: MediaQuery.sizeOf(context).height * 0.62,
                              child: PatientsListEmptyState(
                                isDark: isDark,
                                isFiltered: cubit.isApplyFilterDone,
                                subtitle: cubit.isApplyFilterDone
                                    ? null
                                    : context.tr(
                                        AppStrings.patientsYouAddWillShowUpHere,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        if (cubit.isApplyFilterDone) {
                          await cubit.applyPatientFilters('true');
                        } else {
                          await cubit.getCurrentDoctorPatients();
                        }
                      },
                      color: primary,
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        controller: cubit.scrollController,
                        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 80.h),
                        itemCount: patients.length,
                        itemBuilder: (BuildContext context, int index) {
                          final patient = patients[index];
                          return Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: HomePatientCard(
                              isDark: isDark,
                              patient: patient,
                              myDoctorId:
                                  widget.currentDoctorModel.id?.toString(),
                              onOutcomeTap: () {
                                navigatorKey.currentState?.pushNamed(
                                  AppRoutes.outcome,
                                  arguments: AppRoutesArgs.outcomeRouteArgs(
                                    verified: widget.accountVerification,
                                    outcomeStatus:
                                        patient.sections?.outcomeStatus ??
                                            false,
                                    patientName: patient.name.toString(),
                                    patientId: patient.id.toString(),
                                    currentDoctorModel:
                                        widget.currentDoctorModel,
                                    doctorId:
                                        patient.doctor?.id.toString() ?? '',
                                    isSyndicateCardRequired:
                                        widget.isSyndicateCardRequired,
                                    currentDoctorRole: widget.currentDoctorRole,
                                    currentDoctorPoints:
                                        widget.currentDoctorPoints,
                                    homeDataModel: widget.homeDataModel,
                                  ),
                                );
                              },
                              onAddCommentTap: () {
                                navigatorKey.currentState?.pushNamed(
                                  AppRoutes.comments,
                                  arguments:
                                      AppRoutesArgs.patientCommentsRouteArgs(
                                    patientId: patient.id.toString(),
                                    currentDoctorModel:
                                        widget.currentDoctorModel,
                                    verified: widget.accountVerification,
                                    patientName: patient.name.toString(),
                                    currentDoctorPoints:
                                        widget.currentDoctorPoints,
                                    currentDoctorRole: widget.currentDoctorRole,
                                    isSyndicateCardRequired:
                                        widget.isSyndicateCardRequired,
                                    homeDataModel: widget.homeDataModel,
                                  ),
                                );
                              },
                              onTap: () {
                                navigatorKey.currentState?.pushNamed(
                                  AppRoutes.patientSections,
                                  arguments: AppRoutesArgs
                                      .patientSectionsRouteArguments(
                                    patientId: patient.id.toString(),
                                    currentDoctorModel:
                                        widget.currentDoctorModel,
                                    currentDoctorPoints:
                                        widget.currentDoctorPoints,
                                    currentDoctorRole: widget.currentDoctorRole,
                                    homeDataModel: widget.homeDataModel,
                                    isAllDataOpen: false,
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SizedBox(height: 10.h),
          BlocBuilder<CurrentDoctorPatientsCubit, CurrentDoctorPatientsState>(
            builder: (context, state) {
              return state.maybeWhen(
                orElse: () {
                  return const SizedBox.shrink();
                },
                loaded: (
                  data,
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
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      isSeeMore
                          ? const NLMoreLoading(padding: 8)
                          : GestureDetector(
                              onTap: () {
                                if (cubit.isApplyFilterDone) {
                                  cubit.applyPatientFiltersLoadMore();
                                } else {
                                  cubit.loadMorePatients();
                                }
                              },
                              child: const Text(
                                '',
                              ),
                            ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
                ),
              ],
            ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          BlocBuilder<CurrentDoctorPatientsCubit, CurrentDoctorPatientsState>(
            builder: (context, state) {
              return state.maybeWhen(
                orElse: () => FloatingActionButton(
                  onPressed: () {
                    // Export patients (filtered or all)
                    cubit.exportFilteredPatients(true);
                  },
                  backgroundColor: primary.withOpacity(0.9),
                  heroTag: 'export',
                  child: const Icon(
                    Icons.download,
                    color: Colors.white,
                  ),
                ),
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
                  if (response.data!.data!.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  // Handle export loaded state - open file URL
                  if (isExportLoaded && fileUrl != null) {
                    WidgetsBinding.instance.addPostFrameCallback((_) async {
                      try {
                        // Open file URL in external browser
                        final Uri url = Uri.parse(fileUrl);
                        if (await canLaunchUrl(url)) {
                          await launchUrl(
                            url,
                            mode: LaunchMode.externalApplication,
                          );
                        } else {
                          // Fallback: show a snackbar or dialog with the URL
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  context.tr(AppStrings.cannotOpenUrl),
                                ),
                                action: SnackBarAction(
                                  label: context.tr('Copy link'),
                                  onPressed: () {
                                    // Copy URL to clipboard
                                    Clipboard.setData(
                                        ClipboardData(text: fileUrl));
                                  },
                                ),
                              ),
                            );
                          }
                        }
                      } catch (e) {
                        debugPrint('Opening the export failed: $e');
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                context.tr(AppStrings.errorOpeningFile),
                              ),
                              action: SnackBarAction(
                                label: context.tr('Copy link'),
                                onPressed: () {
                                  // Copy URL to clipboard
                                  Clipboard.setData(
                                      ClipboardData(text: fileUrl));
                                },
                              ),
                            ),
                          );
                        }
                      } finally {
                        // Reset export loaded state
                        cubit.resetExportState();
                      }
                    });
                  }

                  return FloatingActionButton(
                    onPressed: isExportLoading
                        ? null
                        : () {
                            // Export patients (filtered or all)
                            cubit.exportFilteredPatients(true);
                          },
                    backgroundColor: primary.withOpacity(0.9),
                    heroTag: 'export',
                    child: isExportLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Icon(
                            Icons.download,
                            color: Colors.white,
                          ),
                  );
                },
              );
            },
          ),
          // Show clear button only when filters are applied
          BlocBuilder<CurrentDoctorPatientsCubit, CurrentDoctorPatientsState>(
            builder: (context, state) {
              return state.maybeWhen(
                orElse: () => const SizedBox.shrink(),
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
                  if (cubit.isApplyFilterDone) {
                    return Column(
                      children: [
                        const SizedBox(height: 16),
                        FloatingActionButton(
                          onPressed: () {
                            // Clear filters and reload all patients
                            cubit.resetFormData();
                            cubit.isApplyFilterDone = false;
                            cubit.totalPatientInFilter = 0;
                            cubit.getCurrentDoctorPatients();
                          },
                          backgroundColor: primary.withOpacity(0.9),
                          heroTag: 'clear',
                          child: const Icon(
                            Icons.clear,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              );
            },
          ),
        ],
      ),
          ),
        );
      },
    );
  }
}

class _PatientsScreenHeader extends StatelessWidget {
  final String title;
  final VoidCallback onBack;
  final VoidCallback onTitleTap;
  final Widget trailing;

  const _PatientsScreenHeader({
    required this.title,
    required this.onBack,
    required this.onTitleTap,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return NLWineHeader(
      title: title,
      onBack: onBack,
      backTooltip: context.tr('Back'),
      titleWidget: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTitleTap,
        child: PageFromLine(
          name: title,
          color: context.nl.panelMuted,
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
                color: context.nl.panelText,
              ),
            ),
          ),
        ),
      ),
      actions: [trailing],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  const _HeaderIconButton({required this.icon, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: iconSemanticLabel(context, icon),
      excludeSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Material(
          color: Colors.white.withValues(alpha: .1),
          borderRadius: BorderRadius.circular(13),
          child: InkWell(
            borderRadius: BorderRadius.circular(13),
            onTap: onTap,
            child: SizedBox.square(
              dimension: 40,
              child: Icon(icon, size: 20, color: color ?? context.nl.panelText),
            ),
          ),
        ),
      ),
    );
  }
}
