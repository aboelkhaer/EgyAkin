import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/authentication/presentation/widgets/new_look/nl_register_fields.dart';

import '../../../../../exports.dart';

/// Reset password, step 3: the new password with its live rules.
class ThirdStep extends StatelessWidget {
  const ThirdStep({super.key, this.onSubmit});

  /// Keyboard "done".
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    final cubit = ResetPasswordCubit.get(context);
    return Form(
      key: cubit.thirdStepFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          NLTextField(
            key: const ValueKey('nl-reset-new-password'),
            label: context.tr(AppStrings.nlNewPassword),
            required: true,
            controller: cubit.newPasswordController,
            keyboardType: TextInputType.visiblePassword,
            obscureText: true,
            showObscureToggle: true,
            enableSuggestions: false,
            autofocus: true,
            autofillHints: const [AutofillHints.newPassword],
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => onSubmit?.call(),
            validator: (value) =>
                AppValidators.passwordValidateForRegister(value!, context),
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
        ],
      ),
    );
  }
}
