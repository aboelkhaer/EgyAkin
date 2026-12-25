import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/app/services/doctor_leftovers.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/script_loader.dart';
import 'package:egy_akin/features/v4_case_team/data/case_team_api.dart';
import 'package:egy_akin/features/v4_case_team/presentation/pick_colleague_sheet.dart';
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
  if (deleted) await DoctorLeftovers.clearDrafts();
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
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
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
        NLNotice(
          kind: NLNoticeKind.danger,
          text: context.tr(AppStrings.deleteAccountWarning),
        ),
        const SizedBox(height: 20),
        _part(
          context,
          title: AppStrings.deleteAccountGoes,
          text: AppStrings.deleteAccountGoesText,
          icon: Icons.delete_outline_rounded,
          counts: preview.removed,
        ),
        // A community account that never added a patient leaves none behind.
        if (!signedInIsCommunityOnly() ||
            preview.kept.values.any((count) => count > 0)) ...[
          const SizedBox(height: 12),
          _part(
            context,
            title: AppStrings.deleteAccountStays,
            text: AppStrings.deleteAccountStaysText,
            icon: Icons.folder_shared_outlined,
            counts: preview.kept,
          ),
        ],
        if (!signedInIsCommunityOnly() &&
            !signedInIsLimited() &&
            (preview.kept['patients'] ?? 0) > 0) ...[
          const SizedBox(height: 12),
          _cases(context),
        ],
        const SizedBox(height: 20),
        if (preview.needsPassword) ...[
          NLTextField(
            key: const ValueKey('delete-account-password'),
            label: context.tr(AppStrings.password),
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
          Text(
            context.tr(AppStrings.deleteAccountApple),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 12),
        ],
        NLCheckbox(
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
            style: type.small.copyWith(color: c.text),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(_error!, style: type.small.copyWith(color: c.danger)),
          ),
        ],
        const SizedBox(height: 16),
        ListenableBuilder(
          listenable: _password,
          builder: (context, _) {
            final password = context.tr(AppStrings.password);
            final confirmation = context.tr('Your confirmation');
            final missing = [
              if (preview.needsPassword && _password.text.isEmpty) password,
              if (!_understood) confirmation,
            ];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The line keeps its room, so the button never moves away
                // from under the finger.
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
                  loading: _deleting,
                  onPressed: missing.isEmpty ? _delete : null,
                ),
              ],
            );
          },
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
    return NLCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.swap_horiz_rounded, size: 20, color: c.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.tr('Who follows your cases after you?'),
                  style: type.label.copyWith(
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            colleague == null
                ? context.tr(
                    'Without a colleague the cases stay with no doctor, until another doctor asks for them.',
                  )
                : context
                      .tr('All your cases go to {name}.')
                      .replaceAll('{name}', colleague.name),
            key: const ValueKey('delete-account-cases'),
            style: type.small.copyWith(
              color: colleague == null ? c.muted : c.text,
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
            height: 46,
            onPressed: _deleting ? null : _pickColleague,
          ),
          if (colleague != null)
            Align(
              child: NLLink(
                key: const ValueKey('delete-account-no-colleague'),
                icon: Icons.person_off_outlined,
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
    required Map<String, int> counts,
  }) {
    final c = context.nl;
    final type = context.nlType;
    final rows = [
      for (final MapEntry(:key, :value) in counts.entries)
        if (value > 0 && _countLabels[key] != null)
          (context.tr(_countLabels[key]!), value),
    ];
    return NLCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: c.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.tr(title),
                  style: type.label.copyWith(
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            context.tr(text),
            style: type.small.copyWith(color: c.muted),
          ),
          for (final (label, count) in rows)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: type.small.copyWith(color: c.text),
                    ),
                  ),
                  Text(
                    '$count',
                    style: type.small.copyWith(
                      fontWeight: FontWeight.w700,
                      color: c.text,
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
