import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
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

  void askDoctor(String patientId) {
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
      ),
    );
  }

  void askAi(String patientId) {
    _track('ask_ai');
    navigatorKey.currentState?.pushNamed(
      AppRoutes.consultationFromAi,
      arguments: AppRoutesArgs.consultationFromAiRouteArgs(
        patientId: patientId,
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
    if (!home.isClosed) unawaited(Future.sync(() => home.getHome()));
  }
  if (navigator.mounted) {
    navigator.popUntil(
      (route) => route.settings.name == AppRoutes.home || route.isFirst,
    );
  }
}

/// Ask a doctor · Ask AI · Case chat, under the file's header.
class PatientFileActionsRow extends StatelessWidget {
  const PatientFileActionsRow({super.key, required this.actions});

  final PatientFileActions actions;

  @override
  Widget build(BuildContext context) {
    final a = actions;
    Widget button(String key, IconData icon, String label, VoidCallback onTap) {
      final c = context.nl;
      return Semantics(
        button: true,
        label: context.tr(label),
        excludeSemantics: true,
        child: Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(NewLookMetrics.radius),
            side: BorderSide(color: c.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey(key),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: c.accent),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      context.tr(label),
                      style: context.nlType.small.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Wrap(
      key: const ValueKey('patient-file-actions'),
      spacing: 8,
      runSpacing: 8,
      children: [
        if (a.onAskDoctor != null)
          button(
            'patient-action-ask-doctor',
            Icons.medical_services_outlined,
            AppStrings.askADoctor,
            a.onAskDoctor!,
          ),
        if (a.onAskAi != null)
          button(
            'patient-action-ask-ai',
            Icons.auto_awesome_outlined,
            AppStrings.askAi,
            a.onAskAi!,
          ),
        if (a.onCaseChat != null)
          button(
            'patient-action-case-chat',
            Icons.chat_bubble_outline_rounded,
            AppStrings.caseChat,
            a.onCaseChat!,
          ),
        if (a.onDiscussCase != null)
          button(
            'patient-action-discuss-case',
            Icons.forum_outlined,
            'Discuss in community',
            a.onDiscussCase!,
          ),
      ],
    );
  }
}
