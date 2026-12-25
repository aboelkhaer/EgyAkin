import 'dart:math' as math;

import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/marked_patients/presentation/cubit/marked_patients_cubit.dart';
import 'package:egy_akin/features/patient_sections/domain/usecases/make_mark_patient_usecase.dart';
import 'package:egy_akin/features/patient_sections/domain/usecases/make_unmark_patient_usecase.dart';
import 'package:egy_akin/features/patient_sections/presentation/widgets/delete_patient_dialog.dart';
import 'package:egy_akin/features/v4_cases/presentation/cases_links.dart';
import 'package:egy_akin/features/v4_cases/presentation/pages/share_case_page.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';

import '../../../exports.dart';
import '../domain/patient_overview.dart';
import 'widgets/patient_panel_parts.dart';
import 'registry_names.dart';

/// What the patient file offers besides its data: ask a doctor, ask AI,
/// case chat, mark, delete. A null callback hides its button.
class PatientFileActions {
  const PatientFileActions({
    this.onAskDoctor,
    this.onAskAi,
    this.onCaseChat,
    this.onDiscussCase,
    this.onToggleMark,
    this.marked = false,
    this.onDelete,
  });

  final VoidCallback? onAskDoctor;
  final VoidCallback? onAskAi;
  final VoidCallback? onCaseChat;
  final VoidCallback? onDiscussCase;
  final VoidCallback? onToggleMark;
  final bool marked;
  final VoidCallback? onDelete;

  bool get hasButtons =>
      onAskDoctor != null ||
      onAskAi != null ||
      onCaseChat != null ||
      onDiscussCase != null;
}

/// The signed-in doctor the file was opened by; the consultation, chat and
/// discussion screens need it.
class PatientFileViewer {
  const PatientFileViewer({
    required this.doctor,
    required this.home,
    required this.role,
    required this.points,
  });

  final DoctorModel doctor;
  final HomeModelResponse home;
  final String role;
  final int points;

  bool get isAdmin => home.role == AppStrings.roleAdmin;

  /// Consultations, doctor or AI: the case owner or an admin (the server
  /// checks the same).
  bool canConsult(PatientOverview o) => o.isOwner || isAdmin;

  /// Delete, as the v3 file: a submitted case only by an admin or a doctor
  /// with 200 points; the server decides who may delete at all.
  bool canDelete(PatientOverview o) {
    if (!o.canDelete) return false;
    final episodes = o.episodes.where((e) => !e.isPopulation);
    final submitted = episodes.isNotEmpty && episodes.every((e) => !e.isOpen);
    return !submitted ||
        points >= 200 ||
        PermissionHelper.canPermission(
          AppPermissions.viewPatientsFinalSubmitAndDeleteContainerForAdmin,
        );
  }

  void askDoctor(String patientId, {String? patientLine}) {
    _track('ask_doctor');
    navigatorKey.currentState?.pushNamed(
      AppRoutes.sendConsultation,
      arguments: AppRoutesArgs.sendConsultationRouteArgs(
        homeDataModel: home,
        currentDoctorModel: doctor,
        patientId: patientId,
        isSendConsultation: true,
        groupId: '',
        isForAddNewDoctors: false,
        consultationId: '',
        ownerOfConsultationId: '',
        patientLine: patientLine,
      ),
    );
  }

  /// A consultation about this patient; ends when it closes.
  Future<void> openConsultation(
    String id, {
    required String patientName,
    required bool isMine,
    required bool isOpen,
  }) async {
    _track('open_consultation');
    await navigatorKey.currentState?.pushNamed(
      AppRoutes.consultationDetails,
      arguments: AppRoutesArgs.consultationDetailsRouteArgs(
        homeDataModel: home,
        currentDoctorModel: doctor,
        isReceivedConsultation: !isMine,
        consultationId: id,
        patientName: patientName,
        isOpen: isOpen,
      ),
    );
  }

  void askAi(String patientId, {String? patientLine}) {
    _track('ask_ai');
    navigatorKey.currentState?.pushNamed(
      AppRoutes.consultationFromAi,
      arguments: AppRoutesArgs.consultationFromAiRouteArgs(
        patientId: patientId,
        patientLine: patientLine,
      ),
    );
  }

  void caseChat(BuildContext context, PatientOverview o) {
    final id = int.tryParse(o.id);
    if (id == null) return;
    _track('case_chat');
    navigatorKey.currentState?.pushNamed(
      AppRoutes.chatRoom,
      arguments: AppRoutesArgs.chatRoomRouteArgs(
        currentDoctorModel: doctor,
        homeDataModel: home,
        peerDisplayName: o.name ?? context.tr(AppStrings.caseChat),
        chatType: ChatApiType.caseGroup,
        contextId: id,
      ),
    );
  }

  /// The case in the community without the patient's identity; null when
  /// the server does not offer it.
  VoidCallback? discussCase(PatientOverview o) {
    final api = CasesLinks.api;
    if (!o.caseCard || api == null) return null;
    return () {
      _track('discuss_case');
      unawaited(
        openShareCase(
          api: api,
          doctor: doctor,
          home: home,
          patientId: o.id,
          episodes: [
            for (final e in o.episodes)
              if (!e.isPopulation && e.parentEpisodeId == null)
                (
                  id: e.id,
                  name: e.stageLabel == null
                      ? e.name
                      : '${e.name} · ${e.stageLabel}',
                ),
          ],
          episodeId: o.mainEpisode?.id,
        ),
      );
    };
  }

  /// The clinical discussion (patient comments); ends when it closes.
  Future<void> openDiscussion(PatientOverview o) async {
    _track('discussion');
    await navigatorKey.currentState?.pushNamed(
      AppRoutes.comments,
      arguments: AppRoutesArgs.patientCommentsRouteArgs(
        patientId: o.id,
        currentDoctorModel: doctor,
        verified: home.verified ?? false,
        patientName: o.name ?? '',
        currentDoctorPoints: points,
        currentDoctorRole: role,
        homeDataModel: home,
        isSyndicateCardRequired: home.isSyndicateCardRequired?.toString() ?? '',
      ),
    );
  }

  static void _track(String action) => unawaited(
    AppAnalytics.track('patient_file_action', {'action': action}),
  );
}

/// The outcome of a mark, unmark or delete: null when it worked, else the
/// message to show.
typedef PatientActionResult = Future<String?>;

/// Mark and unmark over the endpoints the Marked list reads.
class PatientMarker {
  PatientMarker({
    MakeMarkPatientUsecase? mark,
    MakeUnMarkPatientUsecase? unmark,
  }) : _mark = mark,
       _unmark = unmark;

  final MakeMarkPatientUsecase? _mark;
  final MakeUnMarkPatientUsecase? _unmark;

  PatientActionResult setMarked(
    BuildContext context,
    PatientOverview o, {
    required bool marked,
  }) async {
    final allowed = await PermissionHelper.hasPermission(
      marked ? AppPermissions.markPatient : AppPermissions.unmarkPatient,
    );
    if (!allowed) {
      return context.mounted
          ? context.tr(
              marked
                  ? AppStrings.youDontHavePermissionToMarkPatients
                  : AppStrings.youDontHavePermissionToUnmarkPatients,
            )
          : '';
    }
    final failure = marked
        ? (await (_mark ?? sl<MakeMarkPatientUsecase>()).execute(o.id)).fold(
            (l) => l.message,
            (_) => null,
          )
        : (await (_unmark ?? sl<MakeUnMarkPatientUsecase>()).execute(
            o.id,
          )).fold((l) => l.message, (_) => null);
    if (failure != null) return failure;
    _updateLists(o, marked: marked);
    return null;
  }

  /// The Marked list and the home counter show the change without a reload.
  static void _updateLists(PatientOverview o, {required bool marked}) {
    if (sl.isRegistered<MarkedPatientsCubit>()) {
      final list = resolveMarkedPatientsCubit();
      if (!list.isClosed) {
        if (marked) {
          list.addPatientIfAbsent(
            PatientHomeDataModel(
              id: int.tryParse(o.id),
              name: o.name,
              hospital: o.hospital,
              egfr: o.lastEgfr,
            ),
          );
        } else {
          list.removePatientById(o.id);
        }
      }
    }
    if (sl.isRegistered<HomeCubit>()) {
      final home = sl<HomeCubit>();
      if (!home.isClosed) home.adjustMarkedPatientsCount(marked ? 1 : -1);
    }
  }
}

/// Asks, then deletes the patient with v4 DELETE and goes back home.
Future<void> deletePatientFile(
  BuildContext context, {
  required PatientApiV4 api,
  required PatientOverview overview,
}) async {
  final allowed = await PermissionHelper.hasPermission(
    AppPermissions.deletePatient,
  );
  if (!context.mounted) return;
  if (!allowed) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr(AppStrings.youDontHavePermissionToDeletePatients),
        ),
      ),
    );
    return;
  }
  var confirmed = false;
  await showDeletePatientDialog(
    context: context,
    name: overview.name,
    registries: [
      for (final e in overview.episodes)
        registryName(context, overview.episodes, e, stage: false),
    ],
    onConfirmDelete: () => confirmed = true,
  );
  if (!confirmed || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final failed = context.tr('Something went wrong. Try again.');
  try {
    await api.deletePatient(overview.id);
  } on PatientApiException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message ?? failed)));
    return;
  }
  unawaited(AppAnalytics.track('patient_file_deleted', const {}));
  if (sl.isRegistered<HomeCubit>()) {
    final home = sl<HomeCubit>();
    if (!home.isClosed) unawaited(Future.sync(home.patientsChanged));
  }
  if (navigator.mounted) {
    navigator.popUntil(
      (route) => route.settings.name == AppRoutes.home || route.isFirst,
    );
  }
}

/// Ask a doctor · Ask AI · Case chat · Discuss, on the dark panel of the
/// file's header: buttons in two columns on the desktop, a row of tiles on
/// the phone.
class PatientFileActionsRow extends StatelessWidget {
  const PatientFileActionsRow({
    super.key,
    required this.actions,
    this.wide = false,
    this.short = false,
  });

  final PatientFileActions actions;
  final bool wide;

  /// Desktop buttons with the tiles' short labels, for a small window.
  final bool short;

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final a = actions;
    // `short` is the phone tile's label; screen readers get the full one.
    final all = [
      if (a.onAskDoctor case final tap?)
        (
          key: 'patient-action-ask-doctor',
          icon: Icons.medical_services_outlined,
          label: AppStrings.askADoctor,
          short: 'Ask doctor',
          tap: tap,
        ),
      if (a.onAskAi case final tap?)
        (
          key: 'patient-action-ask-ai',
          icon: Icons.auto_awesome_outlined,
          label: AppStrings.askAi,
          short: 'Ask AI (short)',
          tap: tap,
        ),
      if (a.onCaseChat case final tap?)
        (
          key: 'patient-action-case-chat',
          icon: Icons.chat_bubble_outline_rounded,
          label: AppStrings.caseChat,
          short: AppStrings.caseChat,
          tap: tap,
        ),
      if (a.onDiscussCase case final tap?)
        (
          key: 'patient-action-discuss-case',
          icon: Icons.forum_outlined,
          label: 'Discuss in community',
          short: 'Discuss',
          tap: tap,
        ),
    ];
    if (all.isEmpty) return const SizedBox.shrink();

    if (!wide && all.length > 1) {
      return IntrinsicHeight(
        key: const ValueKey('patient-file-actions'),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, x) in all.indexed) ...[
              if (i > 0) const SizedBox(width: _gap),
              Expanded(
                child: PanelTile(
                  key: ValueKey(x.key),
                  icon: x.icon,
                  label: context.tr(x.short),
                  semanticLabel: context.tr(x.label),
                  onPressed: x.tap,
                ),
              ),
            ],
          ],
        ),
      );
    }

    final buttons = [
      for (final x in all)
        PanelButton(
          key: ValueKey(x.key),
          icon: x.icon,
          label: context.tr(wide && short ? x.short : x.label),
          semanticLabel: context.tr(x.label),
          onPressed: x.tap,
        ),
    ];
    if (!wide) {
      return KeyedSubtree(
        key: const ValueKey('patient-file-actions'),
        child: buttons.single,
      );
    }
    const columns = 2;
    return Table(
      key: const ValueKey('patient-file-actions'),
      defaultColumnWidth: const IntrinsicColumnWidth(),
      children: [
        for (var row = 0; row < buttons.length; row += columns)
          TableRow(
            children: [
              for (var i = row; i < math.min(row + columns, all.length); i++)
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: i > row ? _gap : 0,
                    top: row > 0 ? _gap : 0,
                  ),
                  child: buttons[i],
                ),
              // Every row of a table has the same number of cells.
              if (all.length > columns && row + columns > all.length)
                const SizedBox.shrink(),
            ],
          ),
      ],
    );
  }
}
