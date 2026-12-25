import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/shared/widgets/no_access_view.dart';
import 'package:egy_akin/features/consultation_details/presentation/widgets/consultation_file_notice.dart';
import 'package:egy_akin/app/theme/new_look/widgets/nl_own_text.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/asked_doctors.dart';
import 'package:egy_akin/features/consultation_details/presentation/widgets/consultation_patient_facts.dart';
import 'package:egy_akin/app/services/kept_drafts.dart';
import 'package:egy_akin/app/shared/widgets/load_error_view.dart';
import 'package:egy_akin/app/shared/functions/icon_semantic_label.dart';
import 'package:egy_akin/features/consultation_details/presentation/cubit/consultation_details_state.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/consultation_details/presentation/widgets/consultation_lock_widget.dart';
import 'package:egy_akin/features/consultation_details/presentation/widgets/desktop/desktop_consultation_details_pane.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/home_patient_widgets.dart';
import 'package:readmore/readmore.dart';

import '../../../../exports.dart';

class ConsultationDetailsScreen extends StatefulWidget {
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;
  final String patientName;
  final String consultationId;
  final bool isReceivedConsultation;
  final bool isOpen;

  /// From the list row when details omit patient_info / patient_id.
  final String? patientId;

  /// Shown in the desktop consultations page beside the list, with the
  /// desktop layout: the close button calls [onClose] instead of going back,
  /// and Add doctors opens the add-doctors flow in a side panel.
  final bool embedded;
  final VoidCallback? onClose;

  const ConsultationDetailsScreen({
    super.key,
    required this.currentDoctorModel,
    required this.homeDataModel,
    required this.isReceivedConsultation,
    required this.consultationId,
    required this.patientName,
    required this.isOpen,
    this.patientId,
    this.embedded = false,
    this.onClose,
  });

  @override
  State<ConsultationDetailsScreen> createState() =>
      _ConsultationDetailsScreenState();
}

class _ConsultationDetailsScreenState extends State<ConsultationDetailsScreen> {
  /// The reply box, on a phone and on desktop. It is only emptied once the
  /// reply is sent.
  final TextEditingController _replyController = TextEditingController();

  /// Where a half-written reply waits, so opening another consultation or
  /// leaving the page does not lose it.
  late final Future<KeptDraftSlot?> _kept = sl.isRegistered<KeptDrafts>()
      ? sl<KeptDrafts>().slot('consultation-reply:${widget.consultationId}')
      : Future.value();
  Timer? _keepSoon;

  /// The last reply is in; the line goes when the next one is started.
  bool _replySent = false;

  Future<void> _bringBackReply() async {
    final kept = (await (await _kept)?.read())?['reply'];
    if (!mounted || kept is! String || _replyController.text.isNotEmpty) {
      return;
    }
    _replyController.text = kept;
  }

  void _onReplyTyped() {
    if (_replySent) setState(() => _replySent = false);
    _keepSoon?.cancel();
    _keepSoon = Timer(const Duration(milliseconds: 500), _keepReply);
  }

  Future<void> _keepReply() async {
    final text = _replyController.text;
    final slot = await _kept;
    text.trim().isEmpty ? await slot?.remove() : await slot?.write({'reply': text});
  }

  @override
  void initState() {
    super.initState();
    unawaited(_bringBackReply());
    context
        .read<ConsultationDetailsCubit>()
        .getConsultationDetails(widget.consultationId.toString());
  }

  @override
  void dispose() {
    if (_keepSoon?.isActive ?? false) {
      _keepSoon!.cancel();
      unawaited(_keepReply());
    }
    _replyController.dispose();
    super.dispose();
  }

  int get _doctorPoints {
    final raw = widget.homeDataModel.scoreValue;
    if (raw == null || raw.trim().isEmpty) return 0;
    return num.tryParse(raw.trim())?.toInt() ?? 0;
  }

  /// Prefer patient_info.id, then details.patient_id, then the list row id.
  String? _patientIdOf(GetConsultationDetailsModelResponse details) {
    final fromModel = details.patientModel?.id?.toString().trim();
    if (fromModel != null && fromModel.isNotEmpty) return fromModel;
    final fromDetails = details.patientId?.trim();
    if (fromDetails != null && fromDetails.isNotEmpty) return fromDetails;
    final fromList = widget.patientId?.trim();
    if (fromList != null && fromList.isNotEmpty) return fromList;
    return null;
  }

  void _openPatientById(String patientId) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.patientSections,
      arguments: AppRoutesArgs.patientSectionsRouteArguments(
        patientId: patientId,
        currentDoctorRole: widget.homeDataModel.role.toString(),
        currentDoctorPoints: _doctorPoints,
        currentDoctorModel: widget.currentDoctorModel,
        homeDataModel: widget.homeDataModel,
        isAllDataOpen: true,
      ),
    );
  }

  void _openPatient(PatientHomeDataModel patient) {
    final id = patient.id?.toString().trim() ?? '';
    if (id.isEmpty) return;
    _openPatientById(id);
  }

  void _openOutcome(PatientHomeDataModel patient) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.outcome,
      arguments: AppRoutesArgs.outcomeRouteArgs(
        verified: widget.homeDataModel.verified!,
        outcomeStatus: patient.sections?.outcomeStatus ?? false,
        patientName: patient.name.toString(),
        patientId: patient.id.toString(),
        currentDoctorModel: widget.currentDoctorModel,
        doctorId: patient.doctor?.id.toString() ?? '',
        isSyndicateCardRequired: widget.homeDataModel.isSyndicateCardRequired!,
        currentDoctorRole: widget.homeDataModel.role.toString(),
        currentDoctorPoints: _doctorPoints,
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
        verified: widget.homeDataModel.verified!,
        patientName: patient.name.toString(),
        currentDoctorPoints: _doctorPoints,
        currentDoctorRole: widget.homeDataModel.role.toString(),
        homeDataModel: widget.homeDataModel,
        isSyndicateCardRequired: widget.homeDataModel.isSyndicateCardRequired!,
      ),
    );
  }

  void _openDoctor(DoctorsConsultationDetailsModelResponse doctor) =>
      _openDoctorById(doctor.doctorId.toString());

  void _openDoctorById(String doctorId) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.doctorInfoView,
      arguments: AppRoutesArgs.doctorInfoViewRouteArgs(
        doctorId: doctorId,
        currentDoctorModel: widget.currentDoctorModel,
        isSyndicateCardRequired:
            widget.homeDataModel.isSyndicateCardRequired.toString(),
        accountVerification: widget.homeDataModel.verified!,
        currentDoctorRole: widget.homeDataModel.role.toString(),
        currentDoctorPoints: wholeNumber(widget.homeDataModel.scoreValue),
        homeDataModel: widget.homeDataModel,
        initialIndex: 0,
        isNavigateToTheButtonOfInformationTab: false,
      ),
    );
  }

  /// Snackbars for errors and messages, and a reload after a reply is sent.
  /// Deleted, or this doctor was taken off it: back to the list.
  Widget _closedView(BuildContext context) =>
      NoAccessView.ofAccount(context) ??
      NoAccessView(
        title: context.tr(
          'This consultation was deleted or you no longer have access to it.',
        ),
        icon: Icons.speaker_notes_off_outlined,
        button: context.tr('Back to Consultations'),
        buttonIcon: Icons.forum_outlined,
        onPressed: () {
          final close = widget.onClose;
          close == null ? Navigator.of(context).maybePop() : close();
        },
      );

  void _onStateChanged(
    BuildContext context,
    ConsultationDetailsState state,
    ConsultationDetailsCubit cubit,
  ) {
    state.maybeWhen(
      orElse: () {},
      loaded: (
        consultDetails,
        newCommentValue,
        isSendingConsultation,
        isSendedConsultation,
        message,
        isLocking,
        isLocked,
      ) {
        if (isSendedConsultation) {
          // Said above the reply box: a message at the bottom covers it.
          if (_replySent) return;
          setState(() => _replySent = true);
          _replyController.clear();
          _keepSoon?.cancel();
          unawaited(_keepReply());
          cubit.getConsultationDetails(
            widget.consultationId.toString(),
            quiet: true,
          );
        } else if (message != '') {
          customSnackBar(context: context, message: context.tr(message));
        }
      },
    );
  }

  bool _canManageLock(GetConsultationDetailsModelResponse consultDetails) =>
      !(widget.isReceivedConsultation &&
          consultDetails.doctorId.toString() !=
              widget.currentDoctorModel.id.toString());

  /// An asked doctor can only read the outcome, so its button is there once
  /// the case has one. An older server does not say.
  static bool _hasOutcome(GetConsultationDetailsModelResponse details) =>
      details.hasOutcome ?? true;

  /// "Add doctors" for the doctor who asked, "Doctors (3)" for the asked one.
  String _doctorsLabel(
    BuildContext context,
    GetConsultationDetailsModelResponse details,
  ) {
    if (_canManageLock(details)) return context.tr(AppStrings.addDoctors);
    final n = (details.asked ?? const []).where((d) => !d.isRemoved).length;
    return n == 0
        ? context.tr(AppStrings.doctors)
        : context.tr('Doctors ({n})').replaceAll('{n}', '$n');
  }

  /// [asPage]: opened on its own on desktop (not beside the list), so it
  /// fills the page and the back button closes it.
  Widget _buildDesktop(
    BuildContext context,
    ConsultationDetailsCubit cubit, {
    bool asPage = false,
  }) {
    final t = context.tokens;
    return Material(
      color: asPage ? t.page : t.surface,
      child: BlocConsumer<ConsultationDetailsCubit, ConsultationDetailsState>(
        listener: (context, state) => _onStateChanged(context, state, cubit),
        builder: (context, state) {
          return state.maybeWhen(
            orElse: () => const Center(
              child: CircularProgressIndicator(strokeWidth: 2.4),
            ),
            error: (message) => cubit.refused
                ? _closedView(context)
                : LoadErrorView(
                  message: message,
                  onRetry: () => cubit.getConsultationDetails(
                    widget.consultationId.toString(),
                  ),
                  showBack: asPage,
                ),
            loaded: (
              consultDetails,
              newConsultationValue,
              isSendingConsultation,
              isSendedConsultation,
              message,
              isLocking,
              isLocked,
            ) {
              // A closed consultation stops opening the file after a while.
              final fileOpen = consultDetails.fileOpen != false;
              final patient = fileOpen ? consultDetails.patientModel : null;
              final patientId = fileOpen ? _patientIdOf(consultDetails) : null;
              return DesktopConsultationDetailsPane(
                details: consultDetails,
                patientName: widget.patientName,
                currentDoctorId: widget.currentDoctorModel.id.toString(),
                canManageLock: _canManageLock(consultDetails),
                showAddDoctors: !isLocked && patientId != null,
                isLocking: isLocking,
                isSending: isSendingConsultation,
                isReplySent: _replySent,
                replyController: _replyController,
                onReplyChanged: (val) {
                  _onReplyTyped();
                  cubit.newConsultation = val;
                  cubit.newConsultationValueChanged(val);
                },
                onSend: () => _onSendReply(
                  cubit: cubit,
                  consultDetails: consultDetails,
                  reply: _replyController.text,
                ),
                onToggleLock: _toggleConsultationLock,
                onAddDoctors: () => _openAddDoctorsPanel(consultDetails),
                asPage: asPage,
                onClose: widget.onClose ??
                    (asPage ? () => Navigator.of(context).maybePop() : () {}),
                onOpenPatient: patientId == null
                    ? null
                    : () => _openPatientById(patientId),
                onOutcome: patient == null || !_hasOutcome(consultDetails)
                    ? null
                    : () => _openOutcome(patient),
                onAddComment: patient == null
                    ? null
                    : () => _openComments(patient),
                onDoctorTap: _openDoctor,
                onAskedDoctorTap: (doctor) => _openDoctorById(doctor.id),
              );
            },
          );
        },
      ),
    );
  }

  void _toggleConsultationLock() async {
    final cubit = context.read<ConsultationDetailsCubit>();
    final currentState = cubit.state;

    bool currentIsOpen = true;
    if (currentState.maybeWhen(
      loaded: (consultDetails, newCommentValue, isSendingConsultation,
          isSendedConsultation, message, isLocking, isLocked) {
        currentIsOpen = consultDetails.isOpen ?? true;
        return true;
      },
      orElse: () => false,
    )) {
      await cubit.lockOrUnlockConsultation(
        widget.consultationId,
        !currentIsOpen,
      );
    }
  }

  /// Desktop: the add-doctors flow in a side panel; the details reload when
  /// it closes so new doctors show up.
  Future<void> _openAddDoctorsPanel(
    GetConsultationDetailsModelResponse consultDetails,
  ) async {
    final cubit = context.read<ConsultationDetailsCubit>();
    await showAppSidePanel<void>(
      context: context,
      width: 520,
      builder: (_) => BlocProvider<SendConsultationCubit>(
        create: (_) => sl<SendConsultationCubit>(),
        child: SendConsultationScreen(
          homeDataModel: widget.homeDataModel,
          currentDoctorModel: widget.currentDoctorModel,
          patientId: consultDetails.patientModel!.id.toString(),
          isSendConsultation: true,
          groupId: '',
          isForAddNewDoctors: true,
          consultationId: widget.consultationId,
          ownerOfConsultationId: consultDetails.doctorId.toString(),
        ),
      ),
    );
    if (!mounted || cubit.isClosed) return;
    cubit.getConsultationDetails(widget.consultationId);
  }

  void _onSendReply({
    required ConsultationDetailsCubit cubit,
    required GetConsultationDetailsModelResponse consultDetails,
    required String reply,
  }) {
    if (!widget.homeDataModel.verified!) {
      showCustomDialog(
        context: context,
        title: context.tr(AppStrings.emailVerification),
        description: context
            .tr(AppStrings.toAddConsultationYouMustVerifyYourEmailAddress),
        noColoredButtonOnTap: () => Navigator.of(context).pop(),
        coloredButtonText: context.tr(AppStrings.verify),
        noColoredButtonText: context.tr(AppStrings.cancel),
        coloredButtonOnTap: () {
          Navigator.of(context).pop();
          navigatorKey.currentState?.pushNamed(
            AppRoutes.emailVerification,
            arguments: AppRoutesArgs.emailVerificationRouteArgs(
              currentDoctorModel: widget.currentDoctorModel,
            ),
          );
        },
      );
      return;
    }

    // Who may answer is the server's word ([canReply]): a doctor invited to
    // this consultation answers before their card is checked.
    cubit.addConsultationReply(
      consultationId: consultDetails.id.toString(),
      reply: reply,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = ConsultationDetailsCubit.get(context);
    if (widget.embedded) return _buildDesktop(context, cubit);
    if (context.isDesktopLayout) {
      return _buildDesktop(context, cubit, asPage: true);
    }

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final scaffold = HomeDashboardColors.scaffold(isDark);
        final primary = HomeDashboardColors.primary(isDark);
        final titleColor = HomeDashboardColors.title(isDark);
        final muted = HomeDashboardColors.subtitle(isDark);

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: isDark
              ? SystemUiOverlayStyle.light
                  .copyWith(statusBarColor: Colors.transparent)
              : SystemUiOverlayStyle.dark
                  .copyWith(statusBarColor: Colors.transparent),
          child: Scaffold(
            backgroundColor: scaffold,
            body:
                BlocConsumer<ConsultationDetailsCubit, ConsultationDetailsState>(
              listener: (context, state) =>
                  _onStateChanged(context, state, cubit),
              builder: (context, state) {
                return state.maybeWhen(
                  orElse: () => _LoadingView(isDark: isDark, primary: primary),
                  error: (message) => cubit.refused
                      ? _closedView(context)
                      : LoadErrorView(
                        message: message,
                        onRetry: () => cubit.getConsultationDetails(
                          widget.consultationId.toString(),
                        ),
                        showBack: true,
                      ),
                  loaded: (
                    consultDetails,
                    newConsultationValue,
                    isSendingConsultation,
                    isSendedConsultation,
                    message,
                    isLocking,
                    isLocked,
                  ) {
                    final isOpen = consultDetails.isOpen ?? true;
                    final replies = (consultDetails.consultationDoctors ?? [])
                        .where((d) =>
                            d.reply != null &&
                            d.reply != 'No reply available remove this')
                        .toList();
                    final canManageLock = _canManageLock(consultDetails);
                    final canReply = consultDetails.canReply ?? true;

                    return Column(
                      children: [
                        _Header(
                          isDark: isDark,
                          scaffold: scaffold,
                          primary: primary,
                          titleColor: titleColor,
                          muted: muted,
                          // Opened from a link or right after sending, there
                          // is no list row to take the name from.
                          patientName: widget.patientName.trim().isNotEmpty
                              ? widget.patientName
                              : consultDetails.patientName ??
                                  consultDetails.patientModel?.name ??
                                  '',
                          isOpen: isOpen,
                          showDoctorsAction:
                              !isLocked && consultDetails.fileOpen != false,
                          doctorsLabel: _doctorsLabel(context, consultDetails),
                          doctorsIcon: canManageLock
                              ? Icons.person_add_alt_1_outlined
                              : Icons.group_outlined,
                          onBack: () => Navigator.of(context).maybePop(),
                          onDoctorsTap: () async {
                            await navigatorKey.currentState?.pushNamed(
                              AppRoutes.sendConsultation,
                              arguments:
                                  AppRoutesArgs.sendConsultationRouteArgs(
                                homeDataModel: widget.homeDataModel,
                                currentDoctorModel: widget.currentDoctorModel,
                                patientId: consultDetails.patientModel!.id
                                    .toString(),
                                isSendConsultation: true,
                                groupId: '',
                                isForAddNewDoctors: true,
                                consultationId: widget.consultationId,
                                ownerOfConsultationId:
                                    consultDetails.doctorId.toString(),
                              ),
                            );
                            // Doctors and the note added there show here.
                            if (!mounted || cubit.isClosed) return;
                            cubit.getConsultationDetails(widget.consultationId);
                          },
                        ),
                        Expanded(
                          child: Stack(
                            children: [
                              ListView(
                                physics: const BouncingScrollPhysics(),
                                padding: EdgeInsets.fromLTRB(
                                  14.w,
                                  8.h,
                                  14.w,
                                  isOpen && canReply ? 100.h : 24.h,
                                ),
                                children: [
                                  if (canManageLock)
                                    ConsultationLockWidget(
                                      isLocked: !isOpen,
                                      isLoading: isLocking,
                                      onToggle: _toggleConsultationLock,
                                    ),
                                  if (canManageLock) SizedBox(height: 12.h),
                                  _SectionLabel(
                                    isDark: isDark,
                                    title:
                                        context.tr('Question').toUpperCase(),
                                  ),
                                  SizedBox(height: 8.h),
                                  _MessageCard(
                                    isDark: isDark,
                                    primary: primary,
                                    message:
                                        consultDetails.consultMessage ?? '',
                                  ),
                                  SizedBox(height: 16.h),
                                  _SectionLabel(
                                    isDark: isDark,
                                    title: context
                                        .tr(AppStrings.patient)
                                        .toUpperCase(),
                                  ),
                                  SizedBox(height: 8.h),
                                  if (consultDetails.patientNumbers != null ||
                                      consultDetails.patientModel != null) ...[
                                    ConsultationPatientFacts(
                                      numbers: consultDetails.patientNumbers,
                                      patient: consultDetails.patientModel,
                                    ),
                                    SizedBox(height: 8.h),
                                  ],
                                  ConsultationFileNotice(
                                    details: consultDetails,
                                  ),
                                  if (consultDetails.patientModel != null &&
                                      consultDetails.fileOpen != false)
                                    HomePatientCard(
                                      isDark: isDark,
                                      patient: consultDetails.patientModel!,
                                      showOutcome: _hasOutcome(consultDetails),
                                      onAddCommentTap: () => _openComments(
                                        consultDetails.patientModel!,
                                      ),
                                      onOutcomeTap: () => _openOutcome(
                                        consultDetails.patientModel!,
                                      ),
                                      onTap: () => _openPatient(
                                        consultDetails.patientModel!,
                                      ),
                                    ),
                                  if ((consultDetails.asked ?? const [])
                                      .isNotEmpty) ...[
                                    SizedBox(height: 16.h),
                                    _SectionLabel(
                                      isDark: isDark,
                                      title: context
                                          .tr('Doctors asked')
                                          .toUpperCase(),
                                    ),
                                    SizedBox(height: 4.h),
                                    AskedDoctorsList(
                                      asked: consultDetails.asked!,
                                      onTap: (doctor) =>
                                          _openDoctorById(doctor.id),
                                    ),
                                  ],
                                  SizedBox(height: 18.h),
                                  _SectionLabel(
                                    isDark: isDark,
                                    title: context
                                        .tr(AppStrings.replies)
                                        .toUpperCase(),
                                    trailing: replies.isEmpty
                                        ? null
                                        : _CountPill(
                                            isDark: isDark,
                                            primary: primary,
                                            count: replies.length,
                                          ),
                                  ),
                                  SizedBox(height: 8.h),
                                  if (replies.isEmpty)
                                    _EmptyReplies(isDark: isDark, muted: muted)
                                  else
                                    ...replies.map(
                                      (doctorConsultation) => Padding(
                                        padding: EdgeInsets.only(bottom: 10.h),
                                        child: _ReplyCard(
                                          isDark: isDark,
                                          primary: primary,
                                          titleColor: titleColor,
                                          muted: muted,
                                          reply: doctorConsultation,
                                          isCurrentDoctor: doctorConsultation
                                                  .doctorId
                                                  .toString() ==
                                              widget.currentDoctorModel.id
                                                  .toString(),
                                          onDoctorTap: () =>
                                              _openDoctor(doctorConsultation),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              if (isOpen && canReply)
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  child: _ReplyComposer(
                                    isDark: isDark,
                                    primary: primary,
                                    isSending: isSendingConsultation,
                                    isSent: _replySent,
                                    controller: _replyController,
                                    onChanged: (val) {
                                      _onReplyTyped();
                                      cubit.newConsultation = val;
                                      cubit.newConsultationValueChanged(val);
                                    },
                                    onSend: () => _onSendReply(
                                      cubit: cubit,
                                      consultDetails: consultDetails,
                                      reply: _replyController.text,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final bool isDark;
  final Color scaffold;
  final Color primary;
  final Color titleColor;
  final Color muted;
  final String patientName;
  final bool isOpen;
  final bool showDoctorsAction;
  final String doctorsLabel;
  final IconData doctorsIcon;
  final VoidCallback onBack;
  final VoidCallback onDoctorsTap;

  const _Header({
    required this.isDark,
    required this.scaffold,
    required this.primary,
    required this.titleColor,
    required this.muted,
    required this.patientName,
    required this.isOpen,
    required this.showDoctorsAction,
    required this.doctorsLabel,
    required this.doctorsIcon,
    required this.onBack,
    required this.onDoctorsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            HomeDashboardColors.header(isDark),
            scaffold,
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(14.w, 4.h, 14.w, 10.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _RoundIconButton(
                    isDark: isDark,
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: onBack,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: PageFromLine(
                      color: isDark ? Colors.white70 : const Color(0xFF5E5559),
                      child: Text(
                        context.nameInLine(patientName),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          color: titleColor,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                  ),
                  if (showDoctorsAction) ...[
                    SizedBox(width: 8.w),
                    _HeaderActionButton(
                      isDark: isDark,
                      primary: primary,
                      icon: doctorsIcon,
                      label: doctorsLabel,
                      onTap: onDoctorsTap,
                    ),
                  ],
                ],
              ),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: isOpen
                          ? HomeDashboardColors.success
                              .withOpacity(isDark ? 0.18 : 0.12)
                          : HomeDashboardColors.danger
                              .withOpacity(isDark ? 0.18 : 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isOpen ? Icons.lock_open_rounded : Icons.lock_rounded,
                          size: 12.sp,
                          color: isOpen
                              ? HomeDashboardColors.success
                              : HomeDashboardColors.danger,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          consultationStateText(context, isOpen: isOpen),
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                            color: isOpen
                                ? HomeDashboardColors.success
                                : HomeDashboardColors.danger,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Flexible(
                    child: Text(
                      context.tr(AppStrings.consultationDetails),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: muted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final VoidCallback onTap;

  const _RoundIconButton({
    required this.isDark,
    required this.icon,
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
      color: isDark ? const Color(0xFF3A3337) : Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 36.w,
          height: 36.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isDark ? const Color(0xFF463E42) : const Color(0xFFEFE9DE),
            ),
          ),
          child: Icon(
            icon,
            size: 16.sp,
            color: HomeDashboardColors.title(isDark),
            textDirection: Directionality.of(context),
          ),
        ),
      ),
    ),
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _HeaderActionButton({
    required this.isDark,
    required this.primary,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? Colors.white.withOpacity(0.1) : Colors.white.withOpacity(0.75),
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          child: Row(
            children: [
              Icon(icon, size: 14.sp, color: primary),
              SizedBox(width: 4.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final bool isDark;
  final String title;
  final Widget? trailing;

  const _SectionLabel({
    required this.isDark,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final color = HomeDashboardColors.subtitle(isDark);
    final line = HomeDashboardColors.border(isDark);

    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 10.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
            color: color,
          ),
        ),
        if (trailing != null) ...[
          SizedBox(width: 8.w),
          trailing!,
        ],
        SizedBox(width: 10.w),
        Expanded(child: Container(height: 1, color: line)),
      ],
    );
  }
}

class _CountPill extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final int count;

  const _CountPill({
    required this.isDark,
    required this.primary,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: primary.withOpacity(isDark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count',
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w700,
          color: primary,
        ),
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final String message;

  const _MessageCard({
    required this.isDark,
    required this.primary,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: HomeDashboardDecor.card(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28.w,
                height: 28.w,
                decoration: BoxDecoration(
                  color: primary.withOpacity(isDark ? 0.2 : 0.12),
                  borderRadius: BorderRadius.circular(9.r),
                ),
                child: Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 14.sp,
                  color: primary,
                ),
              ),
              SizedBox(width: 8.w),
              Flexible(
                child: Text(
                  context.tr(AppStrings.consultationRequest),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: HomeDashboardColors.title(isDark),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          ReadMoreText(
            message,
            textDirection: NLOwnText.directionOf(message),
            textAlign: Directionality.of(context) == TextDirection.rtl
                ? TextAlign.right
                : TextAlign.left,
            trimMode: TrimMode.Line,
            trimLines: 3,
            colorClickableText: primary,
            trimCollapsedText: ' ${context.tr(AppStrings.seeMore)} ',
            trimExpandedText: ' ${context.tr(AppStrings.seeLess)} ',
            moreStyle: TextStyle(
              fontWeight: FontWeight.w700,
              color: primary,
              fontSize: 11.sp,
            ),
            lessStyle: TextStyle(
              fontWeight: FontWeight.w700,
              color: primary,
              fontSize: 11.sp,
            ),
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 12.sp,
              height: 1.45,
              color: HomeDashboardColors.subtitle(isDark),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReplyCard extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final Color titleColor;
  final Color muted;
  final DoctorsConsultationDetailsModelResponse reply;
  final bool isCurrentDoctor;
  final VoidCallback onDoctorTap;

  const _ReplyCard({
    required this.isDark,
    required this.primary,
    required this.titleColor,
    required this.muted,
    required this.reply,
    required this.isCurrentDoctor,
    required this.onDoctorTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: HomeDashboardDecor.card(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onDoctorTap,
                child: Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: primary.withOpacity(isDark ? 0.2 : 0.12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: reply.doctorId == null
                      ? Center(
                          child: Text(
                            (reply.doctorFirstName ?? 'D')[0].toUpperCase(),
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.sp,
                              color: primary,
                            ),
                          ),
                        )
                      : CustomCachedNetworkImage(
                          imageUrl: reply.doctorImage.toString(),
                          height: 36.w,
                          width: 36.w,
                        ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            doctorName(
                              firstName: reply.doctorFirstName ?? '',
                              lastName: reply.doctorLastName ?? '',
                              role: reply.isVerified.toString(),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.sp,
                              color: isCurrentDoctor
                                  ? HomeDashboardColors.success
                                  : titleColor,
                            ),
                          ),
                        ),
                        if (reply.isVerified == true) ...[
                          SizedBox(width: 4.w),
                          const VerificationIcon(),
                        ],
                      ],
                    ),
                    if (reply.isInvited == true || reply.isRemoved == true)
                      Text(
                        context.tr(
                          reply.isRemoved == true
                              ? 'No longer in the consultation'
                              : 'Invited',
                        ),
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                          color: muted,
                        ),
                      ),
                    SizedBox(height: 2.h),
                    Text(
                      TimeAgoService.instance.formatTimeAgoFromString(
                        reply.updatedAt.toString(),
                        context,
                      ),
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w500,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          NLOwnText(
            reply.reply.toString(),
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 12.sp,
              height: 1.45,
              color: HomeDashboardColors.title(isDark),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyReplies extends StatelessWidget {
  final bool isDark;
  final Color muted;

  const _EmptyReplies({required this.isDark, required this.muted});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 28.h, horizontal: 16.w),
      decoration: HomeDashboardDecor.card(isDark),
      child: Column(
        children: [
          Icon(Icons.forum_outlined, size: 28.sp, color: muted),
          SizedBox(height: 8.h),
          Text(
            context.tr(AppStrings.noRepliesYet),
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: HomeDashboardColors.title(isDark),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            context.tr(AppStrings.beTheFirstToAddConsultationReply),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
              color: muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReplyComposer extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final bool isSending;
  final bool isSent;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onSend;

  const _ReplyComposer({
    required this.isDark,
    required this.primary,
    required this.isSending,
    required this.isSent,
    required this.controller,
    required this.onChanged,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final barBg = isDark ? HomeDashboardColors.cardBg(isDark) : Colors.white;
    final topBorder = HomeDashboardColors.border(isDark);

    return Container(
      decoration: BoxDecoration(
        color: barBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
        border: Border(top: BorderSide(color: topBorder, width: 0.8)),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(bottom: 8.h),
        child: Padding(
          padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 2.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isSent) ...[
                const ReplySentLine(),
                SizedBox(height: 6.h),
              ],
              _box(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _box(BuildContext context) => Row(
            children: [
              Expanded(
                child: CustomTextFormField(
                  title: context.tr(AppStrings.writeYourReply),
                  textFormFieldController: controller,
                  enabled: !isSending,
                  textInputType: TextInputType.text,
                  enableSuggestions: true,
                  onChanged: onChanged,
                  onFieldSubmitted: (_) {},
                  textInputAction: TextInputAction.done,
                  validator: (_) => null,
                ),
              ),
              if (isSending) ...[
                SizedBox(width: 8.w),
                SizedBox(
                  width: 28.w,
                  height: 28.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: primary,
                  ),
                ),
              ] else
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (context, value, _) => value.text.trim().isEmpty
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: EdgeInsetsDirectional.only(start: 8.w),
                          child: Material(
                            color: primary,
                            borderRadius: BorderRadius.circular(12.r),
                            child: Semantics(
                              button: true,
                              label: context.tr('Send'),
                              child: InkWell(
                              onTap: onSend,
                              borderRadius: BorderRadius.circular(12.r),
                              child: SizedBox(
                                width: 42.w,
                                height: 42.w,
                                child: Icon(
                                  Icons.send_rounded,
                                  size: 18.sp,
                                  color: Colors.white,
                                  textDirection: Directionality.of(context),
                                ),
                              ),
                            ),
                            ),
                          ),
                        ),
                ),
            ],
          );
}

class _LoadingView extends StatelessWidget {
  final bool isDark;
  final Color primary;

  const _LoadingView({required this.isDark, required this.primary});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 28.w,
            height: 28.w,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: primary,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            context.tr(AppStrings.loadingConsultation),
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: HomeDashboardColors.subtitle(isDark),
            ),
          ),
        ],
      ),
    );
  }
}
