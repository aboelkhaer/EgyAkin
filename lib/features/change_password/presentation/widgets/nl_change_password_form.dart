import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/authentication/presentation/widgets/new_look/nl_register_fields.dart';
import 'package:egy_akin/features/change_password/presentation/cubit/change_password_state.dart';

import '../../../../exports.dart';

/// Change password form in the new look, shared by the phone page and the
/// desktop card: current and new password, live rules, a tip and Save.
/// Same cubit, validators and request as before.
class NLChangePasswordForm extends StatefulWidget {
  const NLChangePasswordForm({super.key, required this.onChanged});

  /// Runs after the server accepted the change (the page closes itself).
  final VoidCallback onChanged;

  @override
  State<NLChangePasswordForm> createState() => _NLChangePasswordFormState();
}

class _NLChangePasswordFormState extends State<NLChangePasswordForm> {
  String? _error;

  @override
  Widget build(BuildContext context) {
    final cubit = ChangePasswordCubit.get(context);
    final c = context.nl;
    final type = context.nlType;
    return BlocConsumer<ChangePasswordCubit, ChangePasswordState>(
      listener: (context, state) {
        state.maybeWhen(
          orElse: () {},
          loaded: (message) {
            if (message.isNotEmpty) {
              customSnackBar(context: context, message: message);
              widget.onChanged();
            }
          },
          error: (message) => setState(() => _error = message),
        );
      },
      builder: (context, state) {
        final loading = state.maybeWhen(
          loading: () => true,
          orElse: () => false,
        );
        void submit() {
          if (loading) return;
          if (_error != null) setState(() => _error = null);
          cubit.changePassword();
        }

        return Form(
          key: cubit.formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.tr(AppStrings.nlChangePasswordHint),
                  style: type.body.copyWith(color: c.muted),
                ),
                const SizedBox(height: 20),
                NLTextField(
                  key: const ValueKey('old-password'),
                  label: context.tr(AppStrings.nlCurrentPassword),
                  required: true,
                  keyboardType: TextInputType.visiblePassword,
                  obscureText: true,
                  showObscureToggle: true,
                  enableSuggestions: false,
                  autofillHints: const [AutofillHints.password],
                  validator: (value) =>
                      AppValidators.passwordValidateForRegister(
                        value!,
                        context,
                      ),
                  onChanged: (value) =>
                      setState(() => cubit.oldPassword = value),
                ),
                const SizedBox(height: 16),
                NLTextField(
                  key: const ValueKey('new-password'),
                  label: context.tr(AppStrings.nlNewPassword),
                  required: true,
                  controller: cubit.newPasswordController,
                  keyboardType: TextInputType.visiblePassword,
                  obscureText: true,
                  showObscureToggle: true,
                  enableSuggestions: false,
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => submit(),
                  validator: (value) =>
                      AppValidators.passwordValidateForRegister(
                        value!,
                        context,
                      ),
                ),
                const SizedBox(height: 10),
                ListenableBuilder(
                  listenable: cubit.newPasswordController,
                  builder: (context, _) => NLPasswordRules(
                    rules: nlAccountPasswordRules(
                      context,
                      cubit.newPasswordController.text,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                NLNotice(
                  kind: NLNoticeKind.info,
                  icon: Icons.shield_outlined,
                  text: context.tr(AppStrings.nlPasswordTip),
                ),
                if (_error != null && _error!.isNotEmpty)
                  NLFieldMessage(
                    key: const ValueKey('change-password-error'),
                    text: _error!,
                    icon: Icons.warning_amber_rounded,
                  ),
                const SizedBox(height: 24),
                ListenableBuilder(
                  listenable: cubit.newPasswordController,
                  builder: (context, _) => NLPrimaryButton(
                    key: const ValueKey('change-password-save'),
                    label: context.tr(AppStrings.save),
                    loadingLabel: context.tr(AppStrings.nlSaving),
                    loading: loading,
                    missing: [
                      if (cubit.oldPassword.isEmpty)
                        context.tr(AppStrings.nlCurrentPassword),
                      if (cubit.newPasswordController.text.isEmpty)
                        context.tr(AppStrings.nlNewPassword),
                    ],
                    onPressed: submit,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
