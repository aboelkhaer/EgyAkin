import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/change_password/presentation/cubit/change_password_state.dart';

import '../../../../../exports.dart';

/// Desktop change password: the page title and breadcrumb, and the phone
/// form (same fields, rules and Save) in one card.
class DesktopChangePassword extends StatelessWidget {
  const DesktopChangePassword({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final cubit = ChangePasswordCubit.get(context);
    final title = context.tr(AppStrings.changePassword);
    return AppPageBody(
      title: title,
      subtitle: Text(
        context.tr(AppStrings.accountSecurity),
        style: AppText.secondary.copyWith(color: t.muted),
      ),
      breadcrumbs: [
        AppBreadcrumb(
          context.tr(AppStrings.settingsAndMore),
          onTap: () => Navigator.of(context).maybePop(),
        ),
        AppBreadcrumb(title),
      ],
      maxWidth: ContentWidth.form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Form(
              key: cubit.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.tr(AppStrings.changePasswordFormHint),
                    style: AppText.secondary.copyWith(color: t.muted),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  CustomTextFormField(
                    key: const ValueKey('old-password'),
                    title: context.tr(AppStrings.oldPassword),
                    textInputType: TextInputType.visiblePassword,
                    obscureText: true,
                    enableSuggestions: false,
                    validator: (value) =>
                        AppValidators.passwordValidateForRegister(
                          value!,
                          context,
                        ),
                    onChanged: (value) => cubit.oldPassword = value,
                  ),
                  const SizedBox(height: AppSpace.md),
                  CustomTextFormField(
                    key: const ValueKey('new-password'),
                    title: context.tr(AppStrings.newPassword),
                    textInputType: TextInputType.visiblePassword,
                    textFormFieldController: cubit.newPasswordController,
                    obscureText: true,
                    enableSuggestions: false,
                    validator: (value) =>
                        AppValidators.passwordValidateForRegister(
                          value!,
                          context,
                        ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpace.md),
                    decoration: BoxDecoration(
                      color: t.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      border: Border.all(color: t.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr(
                            AppStrings.changePasswordRequirementsTitle,
                          ),
                          style: AppText.caption.copyWith(
                            color: t.inkSoft,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpace.sm),
                        TranslatablePasswordValidator(
                          controller: cubit.newPasswordController,
                          minLength: 6,
                          uppercaseCharCount: 1,
                          numericCharCount: 2,
                          specialCharCount: 1,
                          width: double.infinity,
                          onSuccess: () {},
                          onFail: () {},
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  BlocConsumer<ChangePasswordCubit, ChangePasswordState>(
                    listener: (context, state) {
                      state.maybeWhen(
                        orElse: () {},
                        loaded: (message) {
                          if (message.isNotEmpty) {
                            customSnackBar(context: context, message: message);
                            Navigator.of(context).maybePop();
                          }
                        },
                        error: (message) =>
                            customSnackBar(context: context, message: message),
                      );
                    },
                    builder: (context, state) => Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: AppButton(
                        key: const ValueKey('change-password-save'),
                        label: context.tr(AppStrings.save),
                        isLoading: state.maybeWhen(
                          loading: () => true,
                          orElse: () => false,
                        ),
                        onPressed: cubit.changePassword,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Text(
            context.tr(AppStrings.changePasswordSecurityTip),
            style: AppText.caption.copyWith(color: t.muted),
          ),
        ],
      ),
    );
  }
}
