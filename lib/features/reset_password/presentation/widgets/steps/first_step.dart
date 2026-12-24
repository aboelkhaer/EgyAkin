import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../../exports.dart';

/// Reset password, step 1: the account email.
class FirstStep extends StatelessWidget {
  const FirstStep({super.key, this.onSubmit, this.onEdited});

  /// The email changed: the button under the step may turn on or off.
  final VoidCallback? onEdited;

  /// Keyboard "done".
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    final cubit = ResetPasswordCubit.get(context);
    return Form(
      key: cubit.firstStepFormKey,
      child: NLTextField(
        key: const ValueKey('nl-reset-email'),
        label: context.tr(AppStrings.email),
        required: true,
        initialValue: cubit.email.isEmpty ? null : cubit.email,
        keyboardType: TextInputType.emailAddress,
        ltr: true,
        autofocus: true,
        autofillHints: const [AutofillHints.email],
        onChanged: (value) {
          cubit.email = value;
          onEdited?.call();
        },
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => onSubmit?.call(),
        validator: (value) => AppValidators.emailValidator(value!),
      ),
    );
  }
}
