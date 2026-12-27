import 'package:egy_akin/app/constants/website_links.dart';
import 'package:egy_akin/app/services/deep_link_handler.dart';
import 'package:egy_akin/app/shared/functions/first_form_error.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_centers/data/center_invite_link.dart';
import 'package:egy_akin/features/v4_centers/data/centers_api.dart';
import 'package:egy_akin/features/v4_centers/presentation/center_invite_notice.dart';
import 'package:egy_akin/features/v4_invites/data/consultation_invite_api.dart';
import 'package:egy_akin/features/v4_invites/data/doctor_invite_api.dart';
import 'package:egy_akin/features/v4_invites/data/doctor_invite_link.dart';
import 'package:egy_akin/features/v4_invites/presentation/consultation_invite_notice.dart';
import 'package:egy_akin/features/v4_invites/presentation/doctor_invite_notice.dart';

import '../../../../exports.dart';
import '../kept_sign_up.dart';
import '../widgets/new_look/nl_auth_parts.dart';
import '../widgets/new_look/nl_auth_shell.dart';
import '../widgets/new_look/nl_register_fields.dart';

/// Register in two steps: the account first, then the professional data.
/// Both steps stay mounted, so every value survives going back and forth,
/// and "Create the account" makes the same single [AuthenticationCubit.register]
/// call as before.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _step1Key = GlobalKey<FormState>();
  int _step = 1;
  bool _step1Tried = false;

  /// The Google or Apple sign-in started from here, and the one that did not
  /// work with its reason.
  NLSocialProvider? _lastUsed;
  NLSocialProvider? _pending;
  NLSocialProvider? _failed;
  String? _socialError;

  /// What stopped the sign-up, when it is about no field on the page.
  String? _error;

  /// Center invite token from `/tools/invite/{token}` (P2-F8).
  String? _centerToken;

  /// A consultation's invitation from `/invite/{token}`.
  String? _consultationToken;

  /// A colleague's invite from `/invite/dr-…`.
  String? _doctorToken;

  /// Keeps what is typed for a way back to this page.
  late final StreamSubscription<AuthenticationState> _typed;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<AuthenticationCubit>();
    cubit.bringBackSignUp(KeptSignUp.read());
    _typed = cubit.stream.listen((_) => KeptSignUp.write(cubit.signUpValues));
    if (!cubit.hasDynamicRegistrationForm && !cubit.registrationFormLoading) {
      cubit.loadRegistrationForm();
    }
    NLLastUsedStore.read().then((value) {
      if (mounted && value != null) setState(() => _lastUsed = value);
    });
    _consumePendingInviteToken();
    _consumePendingCenterToken();
    _consumePendingDoctorToken();
  }

  @override
  void dispose() {
    unawaited(_typed.cancel());
    super.dispose();
  }

  Future<void> _consumePendingDoctorToken() async {
    final token = await DoctorInviteLink.pending();
    if (!mounted || token == null) return;
    context.read<AuthenticationCubit>().registerDoctorToken = token;
    setState(() => _doctorToken = token);
  }

  void _doctorInviteNotFound() {
    context.read<AuthenticationCubit>().registerDoctorToken = null;
    unawaited(DoctorInviteLink.clear());
  }

  Future<void> _consumePendingCenterToken() async {
    final token = await CenterInviteLink.pending();
    if (!mounted || token == null) return;
    context.read<AuthenticationCubit>().applyCenterToken(token);
    setState(() => _centerToken = token);
  }

  void _centerInviteExpired() {
    context.read<AuthenticationCubit>().applyCenterToken(null);
    unawaited(CenterInviteLink.clear());
  }

  Future<void> _consumePendingInviteToken() async {
    final token = await DeepLinkHandler().getPendingInviteToken(clear: false);
    if (!mounted || token == null || token.isEmpty) return;
    context.read<AuthenticationCubit>().applyInviteToken(token);
    setState(() => _consultationToken = token);
  }

  void _consultationInviteEnded() {
    context.read<AuthenticationCubit>().dropInviteToken();
    unawaited(DeepLinkHandler().clearPendingInviteToken());
  }

  Future<void> _next() async {
    setState(() {
      _step1Tried = true;
      _socialError = null;
    });
    if (!(_step1Key.currentState?.validate() ?? false)) {
      _showStep1Error();
      return;
    }
    FocusScope.of(context).unfocus();
    final free = await context
        .read<AuthenticationCubit>()
        .isRegisterEmailFree();
    if (!mounted) return;
    if (free) {
      setState(() => _step = 2);
    } else {
      _step1Key.currentState?.validate();
      _showStep1Error();
    }
  }

  void _showStep1Error() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final form = _step1Key.currentContext;
    if (form != null && form.mounted) showFirstFormError(form);
  });

  /// Opens the step of the first refused field, with the server's words under
  /// each one. A refusal about no field is said above the button.
  void _onRefused(AuthenticationCubit cubit, String message) {
    final refused = cubit.registerFieldErrors.keys.toSet();
    final step1 = refused.any(
      (key) => key == 'invite_code' || nlRegisterStep1Keys.contains(key),
    );
    final drawn = {
      'invite_code',
      ...nlRegisterStep1Keys,
      for (final field in cubit.visibleRegistrationFields()) field.key,
    };
    setState(() {
      _error = refused.isNotEmpty && refused.every(drawn.contains)
          ? null
          : message;
      if (step1) _step = 1;
    });
    final form = step1 ? _step1Key : cubit.registerFormKey;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      form.currentState?.validate();
      final fields = form.currentContext;
      if (fields != null && refused.isNotEmpty) showFirstFormError(fields);
    });
  }

  void _back() => setState(() => _step = 1);

  @override
  Widget build(BuildContext context) {
    // The language button is on this page.
    context.watch<LocalizationBloc>();
    return NewLookTheme(
      child: PopScope(
        canPop: _step == 1,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && _step == 2) _back();
        },
        child: BlocConsumer<AuthenticationCubit, AuthenticationState>(
          listener: (context, state) {
            state.maybeWhen(
              loading: () => setState(() => _error = null),
              initial: () => _pending = null,
              loaded: (doctorData, isSignInSuccess, isRegisterSuccess) {
                unawaited(_typed.cancel());
                KeptSignUp.clear();
                final provider = _pending;
                if (provider != null) {
                  unawaited(NLLastUsedStore.write(provider));
                }
                Navigator.of(
                  context,
                ).pushReplacementNamed(AppRoutes.home, arguments: 0);
                final refusal = AuthenticationCubit.get(context).inviteRefusal;
                if (refusal != null) {
                  customSnackBar(message: refusal, context: context);
                }
              },
              error: (message) {
                final provider = _pending;
                if (provider == null) {
                  _onRefused(AuthenticationCubit.get(context), message);
                  return;
                }
                setState(() {
                  _pending = null;
                  _failed = provider;
                  _socialError = message;
                });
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
              kind: NLAuthKind.register,
              form: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_centerToken != null &&
                      sl.isRegistered<CentersApi>()) ...[
                    CenterInviteNotice(
                      api: sl<CentersApi>(),
                      token: _centerToken!,
                      onExpired: _centerInviteExpired,
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (_consultationToken case final token?
                      when sl.isRegistered<ConsultationInviteApi>())
                    ConsultationInviteNotice(
                      api: sl<ConsultationInviteApi>(),
                      token: token,
                      onOpen: (invitation) => context
                          .read<AuthenticationCubit>()
                          .applyInviteToken(token, email: invitation.email),
                      onEnded: _consultationInviteEnded,
                      onHaveAccount: () => Navigator.of(
                        context,
                      ).pushReplacementNamed(AppRoutes.signIn),
                    ),
                  if (_doctorToken case final token?
                      when sl.isRegistered<DoctorInviteApi>())
                    DoctorInviteNotice(
                      api: sl<DoctorInviteApi>(),
                      token: token,
                      onNotFound: _doctorInviteNotFound,
                    ),
                  _RegisterForm(
                    step: _step,
                    step1Key: _step1Key,
                    step1Tried: _step1Tried,
                    loading: loading,
                    error: _error,
                    lastUsed: _lastUsed,
                    failed: _failed,
                    socialError: _socialError,
                    onSocialStart: (provider) => setState(() {
                      _pending = provider;
                      _socialError = null;
                    }),
                    onNext: _next,
                    onBack: _back,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RegisterForm extends StatelessWidget {
  const _RegisterForm({
    required this.step,
    required this.step1Key,
    required this.step1Tried,
    required this.loading,
    required this.error,
    required this.lastUsed,
    required this.failed,
    required this.socialError,
    required this.onSocialStart,
    required this.onNext,
    required this.onBack,
  });

  final int step;
  final GlobalKey<FormState> step1Key;
  final bool step1Tried;
  final bool loading;
  final String? error;
  final NLSocialProvider? lastUsed;
  final NLSocialProvider? failed;
  final String? socialError;
  final ValueChanged<NLSocialProvider> onSocialStart;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final cubit = AuthenticationCubit.get(context);
    final c = context.nl;
    final type = context.nlType;
    final width = MediaQuery.sizeOf(context).width;

    // Also above the loading ring and the error, so the way back to sign in
    // is always there.
    final tabs = NLTabs(
      labels: [
        context.tr(AppStrings.nlSignInTab),
        context.tr(AppStrings.nlCreateAccountTab),
      ],
      selected: 1,
      height: width >= Breakpoints.medium && width < Breakpoints.expanded
          ? 56
          : 52,
      onSelect: (index) {
        if (index == 0) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.signIn);
        }
      },
    );

    if (cubit.registrationFormLoading && !cubit.hasDynamicRegistrationForm) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tabs,
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: c.text,
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (cubit.registrationFormFailed && !cubit.hasDynamicRegistrationForm) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            tabs,
            const SizedBox(height: 24),
            NLNotice(
              kind: NLNoticeKind.danger,
              text: context.tr(AppStrings.somethingWentWrong),
            ),
            const SizedBox(height: 16),
            NLSecondaryButton(
              label: context.tr(AppStrings.tryAgain),
              icon: Icons.refresh_rounded,
              onPressed: () => cubit.loadRegistrationForm(forceNetwork: true),
            ),
          ],
        ),
      );
    }

    final step1 = Form(
      key: step1Key,
      autovalidateMode: step1Tried
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            tabs,
            const SizedBox(height: 22),
            NLSocialButtons(
              isDark: c.isDark,
              enabled: !loading && !cubit.isCheckingEmail,
              lastUsed: lastUsed,
              onStart: onSocialStart,
              failed: failed,
              error: socialError,
            ),
            const SizedBox(height: 18),
            NLOrDivider(label: context.tr(AppStrings.or)),
            const SizedBox(height: 18),
            NLStepIndicator(
              key: const ValueKey('nl-step-1'),
              step: 1,
              total: 2,
              label: context.tr(AppStrings.nlStep1Of2),
            ),
            const SizedBox(height: 18),
            const NLOfflineLine(),
            NLRegisterStep1(cubit: cubit, onSubmit: onNext),
            const SizedBox(height: 4),
            NLPrimaryButton(
              key: const ValueKey('nl-register-next'),
              label: context.tr(AppStrings.nlNext),
              icon: Icons.arrow_forward_rounded,
              arrow: true,
              showMissingLine: false,
              loading: cubit.isCheckingEmail,
              missing: nlRegisterMissing(context, cubit, step1: true),
              onPressed: onNext,
            ),
          ],
        ),
      ),
    );

    final step2 = Form(
      key: cubit.registerFormKey,
      autovalidateMode: cubit.registerErrorValid == 0
          ? AutovalidateMode.disabled
          : AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: NLLink(
              key: const ValueKey('nl-register-back'),
              label: context.tr(AppStrings.nlBackToAccount),
              icon: Icons.arrow_back_rounded,
              onTap: () {
                if (!loading) onBack();
              },
              color: c.muted,
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          NLStepIndicator(
            key: const ValueKey('nl-step-2'),
            step: 2,
            total: 2,
            label: context.tr(AppStrings.nlStep2Of2),
          ),
          const SizedBox(height: 18),
          const NLOfflineLine(),
          NLRegisterStep2(cubit: cubit),
          const SizedBox(height: 8),
          NLCheckbox(
            key: const ValueKey('nl-register-privacy'),
            value: cubit.isConfirmationChecked,
            onChanged: (value) {
              cubit.isConfirmationChecked = value;
              cubit.refreshScreen();
            },
            label: Text.rich(
              TextSpan(
                text: '${context.tr(AppStrings.iHaveReadAndAgreeToThe)} ',
                style: type.small.copyWith(color: c.muted),
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: NLLink(
                      label: context.tr(AppStrings.privacyPolicy),
                      minHeight: 0,
                      fontSize: type.small.fontSize ?? 14,
                      onTap: () => launchURL(
                        url: WebsiteLinks.url(
                          WebsiteLinks.policy,
                          languageCode: context.currentLocale?.languageCode,
                        ),
                        onError: (error) => showErrorDialog(context, error),
                      ),
                    ),
                  ),
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: c.danger),
                    semanticsLabel: ', ${context.tr('required')}',
                  ),
                ],
              ),
            ),
          ),
          if (error case final message? when message.isNotEmpty)
            NLFieldMessage(
              key: const ValueKey('nl-register-error'),
              text: context.tr(message),
              icon: Icons.warning_amber_rounded,
            ),
          const SizedBox(height: 12),
          NLPrimaryButton(
            key: const ValueKey('nl-register-button'),
            label: context.tr(AppStrings.nlCreateAccountButton),
            icon: Icons.person_add_alt_1_rounded,
            showMissingLine: false,
            loading: loading,
            loadingLabel: context.tr(AppStrings.nlCreatingAccount),
            missing: [
              ...nlRegisterMissing(context, cubit, step1: false),
              if (!cubit.isConfirmationChecked)
                context.tr(AppStrings.privacyPolicy),
            ],
            onPressed: () async => await cubit.register(context),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Visibility(visible: step == 1, maintainState: true, child: step1),
        Visibility(visible: step == 2, maintainState: true, child: step2),
        const SizedBox(height: 20),
        Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              NLLink(
                label: context.tr(AppStrings.nlHaveAccountSignIn),
                icon: Icons.login_rounded,
                color: c.muted,
                weight: FontWeight.w500,
                onTap: () => Navigator.of(
                  context,
                ).pushReplacementNamed(AppRoutes.signIn),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
