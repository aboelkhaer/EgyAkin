import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/widgets/load_error_view.dart';
import 'package:egy_akin/features/agreements/agreements.dart';
import 'package:egy_akin/app/routes/desktop_route_overlay.dart';
import 'package:egy_akin/features/ai_form_upload/presentation/pages/ai_form_upload_screen.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/patient_section_details/presentation/widgets/build_dose_section.dart';
import 'package:egy_akin/features/patient_section_details/presentation/widgets/build_section_details_if_final_submit_false.dart';
import 'package:egy_akin/features/patient_section_details/presentation/widgets/build_section_details_if_final_submit_true.dart';
import 'package:egy_akin/features/patient_section_details/data/models/patient_recommendation_model.dart';
import 'package:egy_akin/features/record/presentation/cubit/record_cubit.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/features/record/domain/voice_language.dart';
import 'package:egy_akin/features/record/presentation/pages/record_screen.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';

import '../../../../exports.dart';
import 'package:egy_akin/features/record/presentation/widgets/ai_section_checks_dialog.dart';

/// iOS edge-swipe pops with a null result; this route fills in the
/// section-completed flag so the patients list still updates.
class SectionDetailsPageRoute extends MaterialPageRoute<bool> {
  SectionDetailsPageRoute({required super.builder, super.settings});

  bool Function()? resultFallback;

  @override
  bool didPop(bool? result) {
    return super.didPop(result ?? resultFallback?.call());
  }
}

class PatientSectionDetailsScreen extends StatefulWidget {
  final DoctorModel currentDoctorModel;
  final SectionModel sectionModel;
  final bool finalSubmitStatus;
  final String patientId;
  final String doctorId;
  final HomeModelResponse homeDataModel;
  final String currentDoctorRole;
  final int currentDoctorPoints;
  final bool isAllDataOpen;

  /// Shown inside the desktop patient page instead of as its own page: no
  /// back button or page header, just the section's title row and questions.
  final bool embedded;

  /// Muted line under the title when [embedded] (e.g. "Section 5 of 8").
  final String? embeddedSubtitle;
  const PatientSectionDetailsScreen({
    super.key,
    required this.currentDoctorModel,
    required this.sectionModel,
    required this.finalSubmitStatus,
    required this.patientId,
    required this.doctorId,
    required this.currentDoctorRole,
    required this.currentDoctorPoints,
    required this.homeDataModel,
    required this.isAllDataOpen,
    this.embedded = false,
    this.embeddedSubtitle,
  });

  @override
  State<PatientSectionDetailsScreen> createState() =>
      _PatientSectionDetailsScreenState();
}

class _PatientSectionDetailsScreenState
    extends State<PatientSectionDetailsScreen> {
  late TextEditingController _recommendationController;
  final GlobalKey<FormState> _recommendationFormKey = GlobalKey<FormState>();
  bool _isAddingRecommendation = false;

  /// Patient final-submit locks editing, unless this section is always_open.
  /// - finalSubmit=false                   → always editable
  /// - finalSubmit=true + alwaysOpen=true  → editable
  /// - finalSubmit=true + alwaysOpen=false → read-only
  bool get _isSectionAlwaysOpen => widget.sectionModel.alwaysOpen == true;

  bool get _isEditingLocked =>
      widget.finalSubmitStatus && !_isSectionAlwaysOpen;

  /// Editable form vs read-only summary. Ownership is NOT used here —
  /// finalSubmit / always_open alone decide lock state.
  bool get _canEditSection {
    if (widget.currentDoctorRole == AppStrings.roleAdmin) return true;
    if (!widget.finalSubmitStatus) return true;
    return _isSectionAlwaysOpen;
  }

  void _load() {
    if (widget.sectionModel.sectionId == 12) {
      context
          .read<PatientSectionDetailsCubit>()
          .getMedicationSection(widget.patientId.toString());
    } else {
      context.read<PatientSectionDetailsCubit>().getPatientSectionDetails(
          widget.sectionModel.sectionId.toString(),
          widget.patientId.toString());
    }
  }

  @override
  void initState() {
    _recommendationController = TextEditingController();
    _load();
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route is SectionDetailsPageRoute) {
        route.resultFallback = () =>
            PatientSectionDetailsCubit.get(context).markSectionCompletedOnPop;
      }
    });
  }

  @override
  void dispose() {
    _recommendationController.dispose();
    super.dispose();
  }

  void _showAddRecommendationBottomSheet(BuildContext context) {
    final cubit = PatientSectionDetailsCubit.get(context);
    showAppSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;

          return BlocProvider<PatientSectionDetailsCubit>.value(
            value: cubit,
            child: StatefulBuilder(
              builder: (context, setState) {
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDarkMode ? AppColors.darkCardBG : Colors.white,
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(24)),
                      boxShadow: [
                        BoxShadow(
                          color: isDarkMode
                              ? Colors.black.withOpacity(0.3)
                              : Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Form(
                          key: _recommendationFormKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        context
                                            .tr(AppStrings.addRecommendation),
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                          color: isDarkMode
                                              ? AppColors.darkTitle
                                              : Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        context.tr(AppStrings
                                            .addANewRecommendationNote),
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          color: isDarkMode
                                              ? AppColors.darkDescription
                                              : Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                  IconButton(tooltip: MaterialLocalizations.of(context).closeButtonTooltip, 
                                    onPressed: () {
                                      Navigator.pop(context);
                                      _recommendationController.clear();
                                    },
                                    icon: Icon(
                                      Icons.close,
                                      color: isDarkMode
                                          ? AppColors.darkDescription
                                          : Colors.grey[600],
                                      size: 24,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              // Form Fields
                              Container(
                                decoration: BoxDecoration(
                                  color: isDarkMode
                                      ? AppColors.darkSurface
                                      : Colors.grey[50],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    // Recommendation Content Field
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              context.tr(
                                                  AppStrings.recommendation),
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w500,
                                                color: isDarkMode
                                                    ? AppColors.darkTitle
                                                    : Colors.black87,
                                              ),
                                            ),
                                            Text(
                                              ' *',
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w500,
                                                color: context.tokens.danger,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        CustomTextFormField(
                                          title: '',
                                          textFormFieldController:
                                              _recommendationController,
                                          textInputType:
                                              TextInputType.multiline,
                                          maxLines: 5,
                                          onChanged: (value) {
                                            setState(
                                                () {}); // Trigger rebuild when text changes
                                          },
                                          validator: (value) {
                                            if (value == null ||
                                                value.trim().isEmpty) {
                                              return context.tr(AppStrings
                                                  .pleaseEnterRecommendation);
                                            }
                                            return null;
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                              // Action Button
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _recommendationController.text
                                          .trim()
                                          .isEmpty
                                      ? null
                                      : () async {
                                          // Validate form
                                          if (_isAddingRecommendation ||
                                              !_recommendationFormKey
                                              .currentState!
                                              .validate()) {
                                            return;
                                          }

                                          // Create new recommendation
                                          final newRecommendation =
                                              PatientRecommendationModel(
                                            id: DateTime.now()
                                                .millisecondsSinceEpoch
                                                .toString(),
                                            doseName: null,
                                            dose: null,
                                            route: null,
                                            frequency: null,
                                            duration: null,
                                            type: MedicineTypeEnum.note.name,
                                            content: _recommendationController
                                                .text
                                                .trim(),
                                          );

                                          // Add to list; the text stays
                                          // until it is saved
                                          final cubit = context.read<
                                              PatientSectionDetailsCubit>();
                                          _isAddingRecommendation = true;
                                          final saved = await cubit
                                              .addPatientRecommendation(
                                                newRecommendation,
                                                widget.patientId,
                                              )
                                              .whenComplete(
                                                () => _isAddingRecommendation =
                                                    false,
                                              );
                                          if (!context.mounted) return;
                                          if (!saved) {
                                            await showHintDialog(
                                              context: context,
                                              message: cubit.state.maybeMap(
                                                orElse: () => '',
                                                medicationSectionLoaded:
                                                    (value) =>
                                                        value.snackBarMessage,
                                              ),
                                              dialogType: DialogType.error,
                                            );
                                            return;
                                          }

                                          // Clear and close
                                          _recommendationController.clear();
                                          Navigator.pop(context);
                                        },
                                  style: ElevatedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    backgroundColor: _recommendationController
                                            .text
                                            .trim()
                                            .isEmpty
                                        ? Colors.grey
                                        : (isDarkMode
                                            ? AppColors.darkPrimary
                                            : AppColors.primary),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: NLIconLabel(icon: Icons.add_rounded, child: Text(
                                    context.tr(AppStrings.addRecommendation),
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  )),
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _openVoice(PatientSectionDetailsCubit cubit) async {
    if (!await Agreements.ensure(context, Agreement.ai) || !mounted) return;
    final result = await pushPageOrDialog<Object?>(
      context,
      name: AppRoutes.voiceRecord,
      width: 480,
      barrierDismissible: false,
      builder: (_) => BlocProvider(
        create: (_) => sl<RecordCubit>(),
        child: RecordScreen(
          questions: cubit.questionModelList,
          source: 'section_details',
          sectionId: widget.sectionModel.sectionId.toString(),
          aiMode: 'voice',
          aiHintHtml: cubit.sectionAiHint,
          aiVoiceTime: cubit.sectionAiVoiceTime,
          patientId: widget.patientId,
        ),
      ),
    );
    if (result is Map<String, dynamic>) {
      final filledCount = cubit.applyVoiceAnswers(result);
      if (mounted && cubit.aiKeptOwnAnswers) {
        customSnackBar(
          context: context,
          message: context.tr(AppStrings.aiKeptYourAnswers),
        );
      }
      unawaited(AppAnalytics.track('voice_entry_used', {
        'language': VoiceLanguage.lastUsed.analyticsValue,
        'filled_count': filledCount,
      }));
      if (mounted) setState(() {});
      if (mounted) {
        await showAiSectionChecks(context, result, cubit.questionModelList);
      }
    }
  }

  Future<void> _openImageAi(PatientSectionDetailsCubit cubit) async {
    if (!await Agreements.ensure(context, Agreement.ai) || !mounted) return;
    final result = await pushPageOrDialog<Object?>(
      context,
      name: AppRoutes.aiFormUpload,
      width: 640,
      barrierDismissible: false,
      builder: (_) => AiFormUploadScreen(
        sectionId: widget.sectionModel.sectionId.toString(),
        patientId: widget.patientId,
      ),
    );
    if (result is Map) {
      cubit.applyVoiceAnswers(Map<String, dynamic>.from(result));
      if (mounted && cubit.aiKeptOwnAnswers) {
        customSnackBar(
          context: context,
          message: context.tr(AppStrings.aiKeptYourAnswers),
        );
      }
      if (mounted) setState(() {});
      if (mounted) {
        await showAiSectionChecks(context, result, cubit.questionModelList);
      }
    }
  }

  Future<void> _onAddRecommendation() async {
    final hasPermission = await PermissionHelper.hasPermission(
      AppPermissions.createRecommendation,
    );
    if (!mounted) return;
    if (hasPermission) {
      _showAddRecommendationBottomSheet(context);
    } else {
      showCustomDialog(
        context: context,
        title: context.tr(AppStrings.attention),
        description:
            context.tr(AppStrings.youDontHavePermissionToCreateRecommendations),
        coloredButtonText: context.tr(AppStrings.ok),
        coloredButtonOnTap: () => Navigator.of(context).pop(),
        isNoColorShow: false,
      );
    }
  }

  /// The header actions of [build], as desktop icon buttons.
  Widget _embeddedActions(PatientSectionDetailsCubit cubit) {
    return BlocBuilder<PatientSectionDetailsCubit, PatientSectionDetailsState>(
      builder: (context, _) {
        final currentAiMode = PatientSectionDetailsCubit.get(context)
            .sectionAiMode;
        final canShowAiActions =
            !(widget.sectionModel.sectionStatus ?? false) && !_isEditingLocked;
        final buttons = <Widget>[
          if (canShowAiActions && currentAiMode == 'voice')
            AppIconButton(
              icon: Icons.mic_rounded,
              tooltip: context.tr(AppStrings.fillByVoice),
              onPressed: () => _openVoice(cubit),
            ),
          if (canShowAiActions && currentAiMode == 'image')
            AppIconButton(
              icon: Icons.image_outlined,
              tooltip: context.tr(AppStrings.fillFromImage),
              onPressed: () => _openImageAi(cubit),
            ),
          if (widget.sectionModel.sectionId == 12 && !_isEditingLocked)
            AppIconButton(
              icon: Icons.add_rounded,
              tooltip: context.tr(AppStrings.addRecommendation),
              onPressed: _onAddRecommendation,
            ),
        ];
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final b in buttons) ...[
              const SizedBox(width: AppSpace.sm),
              b,
            ],
          ],
        );
      },
    );
  }

  void _popSectionDetails(BuildContext context) {
    final cubit = PatientSectionDetailsCubit.get(context);
    Navigator.of(context).pop(cubit.markSectionCompletedOnPop);
  }

  @override
  Widget build(BuildContext context) {
    PatientSectionDetailsCubit cubit = PatientSectionDetailsCubit.get(context);

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final scaffold = HomeDashboardColors.scaffold(isDark);
        final title = widget.sectionModel.sectionName.toString();

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: isDark
              ? SystemUiOverlayStyle.light.copyWith(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: Brightness.light,
                  statusBarBrightness: Brightness.dark,
                )
              : SystemUiOverlayStyle.dark.copyWith(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: Brightness.dark,
                  statusBarBrightness: Brightness.light,
                ),
          child: Scaffold(
              backgroundColor:
                  widget.embedded ? Colors.transparent : scaffold,
              body: Column(
                children: [
                  if (widget.embedded)
                    _EmbeddedSectionHeader(
                      title: widget.sectionModel.sectionName.toString(),
                      subtitle: widget.embeddedSubtitle,
                      actions: _embeddedActions(cubit),
                    )
                  else
                  NLWineHeader(
                    title: title,
                    onBack: () => _popSectionDetails(context),
                    titleWidget: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        animateToTopOfScreen(cubit.patientSectionDetailsScrollController);
                      },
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
                    actions: [
                      BlocBuilder<
                        PatientSectionDetailsCubit,
                        PatientSectionDetailsState
                      >(
                        builder: (context, _) {
                          final currentAiMode = PatientSectionDetailsCubit.get(
                            context,
                          ).sectionAiMode;
                          final canShowAiActions =
                              !(widget.sectionModel.sectionStatus ?? false) &&
                              !_isEditingLocked;
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (canShowAiActions && currentAiMode == 'voice')
                                _SectionAiActionButton(
                                  icon: Icons.mic_rounded,
                                  onTap: () => _openVoice(cubit),
                                ),
                              if (canShowAiActions && currentAiMode == 'image')
                                _SectionAiActionButton(
                                  icon: Icons.image_outlined,
                                  onTap: () => _openImageAi(cubit),
                                ),
                              if (widget.sectionModel.sectionId == 12 &&
                                  !_isEditingLocked)
                                NLWineButton(
                                  icon: Icons.add_rounded,
                                  tooltip: context.tr(
                                    AppStrings.addRecommendation,
                                  ),
                                  onPressed: _onAddRecommendation,
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                  Expanded(
                    child: BlocConsumer<PatientSectionDetailsCubit,
                        PatientSectionDetailsState>(
                      listener: (context, state) {
                        state.maybeWhen(
                            orElse: () {},
                            medicationSectionLoaded: (
                              response,
                              changesCounter,
                              snackBarMessage,
                              dialogMessage,
                              isSubmitLoading,
                              isSubmitLoaded,
                              isSearchMedicationLoading,
                              searchForDoseInMedicationSectionResponse,
                              isDeletePatientRecommendationLoading,
                              isSeeMore,
                            ) {
                              if (snackBarMessage.isNotEmpty) {
                                customSnackBar(
                                    context: context, message: snackBarMessage);
                              }
                            });
                      },
                      builder: (context, state) {
                        return state.maybeWhen(
                          orElse: () {
                            return NLSkeleton(
                              kind: NLSkeletonKind.form,
                              count: 5,
                              framed: !widget.embedded,
                              isDark: isDark,
                            );
                          },
                          error: (message) => LoadErrorView(
                            message: message,
                            onRetry: _load,
                          ),
                          loaded: (
                            questions,
                            isSubmitLoading,
                            isSubmitted,
                            message,
                            snackbarErrorCounter,
                            isChooseFilesLoading,
                            isChooseFilesLoaded,
                            uploadFilesProgress,
                            isGetMedicationsLoading,
                            isGetMedicationsLoaded,
                            isSearchMedicationLoading,
                            counterChanges,
                            isCreateMedicationLoading,
                            isCreateMedicationLoaded,
                            dialogMessage,
                          ) {
                            // finalSubmit=false → editable
                            // finalSubmit=true + always_open → editable
                            // finalSubmit=true + !always_open → read-only
                            if (_canEditSection) {
                              return BuildSectionDetailsIfFinalSubmitFalse(
                                questions: questions,
                                patientId: widget.patientId,
                                doctorId: widget.doctorId,
                                sectionModel: widget.sectionModel,
                                homeDataModel: widget.homeDataModel,
                                currentDoctorModel: widget.currentDoctorModel,
                                finalSubmitStatus: widget.finalSubmitStatus,
                                isAllDataOpen: widget.isAllDataOpen,
                              );
                            }

                            return BuildSectionDetailsIfFinalSubmitTrue(
                              questionList: cubit.questionModelList,
                              doctorId: widget.doctorId,
                              isAllDataOpen: widget.isAllDataOpen,
                              currentDoctorId:
                                  widget.currentDoctorModel.id.toString(),
                            );
                          },
                          medicationSectionLoaded: (
                            response,
                            changesCounter,
                            snackBarMessage,
                            dialogMessage,
                            isSubmitLoading,
                            isSubmitLoaded,
                            isSearchMedicationLoading,
                            searchForDoseInMedicationSectionResponse,
                            isDeletePatientRecommendationLoading,
                            isSeeMore,
                          ) {
                            return BlocProvider<
                                PatientSectionDetailsCubit>.value(
                              value: cubit,
                              child: BuildDoseSection(
                                currentDoctorModel: widget.currentDoctorModel,
                                patientId: widget.patientId,
                                doctorId: widget.doctorId,
                                sectionModel: widget.sectionModel,
                                homeDataModel: widget.homeDataModel,
                                finalSubmitStatus: _isEditingLocked,
                              ),
                            );
                          },
                        );
                      },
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

class _EmbeddedSectionHeader extends StatelessWidget {
  const _EmbeddedSectionHeader({
    required this.title,
    required this.subtitle,
    required this.actions,
  });

  final String title;
  final String? subtitle;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.cardTitle.copyWith(
                    fontSize: 19,
                    color: t.ink,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: AppText.secondary.copyWith(color: t.muted),
                  ),
                ],
              ],
            ),
          ),
          actions,
        ],
      ),
    );
  }
}

class _SectionAiActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _SectionAiActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        NLWineButton(
          icon: icon,
          tooltip: context.tr('Fill with AI'),
          onPressed: onTap,
        ),
        PositionedDirectional(
          top: 1,
          end: 1,
          child: IgnorePointer(
            child: Container(
              width: 15,
              height: 15,
              decoration: BoxDecoration(
                color: c.panelText,
                shape: BoxShape.circle,
                border: Border.all(color: c.primary, width: 1),
              ),
              child: Icon(Icons.auto_awesome, size: 8, color: c.primary),
            ),
          ),
        ),
      ],
    );
  }
}
