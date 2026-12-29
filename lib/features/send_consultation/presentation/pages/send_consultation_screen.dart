import 'package:egy_akin/app/shared/functions/animate_to_right_end_of_screen.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/shared/widgets/leave_guard.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/send_consultation/data/models/get_members_for_consultation_model_response.dart';
import 'package:egy_akin/features/send_consultation/presentation/cubit/send_consultation_state.dart';
import 'package:egy_akin/features/send_consultation/presentation/widgets/consultation_doctor_card.dart';
import 'package:egy_akin/features/send_consultation/presentation/widgets/desktop/desktop_doctor_picker.dart';
import 'package:egy_akin/features/send_consultation/presentation/widgets/doctor_row_action.dart';
import 'package:egy_akin/features/send_consultation/presentation/widgets/selected_doctors_strip.dart';
import 'package:egy_akin/features/send_consultation/presentation/widgets/invite_external_doctor_dialog.dart';
import 'package:egy_akin/features/send_consultation/presentation/widgets/send_consultation_bottom_cta.dart';
import 'package:egy_akin/features/send_consultation/presentation/widgets/send_consultation_confirm_dialog.dart';
import 'package:egy_akin/features/send_consultation/presentation/widgets/send_consultation_header.dart';
import 'package:egy_akin/features/send_consultation/presentation/widgets/send_consultation_loading.dart';
import 'package:egy_akin/features/send_consultation/presentation/widgets/send_consultation_search_field.dart';

import '../../../../exports.dart';
import '../widgets/consult_look.dart' show consultColors;

class SendConsultationScreen extends StatefulWidget {
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;
  final String patientId;
  final bool isSendConsultation;
  final String groupId;
  final bool isForAddNewDoctors;
  final String consultationId;
  final String ownerOfConsultationId;

  /// Whose case it is: name · age · registry.
  final String? patientLine;

  const SendConsultationScreen({
    super.key,
    required this.homeDataModel,
    required this.currentDoctorModel,
    required this.patientId,
    required this.isSendConsultation,
    required this.groupId,
    required this.isForAddNewDoctors,
    required this.consultationId,
    required this.ownerOfConsultationId,
    this.patientLine,
  });

  @override
  State<SendConsultationScreen> createState() => _SendConsultationScreenState();
}

class _SendConsultationScreenState extends State<SendConsultationScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.isForAddNewDoctors) {
      context
          .read<SendConsultationCubit>()
          .getMembersForConsultation(widget.consultationId);
    } else {
      context.read<SendConsultationCubit>().emitLoadedIfNotForMembers();
    }
    if (widget.isSendConsultation && !widget.isForAddNewDoctors) {
      context.read<SendConsultationCubit>().loadColleagues(
        aboutPatientId: _aboutPatientId,
      );
    }
  }

  static const _colleaguesTitle =
      'Doctors you worked with, and your hospital';

  bool get _isInviteeViewOnly =>
      widget.isSendConsultation &&
      widget.isForAddNewDoctors &&
      widget.ownerOfConsultationId != widget.currentDoctorModel.id.toString();

  bool get _isOwner =>
      widget.ownerOfConsultationId == widget.currentDoctorModel.id.toString();

  /// Marks doctors who are already asked about this patient; the server says
  /// so to the case's doctor only.
  String? get _aboutPatientId =>
      widget.isSendConsultation && widget.patientId.trim().isNotEmpty
      ? widget.patientId
      : null;

  /// First-time create, or owner adding doctors to an existing consultation.
  bool get _showInviteByEmail =>
      widget.isSendConsultation &&
      (!widget.isForAddNewDoctors || _isOwner);

  void _addEmailToInviteList({
    required BuildContext context,
    required SendConsultationCubit cubit,
    required String email,
  }) {
    final added = cubit.queuePendingExternalInvite(email: email);
    if (!added) {
                          customSnackBar(
                              context: context,
        message: context.tr(AppStrings.emailInviteAlreadyAdded),
      );
      return;
    }

    animateToRightEndOfScreen(cubit.horizontalScrollController);
    customSnackBar(
                            context: context,
      message: context.tr(AppStrings.emailAddedToInviteList),
    );
  }

  String _title(BuildContext context) {
                              if (widget.isSendConsultation) {
                                if (widget.isForAddNewDoctors) {
        return _isInviteeViewOnly
            ? context.tr(AppStrings.invitedDoctors)
            : context.tr(AppStrings.addDoctorsToConsultation);
      }
      // "Fatma Ibrahim · 54 y · AKI": the name is enough for the title.
      final name = widget.patientLine?.split(' · ').first.trim() ?? '';
      return name.isEmpty
          ? context.tr('Ask a doctor')
          : context.tr('Ask a doctor about {name}').replaceAll('{name}', name);
    }
    return context.tr(AppStrings.inviteMembers);
  }

  String _subtitle(BuildContext context) =>
      [?widget.patientLine, _hint(context)].join('\n');

  String _hint(BuildContext context) {
    if (_isInviteeViewOnly) {
      return context.tr(AppStrings.doctorsAlreadyInvitedToThisConsultation);
    }
    if (widget.isSendConsultation) {
      if (widget.isForAddNewDoctors) {
        return context.tr(AppStrings.searchAndAddDoctorsToThisConsultation);
      }
      return context.tr(AppStrings.selectDoctorsToConsultOnThisPatient);
    }
    return context.tr(AppStrings.selectDoctorsToInviteIntoThisGroup);
  }

  String _ctaLabel(BuildContext context) {
    if (widget.isSendConsultation) {
      return widget.isForAddNewDoctors
          ? context.tr(AppStrings.add)
          : context.tr(AppStrings.send);
    }
    return context.tr(AppStrings.invite);
  }

  String _ctaReadyTitle(BuildContext context) {
    if (widget.isSendConsultation) {
      return widget.isForAddNewDoctors
          ? context.tr(AppStrings.readyToAdd)
          : context.tr('Ready to send');
    }
    return context.tr(AppStrings.readyToInvite);
  }

  bool _isExistingMember(
    DoctorModelInConsultationModelResponse doctor,
    GetMembersForConsultationModelResponse? membersForConsultation,
  ) {
    return widget.isForAddNewDoctors &&
        (membersForConsultation?.data?.any((m) => m.id == doctor.id) ?? false);
  }

  void _openDoctorProfile(DoctorModelInConsultationModelResponse doctor) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.doctorInfoView,
      arguments: AppRoutesArgs.doctorInfoViewRouteArgs(
        doctorId: doctor.id.toString(),
        initialIndex: 0,
        currentDoctorModel: widget.currentDoctorModel,
        isSyndicateCardRequired:
            widget.homeDataModel.isSyndicateCardRequired.toString(),
        accountVerification: widget.homeDataModel.verified!,
        currentDoctorRole: widget.homeDataModel.role.toString(),
        currentDoctorPoints: wholeNumber(widget.homeDataModel.scoreValue),
        homeDataModel: widget.homeDataModel,
        isNavigateToTheButtonOfInformationTab: false,
      ),
    );
  }

  void _onToggleDoctor({
    required SendConsultationCubit cubit,
    required DoctorModelInConsultationModelResponse doctor,
    required bool value,
    required GetMembersForConsultationModelResponse? membersForConsultation,
  }) {
    if (doctor.id.toString() == widget.currentDoctorModel.id.toString()) {
      return;
    }

    // Already asked: taking them off is its own button, with a question.
    if (_isExistingMember(doctor, membersForConsultation)) return;

    if (value) {
      if (!cubit.isDoctorChecked(doctor)) cubit.doctorsChecked.add(doctor);
    } else {
      cubit.doctorsChecked.removeWhere((d) => d.id == doctor.id);
    }

    animateToRightEndOfScreen(cubit.horizontalScrollController);
    cubit.updateScreen();
  }

  void _onRemoveFromStrip({
    required SendConsultationCubit cubit,
    required DoctorModelInConsultationModelResponse doctor,
  }) {
    cubit.doctorsChecked.removeWhere((d) => d.id == doctor.id);
    cubit.updateScreen();
  }

  Future<void> _removeMember(
    SendConsultationCubit cubit,
    DoctorModelInConsultationModelResponse doctor,
  ) async {
    final name = doctorName(
      firstName: doctor.firstName,
      lastName: doctor.lastName,
      role: doctor.isSyndicateCardRequired.toString(),
    );
    final sure = await askNLQuestion(
      context,
      title: context
          .tr('Remove {name} from the consultation?')
          .replaceAll('{name}', name),
      message: context.tr(
        'They cannot open or answer it any more. What they already wrote stays, with their name.',
      ),
      yes: context.tr('Remove from the consultation'),
      yesIcon: Icons.person_remove_outlined,
      no: context.tr(AppStrings.cancel),
      destructive: true,
    );
    if (!sure || cubit.isClosed) return;
    cubit.removeMemberFromConsultation(
      widget.consultationId,
      doctor.id.toString(),
    );
  }

  /// What a row offers in place of a tick: take a doctor off the
  /// consultation, or open the one that already asks them.
  DoctorRowAction? _rowAction({
    required SendConsultationCubit cubit,
    required DoctorModelInConsultationModelResponse doctor,
    required bool isExistingMember,
  }) {
    if (doctor.id.toString() == widget.currentDoctorModel.id.toString()) {
      return null;
    }
    if (isExistingMember) {
      return DoctorRowAction(
        label: context.tr(AppStrings.remove),
        icon: Icons.person_remove_outlined,
        onTap: _isOwner ? () => _removeMember(cubit, doctor) : null,
      );
    }
    final open = doctor.openConsultationId;
    if (open == null || open.toString() == widget.consultationId) return null;
    return DoctorRowAction(
      note: _askedText(doctor.askedAt),
      label: context.tr('Open the consultation'),
      icon: Icons.forum_outlined,
      onTap: () => _openConsultation(open.toString()),
    );
  }

  String _askedText(String? askedAt) {
    final date = DateTime.tryParse(askedAt ?? '')?.toLocal();
    if (date == null) return context.tr('Already asked about this patient');
    return context
        .tr('Asked on {date}')
        .replaceAll('{date}', MaterialLocalizations.of(context).formatShortDate(date));
  }

  void _openConsultation(String id, {bool replace = false}) {
    final arguments = AppRoutesArgs.consultationDetailsRouteArgs(
      homeDataModel: widget.homeDataModel,
      currentDoctorModel: widget.currentDoctorModel,
      isReceivedConsultation: false,
      consultationId: id,
      patientName: '',
      isOpen: true,
    );
    final navigator = navigatorKey.currentState;
    if (replace) {
      navigator?.pushReplacementNamed(
        AppRoutes.consultationDetails,
        arguments: arguments,
      );
    } else {
      navigator?.pushNamed(AppRoutes.consultationDetails, arguments: arguments);
    }
  }

  /// The question is on its way: show the consultation it made.
  void _openCreated(SendConsultationCubit cubit) {
    final id = cubit.createdConsultationId;
    if (id == null || id.isEmpty || widget.isForAddNewDoctors) return;
    cubit.createdConsultationId = null;
    _openConsultation(id, replace: true);
  }

  void _showSendDialog(BuildContext context, SendConsultationCubit cubit) {
    if (cubit.doctorsChecked.isEmpty && cubit.pendingExternalInvites.isEmpty) {
      customSnackBar(
        context: context,
        message: context.tr(AppStrings.pleaseSelectAtLeastOneDoctorToProceed),
      );
      return;
    }

    final themeState = context.read<ThemeBloc>().state;
    final isDark = themeState is ThemeLoaded && themeState.isDarkMode;

    showSendConsultationConfirmDialog(
      context: context,
      isDark: isDark,
      isConsultation: widget.isSendConsultation,
      selectedCount: cubit.totalInviteCount,
      noteRequired: !widget.isForAddNewDoctors,
      initialNote: cubit.consultMessage,
      hasEmailInvites: cubit.pendingExternalInvites.isNotEmpty,
      confirmIcon: widget.isForAddNewDoctors
          ? Icons.person_add_alt_1_outlined
          : Icons.send_rounded,
      confirmLabel: widget.isSendConsultation
          ? (widget.isForAddNewDoctors
              ? context.tr(AppStrings.add)
              : context.tr(AppStrings.send))
          : context.tr(AppStrings.invite),
      onNoteChanged: (value) {
        cubit.consultMessage = value;
      },
      onConfirm: () {
        if (widget.isSendConsultation) {
          if (widget.isForAddNewDoctors) {
            cubit.addDoctorsForConsultation(
              widget.consultationId,
              cubit.doctorsChecked.map((e) => e.id.toString()).toList(),
            );
          } else {
            cubit.sendConsultation(widget.patientId);
          }
        } else {
          cubit.sendGroupInvitation(widget.groupId);
        }
      },
    );
  }

  DesktopDoctorPick _desktopPick({
    required SendConsultationCubit cubit,
    required DoctorModelInConsultationModelResponse doctor,
    required GetMembersForConsultationModelResponse? membersForConsultation,
    required bool isExistingMember,
    required bool canPick,
  }) {
    final isSelf =
        doctor.id.toString() == widget.currentDoctorModel.id.toString();
    final action = _rowAction(
      cubit: cubit,
      doctor: doctor,
      isExistingMember: isExistingMember,
    );
    return DesktopDoctorPick(
      doctor: doctor,
      isChecked: cubit.isDoctorChecked(doctor),
      isExistingMember: isExistingMember,
      isCurrentUser: isSelf,
      action: action,
      onChanged: isSelf || !canPick || action != null
          ? null
          : (value) => _onToggleDoctor(
                cubit: cubit,
                doctor: doctor,
                value: value,
                membersForConsultation: membersForConsultation,
              ),
    );
  }

  Widget _buildDesktop(SendConsultationCubit cubit) {
    return Scaffold(
      body: AppPageBody(
        title: _title(context),
        subtitle: Text(_subtitle(context)),
        scrolls: false,
        maxWidth: ContentWidth.wide,
        breadcrumbs: [
          AppBreadcrumb(
            context.tr(AppStrings.back),
            onTap: () => Navigator.of(context).maybePop(),
          ),
          AppBreadcrumb(_title(context)),
        ],
        child: BlocConsumer<SendConsultationCubit, SendConsultationState>(
          listener: (context, state) {
            final message = state.maybeWhen(
              error: (message) => message,
              loaded: (_, __, message, ___, ____, _____, ______, _______,
                      ________, _________) =>
                  message,
              orElse: () => '',
            );
            if (message.isNotEmpty) {
              customSnackBar(context: context, message: context.tr(message));
            }
            _openCreated(cubit);
          },
          builder: (context, state) => state.maybeWhen(
            orElse: () => const Align(
              alignment: Alignment.topCenter,
              child: NLSkeleton(
                kind: NLSkeletonKind.people,
                count: 6,
                padding: EdgeInsets.zero,
              ),
            ),
            error: (message) => Align(
              alignment: Alignment.topCenter,
              child: AppEmptyState(
                message:
                    '${context.tr(AppStrings.somethingWentWrong)}\n$message',
              ),
            ),
            loaded: (isSearching, isSearched, _, response, __, isSending, ___,
                    members, ____, _____) =>
                _buildDesktopPicker(
              cubit: cubit,
              isSearching: isSearching,
              isSearched: isSearched,
              isSending: isSending,
              response: response,
              members: members,
            ),
          ),
        ),
      ),
    );
  }

  /// The same cases as [_buildBody], as rows for the desktop picker.
  Widget _buildDesktopPicker({
    required SendConsultationCubit cubit,
    required bool isSearching,
    required bool isSearched,
    required bool isSending,
    required GetConsultationSearchModelResponse? response,
    required GetMembersForConsultationModelResponse? members,
  }) {
    var picks = const <DesktopDoctorPick>[];
    var emptyTitle = AppStrings.findDoctors;
    var emptyMessage = widget.isSendConsultation
        ? AppStrings.searchByNameOrEmailToStartConsultation
        : AppStrings.searchByNameOrEmailToInviteMembers;
    String? emptyAction;
    String? listTitle;
    final query = cubit.searchController.text.trim();

    if (widget.isForAddNewDoctors &&
        !isSearched &&
        (members?.data?.isNotEmpty ?? false)) {
      picks = [
        for (final doctor in members!.data!)
          _desktopPick(
            cubit: cubit,
            doctor: doctor,
            membersForConsultation: members,
            isExistingMember: true,
            canPick: false,
          ),
      ];
    } else if (isSearched) {
      picks = [
        for (final doctor in response?.data ??
            const <DoctorModelInConsultationModelResponse>[])
          _desktopPick(
            cubit: cubit,
            doctor: doctor,
            membersForConsultation: members,
            isExistingMember: _isExistingMember(doctor, members),
            canPick: true,
          ),
      ];
      emptyTitle = AppStrings.noDoctorsFound;
      emptyMessage = AppStrings.tryAnotherNameOrEmail;
      if (_showInviteByEmail && isValidDoctorEmail(query)) {
        emptyMessage = AppStrings.noAccountForEmailInvite;
        emptyAction = AppStrings.addEmailToInviteList;
      }
    } else if (cubit.colleagues.isNotEmpty) {
      listTitle = context.tr(_colleaguesTitle);
      picks = [
        for (final doctor in cubit.colleagues)
          _desktopPick(
            cubit: cubit,
            doctor: doctor,
            membersForConsultation: members,
            isExistingMember: false,
            canPick: true,
          ),
      ];
    } else if (_isInviteeViewOnly) {
      emptyTitle = AppStrings.noInvitedDoctorsYet;
      emptyMessage = AppStrings.invitedDoctorsWillAppearHere;
    }

    return DesktopDoctorPicker(
      viewOnly: _isInviteeViewOnly,
      listTitle: listTitle,
      search: cubit.searchController,
      onSearch: () => cubit.getConsultationSearch(
        groupId: widget.isSendConsultation ? null : widget.groupId,
        aboutPatientId: _aboutPatientId,
      ),
      onClearSearch: () {
        cubit.searchController.clear();
        cubit.updateScreen();
      },
      isSearching: isSearching,
      isSending: isSending,
      picks: picks,
      emptyTitle: context.tr(emptyTitle),
      emptyMessage: context.tr(emptyMessage),
      emptyActionLabel: emptyAction == null ? null : context.tr(emptyAction),
      onEmptyAction: () => _addEmailToInviteList(
        context: context,
        cubit: cubit,
        email: query,
      ),
      selected: cubit.doctorsChecked,
      emailInvites: _showInviteByEmail
          ? cubit.pendingExternalInvites
          : const <PendingExternalInvite>[],
      canRemove: (_) => true,
      onRemove: (doctor) => _onRemoveFromStrip(cubit: cubit, doctor: doctor),
      onRemoveEmail: cubit.removePendingExternalInvite,
      onOpenDoctor: _openDoctorProfile,
      canSubmit: cubit.doctorsChecked.isNotEmpty ||
          cubit.pendingExternalInvites.isNotEmpty,
      submitLabel: _ctaLabel(context),
      submitIcon: widget.isSendConsultation && !widget.isForAddNewDoctors
          ? Icons.send_rounded
          : Icons.person_add_alt_1_outlined,
      onSubmit: () => _showSendDialog(context, cubit),
      onCancel: () => Navigator.of(context).maybePop(),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SendConsultationCubit, SendConsultationState>(
        builder: (context, _) {
          final cubit = SendConsultationCubit.get(context);
          return LeaveGuard(
            unsaved:
                cubit.totalInviteCount > 0 ||
                cubit.consultMessage.trim().isNotEmpty,
            message: context.tr('Nothing was sent to the doctors you chose.'),
            child: _page(context),
          );
        },
      );

  Widget _page(BuildContext context) {
    final cubit = SendConsultationCubit.get(context);
    if (context.isDesktopLayout) return _buildDesktop(cubit);

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final typing = MediaQuery.viewInsetsOf(context).bottom > 0;

        return NewLookTheme(
          isDark: isDark,
          child: Scaffold(
          backgroundColor: consultColors(isDark).background,
          resizeToAvoidBottomInset: true,
          body: BlocConsumer<SendConsultationCubit, SendConsultationState>(
                listener: (context, state) {
                  state.maybeWhen(
                    orElse: () {},
                error: (message) {
                  if (message.isNotEmpty) {
                    customSnackBar(context: context, message: context.tr(message));
                  }
                },
                    loaded: (
                      isSearching,
                      isSearched,
                      message,
                      response,
                      counterChanges,
                      isSendingConsultation,
                      isSendedConsultation,
                      membersForConsultation,
                      isRemoveMemberFromConsultationLoading,
                      isRemoveMemberFromConsultationLoaded,
                    ) {
                  if (message.isNotEmpty) {
                        customSnackBar(context: context, message: context.tr(message));
                      }
                      _openCreated(cubit);
                    },
                  );
                },
                builder: (context, state) {
              final selectedCount = cubit.totalInviteCount;
              final keyboardOpen =
                  MediaQuery.viewInsetsOf(context).bottom > 0;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SendConsultationHeader(
                    isDark: isDark,
                    title: _title(context),
                    subtitle: _hint(context),
                    patientLine: widget.patientLine,
                    compact: typing,
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: state.maybeWhen(
                      orElse: () => SendConsultationLoadingList(isDark: isDark),
                      error: (message) => SendConsultationEmptyState(
                        isDark: isDark,
                        icon: Icons.error_outline_rounded,
                        title: context.tr(AppStrings.somethingWentWrong),
                        subtitle: message,
                      ),
                    loaded: (
                      isSearching,
                      isSearched,
                      message,
                      response,
                        counterChanges,
                      isSendingConsultation,
                      isSendedConsultation,
                      membersForConsultation,
                      isRemoveMemberFromConsultationLoading,
                      isRemoveMemberFromConsultationLoaded,
                    ) {
                      if (isSendingConsultation) {
                          return SendConsultationSendingOverlay(
                            isDark: isDark,
                            label: widget.isSendConsultation
                                ? context.tr(AppStrings.sendingConsultation)
                                : context.tr(AppStrings.sendingInvitations),
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (!_isInviteeViewOnly)
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 16, 16, 12),
                                child: SendConsultationSearchField(
                                  isDark: isDark,
                                  controller: cubit.searchController,
                                  onSubmit: () =>
                                      cubit.getConsultationSearch(
                                    groupId: widget.isSendConsultation
                                        ? null
                                        : widget.groupId,
                                    aboutPatientId: _aboutPatientId,
                                  ),
                                  onClear: () {
                                    cubit.searchController.clear();
                                    cubit.updateScreen();
                                  },
                                ),
                              ),
                            if (!_isInviteeViewOnly)
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                child: SelectedDoctorsStrip(
                                  isDark: isDark,
                                  doctors: cubit.doctorsChecked,
                                  emailInvites: _showInviteByEmail
                                      ? cubit.pendingExternalInvites
                                      : const [],
                                  scrollController:
                                      cubit.horizontalScrollController,
                                  canRemove: (_) => true,
                                  onRemove: (doctor) => _onRemoveFromStrip(
                                    cubit: cubit,
                                    doctor: doctor,
                                  ),
                                  onRemoveEmail:
                                      cubit.removePendingExternalInvite,
                                  onTap: _openDoctorProfile,
                                ),
                              ),
                            Expanded(
                              child: _buildBody(
                                context: context,
                                cubit: cubit,
                                isDark: isDark,
                                isSearching: isSearching,
                                isSearched: isSearched,
                                response: response,
                                membersForConsultation: membersForConsultation,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  if (!_isInviteeViewOnly && !keyboardOpen)
                    state.maybeWhen(
                      loaded: (
                        _,
                        __,
                        ___,
                        ____,
                        _____,
                        isSendingConsultation,
                        ______,
                        _______,
                        ________,
                        _________,
                      ) {
                        if (isSendingConsultation) {
                          return const SizedBox.shrink();
                        }
                        return SendConsultationBottomCta(
                          isDark: isDark,
                          selectedCount: selectedCount,
                          label: _ctaLabel(context),
                          readyTitle: _ctaReadyTitle(context),
                          onPressed: () => _showSendDialog(context, cubit),
                        );
                      },
                      orElse: () => const SizedBox.shrink(),
                    ),
                ],
              );
            },
          ),
        ),
        );
      },
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required SendConsultationCubit cubit,
    required bool isDark,
    required bool isSearching,
    required bool isSearched,
    required GetConsultationSearchModelResponse? response,
    required GetMembersForConsultationModelResponse? membersForConsultation,
  }) {
    if (isSearching) {
      return SendConsultationLoadingList(isDark: isDark);
    }

    // Invitee / add-doctors: show members list when not searching results
    if (widget.isForAddNewDoctors &&
        !isSearched &&
        (membersForConsultation?.data?.isNotEmpty ?? false)) {
      final members = membersForConsultation!.data!;
      return ListView.separated(
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 100.h),
        itemCount: members.length,
        separatorBuilder: (_, __) => SizedBox(height: 10.h),
        itemBuilder: (context, index) {
          final doctor = members[index];
          final isSelf =
              doctor.id.toString() == widget.currentDoctorModel.id.toString();
          return ConsultationDoctorCard(
            isDark: isDark,
            doctor: doctor,
            isSelected: cubit.isDoctorChecked(doctor),
            isExistingMember: true,
            isCurrentUser: isSelf,
            selectionEnabled: false,
            action: _rowAction(
              cubit: cubit,
              doctor: doctor,
              isExistingMember: true,
            ),
            onOpenProfile: () => _openDoctorProfile(doctor),
          );
        },
      );
    }

    if (isSearched) {
      final doctors = response?.data ?? const [];
      if (doctors.isEmpty) {
        final query = cubit.searchController.text.trim();
        if (_showInviteByEmail && isValidDoctorEmail(query)) {
          return InviteFromSearchPanel(
            isDark: isDark,
            email: query,
            onInvite: () => _addEmailToInviteList(
              context: context,
              cubit: cubit,
              email: query,
                                ),
                        );
                      }

        return SendConsultationEmptyState(
          isDark: isDark,
          icon: Icons.person_search_rounded,
          title: context.tr(AppStrings.noDoctorsFound),
          subtitle: context.tr(AppStrings.tryAnotherNameOrEmail),
        );
      }

      return _doctorList(
        cubit: cubit,
        isDark: isDark,
        doctors: doctors,
        membersForConsultation: membersForConsultation,
      );
    }

    if (cubit.colleagues.isNotEmpty) {
      return _doctorList(
        cubit: cubit,
        isDark: isDark,
        doctors: cubit.colleagues,
        membersForConsultation: membersForConsultation,
        title: context.tr(_colleaguesTitle),
      );
    }

    if (_isInviteeViewOnly && (membersForConsultation?.data?.isEmpty ?? true)) {
      return SendConsultationEmptyState(
        isDark: isDark,
        icon: Icons.groups_outlined,
        title: context.tr(AppStrings.noInvitedDoctorsYet),
        subtitle: context.tr(AppStrings.invitedDoctorsWillAppearHere),
      );
    }

    return SendConsultationEmptyState(
      isDark: isDark,
      icon: Icons.person_search_rounded,
      ways: true,
      title: context.tr(AppStrings.findDoctors),
      subtitle: widget.isSendConsultation
          ? context.tr(AppStrings.searchByNameOrEmailToStartConsultation)
          : context.tr(AppStrings.searchByNameOrEmailToInviteMembers),
    );
  }

  Widget _doctorList({
    required SendConsultationCubit cubit,
    required bool isDark,
    required List<DoctorModelInConsultationModelResponse> doctors,
    required GetMembersForConsultationModelResponse? membersForConsultation,
    String? title,
  }) {
    final titleRows = title == null ? 0 : 1;
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 100.h),
      itemCount: doctors.length + titleRows,
      separatorBuilder: (_, __) => SizedBox(height: 10.h),
      itemBuilder: (context, index) {
        if (index < titleRows) {
          final c = consultColors(isDark);
          return Row(
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  gradient: c.primaryGradient,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title!,
                  style: context.nlType.label.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
            ],
          );
        }
        final doctor = doctors[index - titleRows];
        final isSelf =
            doctor.id.toString() == widget.currentDoctorModel.id.toString();
        final existing = _isExistingMember(doctor, membersForConsultation);
        final action = _rowAction(
          cubit: cubit,
          doctor: doctor,
          isExistingMember: existing,
        );

        return ConsultationDoctorCard(
          isDark: isDark,
          doctor: doctor,
          isSelected: cubit.isDoctorChecked(doctor),
          isExistingMember: existing,
          isCurrentUser: isSelf,
          selectionEnabled: !isSelf && action == null,
          action: action,
          onOpenProfile: () => _openDoctorProfile(doctor),
          onSelectionChanged: isSelf || action != null
              ? null
              : (value) => _onToggleDoctor(
                    cubit: cubit,
                    doctor: doctor,
                    value: value,
                    membersForConsultation: membersForConsultation,
                  ),
        );
      },
    );
  }
}
