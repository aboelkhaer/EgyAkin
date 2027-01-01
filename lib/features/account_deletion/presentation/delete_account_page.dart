import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/app/services/doctor_leftovers.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/script_loader.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:egy_akin/features/v4_case_team/data/case_team_api.dart';
import 'package:egy_akin/features/v4_case_team/presentation/pick_colleague_sheet.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/widgets/profile_parts.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';

import '../../../exports.dart';
import '../data/account_deletion_api.dart';
import '../data/apple_reauth.dart';

/// Delete my account: what goes, what stays, then the deletion itself. Open
/// to every signed-in doctor (the App Store and Google Play ask for it).
class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({
    super.key,
    required this.api,
    this.askApple = askAppleAgain,
    this.prepareApple = loadAppleSignInScript,
    this.onLeave = _leaveForSignIn,
    this.findDoctors = findColleagues,
  });

  /// Finds the colleague who gets the cases.
  final FindColleagues findDoctors;

  final AccountDeletionApi api;
  final Future<AppleCode?> Function() askApple;

  /// Loads Apple's script (web only) before the tap: a browser opens Apple's
  /// window only right after it.
  final Future<void> Function() prepareApple;

  /// Every token is dead by now, so this must not call the server. Not
  /// [deleted]: the server no longer knows this session, for example because
  /// the answer to an earlier try was lost.
  final Future<void> Function({required bool deleted}) onLeave;

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

Future<void> _leaveForSignIn({required bool deleted}) async {
  if (deleted) {
    await DoctorLeftovers.clearDrafts();
    await DoctorLeftovers.clearPendingLinks();
  }
  await sl<HomeCubit>().signOutForUnUnauthenticated();
  if (!deleted) return;
  // Shown over the sign-in screen, which opens on the next frame.
  Future<void>.delayed(const Duration(milliseconds: 600), () {
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    customSnackBar(
      context: context,
      message: context.tr(AppStrings.accountDeleted),
    );
  });
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  final _password = TextEditingController();
  AccountDeletionPreview? _preview;

  /// Gets the doctor's cases; null leaves them in the registry.
  CaseColleague? _colleague;
  bool _understood = false;
  bool _showPassword = false;
  bool _deleting = false;
  String? _loadError;
  String? _error;

  @override
  void initState() {
    super.initState();
    _password.addListener(_onPassword);
    _load();
  }

  String _refusedPassword = '';

  /// "The password is not correct" goes once another one is typed.
  void _onPassword() {
    if (_error == null || _deleting || _password.text == _refusedPassword) {
      return;
    }
    setState(() => _error = null);
  }

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final preview = await widget.api.preview();
      if (preview.appleSignIn) widget.prepareApple().ignore();
      if (mounted) setState(() => _preview = preview);
    } catch (e) {
      if (mounted) setState(() => _loadError = _errorText(e));
    }
  }

  void _retry() {
    setState(() => _loadError = null);
    _load();
  }

  String _errorText(Object error) {
    if (error is PatientApiException) {
      switch (error.failure) {
        case PatientApiFailure.offline:
          return context.tr(AppStrings.noInternetConnection);
        case PatientApiFailure.throttled:
          return context.tr(AppStrings.deleteAccountTooMany);
        case PatientApiFailure.invalid:
          final messages = error.errors.values.expand((e) => e);
          final message = messages.firstOrNull ?? error.message ?? '';
          if (message.trim().isNotEmpty) return message;
        default:
          break;
      }
    }
    return context.tr('Something went wrong. Try again.');
  }

  Future<void> _delete() async {
    final preview = _preview;
    if (preview == null || _deleting) return;
    final password = _password.text;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _deleting = true;
      _error = null;
    });
    try {
      final apple = preview.appleSignIn ? await widget.askApple() : null;
      await widget.api.delete(
        password: preview.needsPassword ? password : null,
        apple: apple,
        handoverTo: _colleague?.id,
      );
      await widget.onLeave(deleted: true);
    } on AppleReauthCancelled {
      if (mounted) setState(() => _deleting = false);
    } catch (e) {
      if (e is PatientApiException &&
          e.failure == PatientApiFailure.signedOut) {
        await widget.onLeave(deleted: false);
        return;
      }
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _error = _errorText(e);
        _refusedPassword = _password.text;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Leaving while the server deletes would leave a dead session behind.
    return PopScope(
      canPop: !_deleting,
      child: NLPageScaffold(
        title: context.tr(AppStrings.deleteAccount),
        child: _body(context),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final preview = _preview;
    if (preview != null) return _form(context, preview);
    final error = _loadError;
    if (error == null) {
      return const NLSkeleton(
        kind: NLSkeletonKind.cards,
        count: 2,
        padding: EdgeInsets.zero,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NLNotice(
          kind: NLNoticeKind.danger,
          icon: Icons.info_outline_rounded,
          text: error,
        ),
        const SizedBox(height: 16),
        NLSecondaryButton(
          key: const ValueKey('delete-account-retry'),
          label: context.tr(AppStrings.tryAgain),
          icon: Icons.refresh_rounded,
          height: 50,
          onPressed: _retry,
        ),
      ],
    );
  }

  Widget _form(BuildContext context, AccountDeletionPreview preview) {
    final c = context.nl;
    final type = context.nlType;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [c.dangerFill, Color.lerp(c.dangerFill, c.surface, .55)!],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: c.danger.withValues(alpha: .22)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: c.danger,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: homeShadow(c, tint: c.danger),
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  size: 23,
                  color: c.isDark ? c.background : Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.tr(AppStrings.deleteAccountWarning),
                  style: type.label.copyWith(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: c.danger,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _part(
          context,
          title: AppStrings.deleteAccountGoes,
          text: AppStrings.deleteAccountGoesText,
          icon: Icons.delete_outline_rounded,
          tone: c.danger,
          counts: preview.removed,
        ),
        // A community account that never added a patient leaves none behind.
        if (!signedInIsCommunityOnly() ||
            preview.kept.values.any((count) => count > 0)) ...[
          const SizedBox(height: 14),
          _part(
            context,
            title: AppStrings.deleteAccountStays,
            text: AppStrings.deleteAccountStaysText,
            icon: Icons.folder_shared_outlined,
            tone: c.info,
            counts: preview.kept,
          ),
        ],
        if (!signedInIsCommunityOnly() &&
            !signedInIsLimited() &&
            (preview.kept['patients'] ?? 0) > 0) ...[
          const SizedBox(height: 14),
          _cases(context),
        ],
        const SizedBox(height: 14),
        HomeSurface(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Head(
                icon: Icons.lock_outline_rounded,
                tone: c.danger,
                title: context.tr('Confirm deletion'),
              ),
              const SizedBox(height: 14),
              if (preview.needsPassword) ...[
                NLTextField(
                  key: const ValueKey('delete-account-password'),
                  label: context.tr(AppStrings.password),
                  icon: Icons.key_rounded,
                  soft: true,
                  required: true,
                  controller: _password,
                  enabled: !_deleting,
                  ltr: true,
                  obscureText: !_showPassword,
                  showObscureToggle: true,
                  onToggleObscure: () =>
                      setState(() => _showPassword = !_showPassword),
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 12),
              ],
              if (preview.appleSignIn) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.apple, size: 18, color: c.muted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr(AppStrings.deleteAccountApple),
                        style: type.small.copyWith(color: c.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              AnimatedContainer(
                duration: NewLookMetrics.reduceMotion(context)
                    ? Duration.zero
                    : NewLookMetrics.tap,
                padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 12, 4),
                decoration: BoxDecoration(
                  color: _understood ? c.dangerFill : c.field,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _understood
                        ? c.danger.withValues(alpha: .35)
                        : c.hairline,
                  ),
                ),
                child: NLCheckbox(
                  key: const ValueKey('delete-account-understood'),
                  value: _understood,
                  onChanged: (value) {
                    if (_deleting) return;
                    setState(() {
                      _understood = value;
                      _error = null;
                    });
                  },
                  label: NLFieldLabel(
                    context.tr(AppStrings.deleteAccountUnderstood),
                    required: true,
                    style: type.small.copyWith(
                      color: c.text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Semantics(
                  liveRegion: true,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.error_outline_rounded,
                          size: 17,
                          color: c.danger,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _error!,
                          style: type.small.copyWith(color: c.danger),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              ListenableBuilder(
                listenable: _password,
                builder: (context, _) {
                  final password = context.tr(AppStrings.password);
                  final confirmation = context.tr('Your confirmation');
                  final missing = [
                    if (preview.needsPassword && _password.text.isEmpty)
                      password,
                    if (!_understood) confirmation,
                  ];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // The line keeps its room, so the button never moves
                      // away from under the finger.
                      Visibility(
                        visible: missing.isNotEmpty && !_deleting,
                        maintainSize: true,
                        maintainAnimation: true,
                        maintainState: true,
                        child: NLMissingLine(
                          missing.isEmpty ? [confirmation] : missing,
                          padding: const EdgeInsets.only(bottom: 8),
                        ),
                      ),
                      NLPrimaryButton(
                        key: const ValueKey('delete-account-button'),
                        label: context.tr(AppStrings.deleteAccountButton),
                        icon: Icons.delete_outline_rounded,
                        arrow: false,
                        destructive: true,
                        radius: 16,
                        fontSize: 16,
                        loading: _deleting,
                        onPressed: missing.isEmpty ? _delete : null,
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickColleague() async {
    final picked = await pickColleague(
      context,
      title: 'Give your cases to a colleague',
      about:
          'They become the doctor of all your cases as soon as your account is deleted.',
      action: 'Choose',
      actionIcon: Icons.check_rounded,
      find: widget.findDoctors,
    );
    if (picked != null && mounted) setState(() => _colleague = picked);
  }

  /// Who takes the cases over: a colleague, or nobody for now.
  Widget _cases(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final colleague = _colleague;
    return NLWinePanel(
      borderRadius: BorderRadius.circular(22),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: nlWineGlass(radius: 13),
                child: Icon(
                  Icons.swap_horiz_rounded,
                  size: 21,
                  color: c.panelText,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.tr('Who follows your cases after you?'),
                  style: type.label.copyWith(
                    fontSize: 16,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: c.panelText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: nlWineGlass(radius: 16),
            child: Row(
              children: [
                if (colleague != null) ...[
                  ProfileAvatar(
                    name: colleague.name,
                    image: colleague.image,
                    size: 40,
                  ),
                  const SizedBox(width: 10),
                ] else ...[
                  Icon(
                    Icons.person_outline_rounded,
                    size: 20,
                    color: c.panelAccent,
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    colleague == null
                        ? context.tr(
                            'Without a colleague the cases stay with no doctor, until another doctor asks for them.',
                          )
                        : context
                              .tr('All your cases go to {name}.')
                              .replaceAll('{name}', colleague.name),
                    key: const ValueKey('delete-account-cases'),
                    style: type.small.copyWith(
                      fontSize: 13.5,
                      color: colleague == null ? c.panelMuted : c.panelText,
                      fontWeight: colleague == null
                          ? FontWeight.w400
                          : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          NLSecondaryButton(
            key: const ValueKey('delete-account-colleague'),
            icon: Icons.person_search_outlined,
            label: context.tr(
              colleague == null
                  ? 'Give them to a colleague'
                  : 'Choose another colleague',
            ),
            height: 48,
            radius: 15,
            fontSize: 15,
            shrink: true,
            onPressed: _deleting ? null : _pickColleague,
          ),
          if (colleague != null)
            Align(
              child: NLLink(
                key: const ValueKey('delete-account-no-colleague'),
                icon: Icons.person_off_outlined,
                color: c.panelText,
                fontSize: 14,
                label: context.tr('Leave them with no doctor'),
                onTap: () {
                  if (!_deleting) setState(() => _colleague = null);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _part(
    BuildContext context, {
    required String title,
    required String text,
    required IconData icon,
    required Color tone,
    required Map<String, int> counts,
  }) {
    final c = context.nl;
    final type = context.nlType;
    final rows = [
      for (final MapEntry(:key, :value) in counts.entries)
        if (value > 0 && _countLabels[key] != null)
          (key, context.tr(_countLabels[key]!), value),
    ];
    return HomeSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  tone.withValues(alpha: c.isDark ? .12 : .07),
                  tone.withValues(alpha: 0),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Head(icon: icon, tone: tone, title: context.tr(title)),
                const SizedBox(height: 10),
                Text(
                  context.tr(text),
                  style: type.small.copyWith(fontSize: 13.5, color: c.muted),
                ),
              ],
            ),
          ),
          if (rows.isNotEmpty)
            Container(
              margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: c.field,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.hairline),
              ),
              child: Column(
                children: [
                  for (final (i, (key, label, count)) in rows.indexed)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        border: i == 0
                            ? null
                            : Border(top: BorderSide(color: c.hairline)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _countIcons[key] ?? Icons.circle_outlined,
                            size: 17,
                            color: tone,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              label,
                              style: type.small.copyWith(
                                fontSize: 13.5,
                                color: c.text,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            constraints: const BoxConstraints(minWidth: 32),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: tone.withValues(alpha: c.isDark ? .2 : .1),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '$count',
                              textAlign: TextAlign.center,
                              style: type.small.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: tone,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Head extends StatelessWidget {
  const _Head({required this.icon, required this.tone, required this.title});

  final IconData icon;
  final Color tone;
  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: tone.withValues(alpha: c.isDark ? .18 : .1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: tone),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: context.nlType.label.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

const _countIcons = {
  'posts': Icons.article_outlined,
  'post_comments': Icons.mode_comment_outlined,
  'chat_messages': Icons.chat_bubble_outline_rounded,
  'groups': Icons.groups_outlined,
  'patients': Icons.personal_injury_outlined,
  'answers': Icons.checklist_rounded,
  'consultations': Icons.medical_services_outlined,
  'patient_comments': Icons.forum_outlined,
};

/// The server's keys; one this app does not know is left out.
const _countLabels = {
  'posts': AppStrings.deletionPosts,
  'post_comments': AppStrings.deletionPostComments,
  'chat_messages': AppStrings.deletionChatMessages,
  'groups': AppStrings.deletionGroups,
  'patients': AppStrings.deletionPatients,
  'answers': AppStrings.deletionAnswers,
  'consultations': AppStrings.deletionConsultations,
  'patient_comments': AppStrings.deletionPatientComments,
};
