import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/features/agreements/agreements.dart';
import 'package:egy_akin/app/routes/desktop_route_overlay.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/outcome/presentation/widgets/if_outcome_not_submitted.dart';
import 'package:egy_akin/features/outcome/presentation/widgets/if_outcome_submitted.dart';
import 'package:egy_akin/features/record/presentation/cubit/record_cubit.dart';
import 'package:egy_akin/features/record/presentation/pages/record_screen.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/outcome/presentation/widgets/desktop/desktop_outcome.dart';
import 'dart:ui' as ui;

import '../../../../exports.dart';
import 'package:egy_akin/features/record/presentation/widgets/ai_section_checks_dialog.dart';

class OutcomeScreen extends StatefulWidget {
  final bool accountVerification;
  final bool outcomeStatus;
  final String patientName;
  final String patientId;
  final String doctorId;
  final DoctorModel currentDoctorModel;
  final String isSyndicateCardRequired;
  final String currentDoctorRole;
  final int currentDoctorPoints;
  final HomeModelResponse homeDataModel;

  const OutcomeScreen({
    super.key,
    required this.outcomeStatus,
    required this.patientName,
    required this.patientId,
    required this.accountVerification,
    required this.doctorId,
    required this.currentDoctorModel,
    required this.isSyndicateCardRequired,
    required this.currentDoctorRole,
    required this.currentDoctorPoints,
    required this.homeDataModel,
  });

  @override
  State<OutcomeScreen> createState() => _OutcomeScreenState();
}

class _OutcomeScreenState extends State<OutcomeScreen> {
  @override
  void initState() {
    context.read<OutcomeCubit>().getOutcome(widget.patientId);
    super.initState();
  }

  String get _displayPatientName {
    final canViewName =
        widget.currentDoctorModel.id.toString() == widget.doctorId.toString() ||
            PermissionHelper.canPermission(AppPermissions.viewPatientsName);
    return canViewName
        ? widget.patientName.toString()
        : convertTextToSymbols(widget.patientName);
  }

  Future<void> _openVoice(OutcomeCubit outcomeCubit) async {
    if (!await Agreements.ensure(context, Agreement.ai) || !mounted) return;
    final result = await pushPageOrDialog<Object?>(
      context,
      name: AppRoutes.voiceRecord,
      width: 480,
      barrierDismissible: false,
      builder: (_) => BlocProvider(
        create: (_) => sl<RecordCubit>(),
        child: RecordScreen(
          questions: outcomeCubit.questionModelList,
          source: 'outcome',
          sectionId: '8',
          aiMode: 'voice',
          aiHintHtml: outcomeCubit.outcomeAiHint,
          aiVoiceTime: outcomeCubit.outcomeAiVoiceTime,
          patientId: widget.patientId.toString(),
        ),
      ),
    );

    if (result is Map<String, dynamic>) {
      outcomeCubit.applyVoiceAnswers(result);
      if (mounted && outcomeCubit.aiKeptOwnAnswers) {
        customSnackBar(
          context: context,
          message: context.tr(AppStrings.aiKeptYourAnswers),
        );
      }
      if (mounted) {
        await showAiSectionChecks(
          context,
          result,
          outcomeCubit.questionModelList,
        );
      }
    }
  }

  void _openPatientSections() {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.patientSections,
      arguments: AppRoutesArgs.patientSectionsRouteArguments(
        patientId: widget.patientId,
        currentDoctorModel: widget.currentDoctorModel,
        currentDoctorPoints: widget.currentDoctorPoints,
        currentDoctorRole: widget.currentDoctorRole,
        homeDataModel: widget.homeDataModel,
        isAllDataOpen: widget.currentDoctorModel.id.toString() !=
            widget.doctorId.toString(),
      ),
    );
  }

  Widget _buildBody(OutcomeCubit cubit) {
    return widget.outcomeStatus
        ? IfOutcomeSubmitted(
            cubit: cubit,
            currentDoctorModel: widget.currentDoctorModel,
            doctorId: widget.doctorId,
            accountVerification: widget.accountVerification,
            isSyndicateCardRequired: widget.isSyndicateCardRequired,
            currentDoctorRole: widget.currentDoctorRole,
            currentDoctorPoints: widget.currentDoctorPoints,
            homeDataModel: widget.homeDataModel,
          )
        : IfOutcomeNotSubmitted(
            cubit: cubit,
            outcomeStatus: widget.outcomeStatus,
            accountVerification: widget.accountVerification,
            patientId: widget.patientId,
            isSyndicateCardRequired: widget.isSyndicateCardRequired,
            currentDoctorModel: widget.currentDoctorModel,
            doctorId: widget.doctorId,
            homeDataModel: widget.homeDataModel,
          );
  }

  /// Desktop (≥ 900px): breadcrumb and title, then the questions card with
  /// two questions per row and the footer (see `desktop_outcome.dart`).
  Widget _buildDesktop(BuildContext context) {
    final cubit = OutcomeCubit.get(context);
    return Material(
      color: context.tokens.page,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BlocBuilder<OutcomeCubit, OutcomeState>(
            builder: (context, _) {
              final showMic =
                  !widget.outcomeStatus && cubit.outcomeAiMode == 'voice';
              return DesktopOutcomeHeader(
                patientName: _displayPatientName,
                submitted: widget.outcomeStatus,
                onBack: () => Navigator.of(context).maybePop(),
                onOpenPatient: _openPatientSections,
                voiceButton: showMic
                    ? AppButton.tinted(
                        label: context.tr(AppStrings.fillByVoice),
                        icon: Icons.mic_none_rounded,
                        onPressed: () => _openVoice(cubit),
                      )
                    : null,
              );
            },
          ),
          Expanded(child: _buildBody(cubit)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (context.isDesktopLayout) return _buildDesktop(context);
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final c = context.nl;
        final scaffold = HomeDashboardColors.scaffold(isDark);
        final title = context.tr(AppStrings.outcome);
        final OutcomeCubit cubit = OutcomeCubit.get(context);
        final displayName = _displayPatientName;
        final isArabicName =
            RegExp(r'[\u0600-\u06FF]').hasMatch(widget.patientName);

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
            backgroundColor: scaffold,
            body: Column(
              children: [
                NLWineHeader(
                  title: title,
                  onBack: () => Navigator.of(context).maybePop(),
                  titleWidget: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PageFromLine(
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
                      const SizedBox(height: 4),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _openPatientSections,
                          borderRadius: BorderRadius.circular(99),
                          child: Ink(
                            decoration: nlWineGlass(radius: 99),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(8, 4, 6, 4),
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.person_rounded,
                                      size: 15,
                                      color: c.panelAccent,
                                    ),
                                    const SizedBox(width: 5),
                                    Flexible(
                                      child: Tooltip(
                                        message: widget.patientName,
                                        child: Text(
                                          displayName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textDirection: isArabicName
                                              ? ui.TextDirection.rtl
                                              : ui.TextDirection.ltr,
                                          style: context.nlType.small.copyWith(
                                            fontSize: 12.5,
                                            height: 1.3,
                                            fontWeight: FontWeight.w600,
                                            color: c.panelText,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 16,
                                      color: c.panelMuted,
                                      textDirection: Directionality.of(context),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    BlocBuilder<OutcomeCubit, OutcomeState>(
                      builder: (context, _) {
                        final outcomeCubit = OutcomeCubit.get(context);
                        final showMic =
                            !widget.outcomeStatus &&
                            outcomeCubit.outcomeAiMode == 'voice';
                        if (!showMic) return const SizedBox.shrink();
                        return _OutcomeAiActionButton(
                          icon: Icons.mic_rounded,
                          onTap: () => _openVoice(outcomeCubit),
                        );
                      },
                    ),
                  ],
                ),
                Expanded(child: _buildBody(cubit)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OutcomeAiActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _OutcomeAiActionButton({required this.icon, required this.onTap});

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
