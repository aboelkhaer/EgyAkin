import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/widgets/load_error_view.dart';
import 'package:egy_akin/app/shared/functions/hospital_text.dart';
import 'package:egy_akin/features/all_doctors_patients/data/models/get_filters_options_model_response.dart';
import 'package:egy_akin/features/all_doctors_patients/presentation/cubit/all_doctors_patients_state.dart';
import 'package:egy_akin/features/all_doctors_patients/presentation/pages/widgets/build_filter_widget.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/home_patient_widgets.dart';

import '../../../../exports.dart';

class AllDoctorsPatientsScreen extends StatefulWidget {
  final DoctorModel currentDoctorModel;
  final bool accountVerification;
  final String isSyndicateCardRequired;
  final String currentDoctorRole;
  final int currentDoctorPoints;
  final HomeModelResponse homeDataModel;
  final bool openFilterOnLoad;

  const AllDoctorsPatientsScreen(
      {super.key,
      required this.currentDoctorModel,
      required this.accountVerification,
      required this.isSyndicateCardRequired,
      required this.currentDoctorRole,
      required this.currentDoctorPoints,
      required this.homeDataModel,
      this.openFilterOnLoad = false});

  @override
  State<AllDoctorsPatientsScreen> createState() =>
      _AllDoctorsPatientsScreenState();
}

class _AllDoctorsPatientsScreenState extends State<AllDoctorsPatientsScreen> {
  AllDoctorsPatientsCubit? _cubit;
  bool _didAutoOpenFilter = false;

  void _openFilterSheet(
    BuildContext context,
    AllDoctorsPatientsCubit cubit,
    List<GetFiltersOptionsDataModelResponse>? filters,
  ) {
    showCustomBottomSheet(
      context: context,
      isFilter: true,
      builder: (context) {
        return BuildFilterWidget(
          filters: filters,
          cubit: cubit,
          isCurrentDoctor: false,
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cubit = context.read<AllDoctorsPatientsCubit>();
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
    if (context.read<AllDoctorsPatientsCubit>().isLastPage ||
        context.read<AllDoctorsPatientsCubit>().isLastPageFilter) {
      return;
    } else {
      final maxScroll = context
          .read<AllDoctorsPatientsCubit>()
          .scrollController!
          .position
          .maxScrollExtent;
      final currentScroll = context
          .read<AllDoctorsPatientsCubit>()
          .scrollController!
          .position
          .pixels;
      const threshold = 200.0;
      if (context.read<AllDoctorsPatientsCubit>().isApplyFilterDone) {
        if ((context
                    .read<AllDoctorsPatientsCubit>()
                    .isLoadingMoreForScrollForFilter ==
                false) &&
            maxScroll - currentScroll <= threshold) {
          context
              .read<AllDoctorsPatientsCubit>()
              .isLoadingMoreForScrollForFilter = true;

          context.read<AllDoctorsPatientsCubit>().applyPatientFiltersLoadMore();
        }
      } else {
        if ((context.read<AllDoctorsPatientsCubit>().isLoadingMoreForScroll ==
                false) &&
            maxScroll - currentScroll <= threshold) {
          context.read<AllDoctorsPatientsCubit>().isLoadingMoreForScroll = true;

          context.read<AllDoctorsPatientsCubit>().loadMorePatients();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    AllDoctorsPatientsCubit cubit = AllDoctorsPatientsCubit.get(context);
    Size size = MediaQuery.of(context).size;

    final c = context.nl;
    final title = context.tr(AppStrings.allPatients);

    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          NLWineHeader(
            title: title,
            showBack: ModalRoute.of(context)?.impliesAppBarDismissal ?? true,
            titleWidget: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                animateToTopOfScreen(cubit.scrollController!);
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
            actions: [
              BlocBuilder<AllDoctorsPatientsCubit, AllDoctorsPatientsState>(
                builder: (context, state) {
                  return state.maybeWhen(
                    orElse: () {
                      return const SizedBox.shrink();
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
                      if (cubit.totalPatientInFilter == 0) {
                        return const SizedBox.shrink();
                      }
                      return FadeIn(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: nlWineGlass(radius: 12),
                          child: Directionality(
                            textDirection:
                                context.currentLocale?.languageCode == 'ar'
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            child: Text(
                              '${response.data!.data!.length} ${context.tr(AppStrings.of)} ${cubit.totalPatientInFilter}',
                              style: context.nlType.small.copyWith(
                                color: c.panelText,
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
              BlocBuilder<AllDoctorsPatientsCubit, AllDoctorsPatientsState>(
                builder: (context, state) {
                  return state.maybeWhen(
                    orElse: () {
                      return NLWineButton(
                        icon: Icons.filter_list,
                        tooltip: context.tr(AppStrings.filter),
                        onPressed: () {},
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
                    ) {
                      return NLWineButton(
                        icon: Icons.filter_list,
                        tooltip: context.tr(AppStrings.filter),
                        onPressed: () {
                          _openFilterSheet(context, cubit, response.filters);
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
          Expanded(
            child:
                BlocConsumer<AllDoctorsPatientsCubit, AllDoctorsPatientsState>(
              listener: (context, state) {
                if (!widget.openFilterOnLoad || _didAutoOpenFilter) return;
                state.maybeWhen(
                  orElse: () {},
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
                    _didAutoOpenFilter = true;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      _openFilterSheet(
                        context,
                        AllDoctorsPatientsCubit.get(context),
                        response.filters,
                      );
                    });
                  },
                );
              },
              builder: (context, state) {
                return state.maybeWhen(
                  orElse: () {
                    return const NLSkeleton(kind: NLSkeletonKind.cards);
                  },
                  error: (message) => LoadErrorView(
                    message: message,
                    onRetry: AllDoctorsPatientsCubit.get(context)
                        .getCurrentDoctorPatients,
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
                  ) {
                    return response.data!.data!.isEmpty
                        ? BlocBuilder<ThemeBloc, ThemeState>(
                            builder: (context, themeState) {
                              final isDark = themeState is ThemeLoaded &&
                                  themeState.isDarkMode;
                              return PatientsListEmptyState(
                                isDark: isDark,
                                isFiltered: true,
                                title: context.tr(AppStrings.noPatientsFound),
                                subtitle: context.tr(
                                  AppStrings.nothingMatchesCurrentFilters,
                                ),
                                hint: context.tr(
                                  AppStrings.useFilterIconToChangeCriteria,
                                ),
                              );
                            },
                          )
                        : isApplyFilterLoading
                            ? const NLSkeleton(kind: NLSkeletonKind.cards)
                            : ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                shrinkWrap: true,
                                controller: cubit.scrollController,
                                scrollDirection: Axis.vertical,
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  12,
                                  12,
                                  50,
                                ),
                                itemCount: response.data!.data!.length,
                                itemBuilder: (BuildContext context, int index) {
                                  var patient = response.data!.data![index];
                                  // A case can come without its doctor, and
                                  // the card draws the first letter of the
                                  // name when there is no picture.
                                  final doctor = patient.doctor;
                                  final drFirstName =
                                      doctor?.firstName ?? AppStrings.empty;
                                  final outcomeStatus =
                                      patient.sections?.outcomeStatus ?? false;
                                  return PatientCard(
                                    patientName:
                                        patient.name ?? AppStrings.empty,
                                    drFirstName: drFirstName,
                                    isAllDataOpen: false,
                                    width: double.infinity,
                                    homeDataModel: widget.homeDataModel,
                                    accountVerification:
                                        widget.accountVerification,
                                    doctorId: '${doctor?.id ?? ''}',
                                    updatedAt:
                                        patient.updatedAt ?? AppStrings.empty,
                                    drLastName:
                                        doctor?.lastName ?? AppStrings.empty,
                                    hospital: hospitalText(patient.hospital),
                                    currentDoctorModel:
                                        widget.currentDoctorModel,
                                    currentDoctorPoints:
                                        widget.currentDoctorPoints,
                                    currentDoctorRole: widget.currentDoctorRole,
                                    isSyndicateCardRequired:
                                        doctor?.isSyndicateCardRequired ??
                                            AppStrings.empty,
                                    doctorImage: doctor?.image ??
                                        (drFirstName.isEmpty
                                            ? AppStrings.empty
                                            : null),
                                    isOutcomeStatus: outcomeStatus,
                                    submitStatus: patient.sections == null
                                        ? false
                                        : patient.sections!.submitStatus ??
                                            false,
                                    onOutcomeTap: () {
                                      navigatorKey.currentState?.pushNamed(
                                        AppRoutes.outcome,
                                        arguments:
                                            AppRoutesArgs.outcomeRouteArgs(
                                          verified: widget.accountVerification,
                                          outcomeStatus: outcomeStatus,
                                          patientName: patient.name.toString(),
                                          patientId: patient.id.toString(),
                                          currentDoctorModel:
                                              widget.currentDoctorModel,
                                          doctorId: '${doctor?.id ?? ''}',
                                          isSyndicateCardRequired:
                                              widget.isSyndicateCardRequired,
                                          currentDoctorRole:
                                              widget.currentDoctorRole,
                                          currentDoctorPoints:
                                              widget.currentDoctorPoints,
                                          homeDataModel: widget.homeDataModel,
                                        ),
                                      );
                                    },
                                    onAddCommentTap: () {
                                      navigatorKey.currentState?.pushNamed(
                                        AppRoutes.comments,
                                        arguments: AppRoutesArgs
                                            .patientCommentsRouteArgs(
                                          patientId: patient.id.toString(),
                                          currentDoctorModel:
                                              widget.currentDoctorModel,
                                          verified: widget.accountVerification,
                                          patientName: patient.name.toString(),
                                          currentDoctorPoints:
                                              widget.currentDoctorPoints,
                                          isSyndicateCardRequired:
                                              widget.isSyndicateCardRequired,
                                          currentDoctorRole:
                                              widget.currentDoctorRole,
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
                                          currentDoctorRole:
                                              widget.currentDoctorRole,
                                          homeDataModel: widget.homeDataModel,
                                          isAllDataOpen: false,
                                        ),
                                      );
                                    },
                                  );
                                },
                              );
                  },
                );
              },
            ),
          ),
          SizedBox(height: 10.h),
          BlocBuilder<AllDoctorsPatientsCubit, AllDoctorsPatientsState>(
            builder: (context, state) {
              return state.maybeWhen(
                orElse: () {
                  return const SizedBox.shrink();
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
      // Everyone's patients: administrators only, as on the server.
      floatingActionButton: !isAdmin(widget.currentDoctorRole)
          ? null
          : PermissionGuard(
        permission:
            AppPermissions.viewExportPatientsButtonInAllPatientsForAdmin,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            BlocConsumer<AllDoctorsPatientsCubit, AllDoctorsPatientsState>(
              listener: (context, state) {
                state.maybeWhen(
                  orElse: () {},
                  loaded: (response,
                      isSeeMore,
                      message,
                      isApplyFilterLoading,
                      isApplyFilterLoaded,
                      isExportLoading,
                      isExportLoaded,
                      fileUrl) {
                    if (message != '') {
                      customSnackBar(context: context, message: message);
                    }
                  },
                );
              },
              builder: (context, state) {
                return state.maybeWhen(
                  orElse: () => FloatingActionButton(
                    onPressed: () {
                      // Export patients (filtered or all)
                      cubit.exportFilteredPatients(false);
                    },
                    backgroundColor: c.primary,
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
                  ) {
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
                              cubit.exportFilteredPatients(false);
                            },
                      backgroundColor: c.primary,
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
            BlocBuilder<AllDoctorsPatientsCubit, AllDoctorsPatientsState>(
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
                            backgroundColor: c.primary,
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
  }
}
