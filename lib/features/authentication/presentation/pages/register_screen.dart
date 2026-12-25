import 'package:egy_akin/app/services/deep_link_handler.dart';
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

  /// Center invite token from `/tools/invite/{token}` (P2-F8).
  String? _centerToken;

  /// A consultation's invitation from `/invite/{token}`.
  String? _consultationToken;

  /// A colleague's invite from `/invite/dr-…`.
  String? _doctorToken;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<AuthenticationCubit>();
    if (!cubit.hasDynamicRegistrationForm && !cubit.registrationFormLoading) {
      cubit.loadRegistrationForm();
    }
    _consumePendingInviteToken();
    _consumePendingCenterToken();
    _consumePendingDoctorToken();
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

  void _next() {
    setState(() => _step1Tried = true);
    if (_step1Key.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();
      setState(() => _step = 2);
    }
  }

  void _back() => setState(() => _step = 1);

  @override
  Widget build(BuildContext context) {
    return NewLookTheme(
      child: PopScope(
        canPop: _step == 1,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && _step == 2) _back();
        },
        child: BlocConsumer<AuthenticationCubit, AuthenticationState>(
          listener: (context, state) {
            state.maybeWhen(
              loaded: (doctorData, isSignInSuccess, isRegisterSuccess) {
                Navigator.of(
                  context,
                ).pushReplacementNamed(AppRoutes.home, arguments: 0);
                final refusal = AuthenticationCubit.get(context).inviteRefusal;
                if (refusal != null) {
                  customSnackBar(message: refusal, context: context);
                }
              },
              error: (message) {
                // The invitation code is on the first step.
                final cubit = AuthenticationCubit.get(context);
                if (cubit.registerFieldErrors['invite_code'] != null) {
                  setState(() => _step = 1);
                  _step1Key.currentState?.validate();
                }
                customSnackBar(message: context.tr(message), context: context);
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
    required this.onNext,
    required this.onBack,
  });

  final int step;
  final GlobalKey<FormState> step1Key;
  final bool step1Tried;
  final bool loading;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final cubit = AuthenticationCubit.get(context);
    final c = context.nl;
    final type = context.nlType;
    final width = MediaQuery.sizeOf(context).width;

    if (cubit.registrationFormLoading && !cubit.hasDynamicRegistrationForm) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: c.text),
          ),
        ),
      );
    }

    if (cubit.registrationFormFailed && !cubit.hasDynamicRegistrationForm) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NLNotice(
              kind: NLNoticeKind.danger,
              text: context.tr(AppStrings.somethingWentWrong),
            ),
            const SizedBox(height: 16),
            NLSecondaryButton(
              label: context.tr(AppStrings.tryAgain),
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
            NLTabs(
              labels: [
                context.tr(AppStrings.nlSignInTab),
                context.tr(AppStrings.nlCreateAccountTab),
              ],
              selected: 1,
              height:
                  width >= Breakpoints.medium && width < Breakpoints.expanded
                  ? 56
                  : 52,
              onSelect: (index) {
                if (index == 0) {
                  Navigator.of(context).pushReplacementNamed(AppRoutes.signIn);
                }
              },
            ),
            const SizedBox(height: 22),
            NLStepIndicator(
              key: const ValueKey('nl-step-1'),
              step: 1,
              total: 2,
              label: context.tr(AppStrings.nlStep1Of2),
            ),
            const SizedBox(height: 18),
            const NLOfflineLine(),
            NLRegisterStep1(cubit: cubit),
            const SizedBox(height: 22),
            NLPrimaryButton(
              key: const ValueKey('nl-register-next'),
              label: context.tr(AppStrings.nlNext),
              arrow: true,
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
              label: '‹ ${context.tr(AppStrings.nlBackToAccount)}',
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
          const SizedBox(height: 20),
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
                        url: 'https://egyakin.com/policy',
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
          const SizedBox(height: 20),
          NLPrimaryButton(
            key: const ValueKey('nl-register-button'),
            label: context.tr(AppStrings.nlCreateAccountButton),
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
