import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../../exports.dart';

/// Reset password, step 1: the account email.
class FirstStep extends StatelessWidget {
  const FirstStep({super.key, this.onSubmit});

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
        initialValue: cubit.email.isEmpty ? null : cubit.email,
        keyboardType: TextInputType.emailAddress,
        ltr: true,
        autofocus: true,
        autofillHints: const [AutofillHints.email],
        onChanged: (value) {
          cubit.email = value;
        },
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => onSubmit?.call(),
        validator: (value) => AppValidators.emailValidator(value!),
      ),
    );
  }
}
