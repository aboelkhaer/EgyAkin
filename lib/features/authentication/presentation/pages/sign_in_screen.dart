import 'package:egy_akin/app/shared/functions/blocked_dialog.dart';
import 'package:egy_akin/app/services/blocked_account_note.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/chat/data/services/chat_realtime_service.dart';

import '../../../../app/services/deep_link_handler.dart';
import '../../../../exports.dart';
import '../../../v4_invites/data/consultation_invite_api.dart';
import '../../../v4_invites/presentation/consultation_invite_notice.dart';
import '../widgets/new_look/nl_auth_parts.dart';
import '../widgets/new_look/nl_auth_shell.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  NLSocialProvider? _lastUsed;

  /// Social sign-in started from this screen, saved as "last used" once it
  /// succeeds.
  NLSocialProvider? _pending;

  /// The invitation to a consultation this sign-in came from.
  String? _invitation;

  /// Last sign-in error, shown under the password field.
  String? _error;

  /// The Google or Apple sign-in that did not work, and why.
  NLSocialProvider? _failed;
  String? _socialError;

  /// This device was signed out, or refused, because the account is blocked.
  bool _blocked = false;

  /// The offline line says it all, so no second error beside it.
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    NLLastUsedStore.read().then((value) {
      if (mounted && value != null) setState(() => _lastUsed = value);
    });
    unawaited(_readInvitation());
    unawaited(_readBlocked());
  }

  Future<void> _readBlocked() async {
    final blocked = await BlockedAccountNote.take();
    if (mounted && blocked) setState(() => _blocked = true);
  }

  /// The home screen joins the consultation once the person is signed in.
  Future<void> _readInvitation() async {
    final token = await DeepLinkHandler().getPendingInviteToken();
    if (!mounted || token == null || token.isEmpty) return;
    setState(() => _invitation = token);
  }

  void _clearError() {
    if (_error == null && _socialError == null) return;
    setState(() => _error = _socialError = null);
  }

  void _onConnection(bool online) => setState(() {
    _offline = !online;
    if (online) _error = _socialError = null;
  });

  @override
  Widget build(BuildContext context) {
    // The language button is on this page.
    context.watch<LocalizationBloc>();
    return NewLookTheme(
      child: BlocConsumer<AuthenticationCubit, AuthenticationState>(
        listener: (context, state) {
          state.maybeWhen(
            loaded: (doctorData, isSignInSuccess, isRegisterSuccess) {
              final provider = _pending;
              if (provider != null) {
                unawaited(NLLastUsedStore.write(provider));
              }
              // Online immediately after login — don't wait for Home to open.
              if (sl.isRegistered<ChatRealtimeService>()) {
                unawaited(
                  sl<ChatRealtimeService>().bootstrapFromLocalSession(),
                );
              }
              Navigator.of(
                context,
              ).pushReplacementNamed(AppRoutes.home, arguments: 0);
            },
            error: (message) => setState(() {
              _failed = _pending;
              _pending = null;
              if (AuthenticationCubit.get(context).signInBlocked) {
                // Said once, over the form, with the way to ask about it.
                _blocked = true;
                return;
              }
              if (_failed == null) {
                _error = message;
              } else {
                _socialError = message;
              }
            }),
            initial: () {
              _pending = null;
            },
            orElse: () => null,
          );
        },
        builder: (context, state) {
          final loading = state.maybeWhen(
            loading: () => true,
            orElse: () => false,
          );
          return NLAuthShell(
            kind: NLAuthKind.signIn,
            form: _SignInForm(
              loading: loading,
              blocked: _blocked,
              error: _offline ? null : _error,
              failed: _failed,
              socialError: _offline ? null : _socialError,
              onConnection: _onConnection,
              invitation: _invitation,
              lastUsed: _lastUsed,
              onEdited: _clearError,
              onSocialStart: (provider) {
                _pending = provider;
                _clearError();
              },
            ),
          );
        },
      ),
    );
  }
}

class _SignInForm extends StatefulWidget {
  const _SignInForm({
    required this.loading,
    required this.blocked,
    required this.error,
    required this.failed,
    required this.socialError,
    required this.onConnection,
    required this.lastUsed,
    required this.invitation,
    required this.onEdited,
    required this.onSocialStart,
  });

  final bool loading;
  final bool blocked;
  final String? error;
  final NLSocialProvider? failed;
  final String? socialError;
  final ValueChanged<bool> onConnection;
  final NLSocialProvider? lastUsed;
  final String? invitation;
  final VoidCallback onEdited;
  final ValueChanged<NLSocialProvider> onSocialStart;

  @override
  State<_SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<_SignInForm> {
  final _emailFocus = FocusNode(debugLabel: 'signin-email');
  final _passwordFocus = FocusNode(debugLabel: 'signin-password');
  late final _email = TextEditingController(
    text: AuthenticationCubit.get(context).signInEmail,
  );
  late final _password = TextEditingController(
    text: AuthenticationCubit.get(context).signInPassword,
  );

  /// The typed e-mail goes along and comes back, so it is typed once.
  Future<void> _resetPassword() async {
    final cubit = AuthenticationCubit.get(context);
    final result = await Navigator.of(context).pushNamed(
      AppRoutes.resetPassword,
      arguments: cubit.signInEmail.trim(),
    );
    if (!mounted || result is! ResetPasswordResult) return;
    setState(() {
      if (result.email.isNotEmpty) {
        cubit.signInEmail = _email.text = result.email;
      }
      if (result.changed) cubit.signInPassword = _password.text = '';
    });
    if (result.changed) {
      widget.onEdited();
      _passwordFocus.requestFocus();
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = AuthenticationCubit.get(context);
    final c = context.nl;
    final type = context.nlType;
    final split = MediaQuery.sizeOf(context).width >= Breakpoints.expanded;
    final loading = widget.loading;
    final error = widget.error;
    final lastUsed = widget.lastUsed;
    final onEdited = widget.onEdited;
    final onSocialStart = widget.onSocialStart;

    void submit() {
      cubit.signInBlocked = false;
      onEdited();
      cubit.signIn();
    }

    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          NLTabs(
            labels: [
              context.tr(AppStrings.nlSignInTab),
              context.tr(AppStrings.nlCreateAccountTab),
            ],
            selected: 0,
            height: split
                ? 52
                : (MediaQuery.sizeOf(context).width >= 600 ? 56 : 52),
            onSelect: (_) =>
                Navigator.of(context).pushReplacementNamed(AppRoutes.register),
          ),
          if (split) ...[
            const SizedBox(height: 26),
            Text(
              context.tr(AppStrings.nlWelcomeBackDoctor),
              style: type.heading1.copyWith(fontSize: 30, color: c.text),
            ),
          ],
          const SizedBox(height: 18),
          if (widget.invitation case final token?
              when sl.isRegistered<ConsultationInviteApi>())
            ConsultationInviteNotice(
              api: sl<ConsultationInviteApi>(),
              token: token,
              onEnded: () => DeepLinkHandler().clearPendingInviteToken(),
            ),
          if (widget.blocked) ...[
            NLNotice(
              key: const ValueKey('nl-signin-blocked'),
              text:
                  '${context.tr(AppStrings.nlAccountBlockedTitle)}. '
                  '${context.tr(AppStrings.nlAccountBlockedBody)}',
              kind: NLNoticeKind.danger,
              icon: Icons.block_rounded,
            ),
            const SizedBox(height: 10),
            NLSecondaryButton(
              key: const ValueKey('nl-signin-contact'),
              icon: Icons.mail_outline_rounded,
              label: context.tr(AppStrings.nlContactSupport),
              onPressed: () => unawaited(openSupportEmail(context)),
            ),
            const SizedBox(height: 16),
          ],
          NLOfflineLine(
            text: AppStrings.nlOfflineSignIn,
            onChanged: widget.onConnection,
          ),
          Form(
            key: cubit.signInFormKey,
            autovalidateMode: cubit.signInErrorValidCounter == 0
                ? AutovalidateMode.disabled
                : AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NLTextField(
                  key: const ValueKey('nl-signin-email'),
                  label: context.tr(AppStrings.email),
                  required: true,
                  controller: _email,
                  focusNode: _emailFocus,
                  keyboardType: TextInputType.emailAddress,
                  reserveError: true,
                  ltr: true,
                  autofillHints: const [AutofillHints.email],
                  onChanged: (value) {
                    setState(() => cubit.signInEmail = value);
                    onEdited();
                  },
                  validator: (value) => AppValidators.emailValidator(value),
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                ),
                const SizedBox(height: 2),
                NLTextField(
                  key: const ValueKey('nl-signin-password'),
                  reserveError: true,
                  below: error == null || error.isEmpty
                      ? null
                      : NLFieldMessage(
                          key: const ValueKey('nl-signin-error'),
                          text: context.tr(error),
                          icon: Icons.warning_amber_rounded,
                        ),
                  label: context.tr(AppStrings.password),
                  required: true,
                  // Keep "Forgot it?" out of Tab order (email → password).
                  trailing: ExcludeFocus(
                    child: NLLink(
                      label: context.tr(AppStrings.nlForgotIt),
                      icon: Icons.lock_reset_rounded,
                      minHeight: 24,
                      onTap: _resetPassword,
                    ),
                  ),
                  controller: _password,
                  focusNode: _passwordFocus,
                  keyboardType: TextInputType.visiblePassword,
                  obscureText: cubit.signInObscureText,
                  onToggleObscure: () => cubit.showPasswordFunction(),
                  enableSuggestions: false,
                  autofillHints: const [AutofillHints.password],
                  onChanged: (value) {
                    setState(() => cubit.signInPassword = value);
                    onEdited();
                  },
                  validator: (value) => AppValidators.passwordValidator(value),
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) {
                    if (!loading) submit();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          NLPrimaryButton(
            icon: Icons.login_rounded,
            keepLine: true,
            key: const ValueKey('nl-signin-button'),
            label: context.tr(AppStrings.nlSignInTab),
            loadingLabel: context.tr(AppStrings.nlSigningIn),
            loading: loading,
            missing: [
              if (cubit.signInEmail.trim().isEmpty)
                context.tr(AppStrings.email),
              if (cubit.signInPassword.isEmpty)
                context.tr(AppStrings.password),
            ],
            onPressed: submit,
          ),
          const SizedBox(height: 18),
          NLOrDivider(label: context.tr(AppStrings.or)),
          const SizedBox(height: 18),
          NLSocialButtons(
            isDark: c.isDark,
            enabled: !loading,
            lastUsed: lastUsed,
            onStart: onSocialStart,
            failed: widget.failed,
            error: widget.socialError,
          ),
          if (split) ...[
            const SizedBox(height: 18),
            Text(
              context.tr(AppStrings.nlSameAccountAsWebsite),
              style: type.small.copyWith(color: c.muted),
            ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
