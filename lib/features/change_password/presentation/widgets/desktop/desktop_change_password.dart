import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/change_password/presentation/widgets/nl_change_password_form.dart';

import '../../../../../exports.dart';

/// Desktop change password: the page title and breadcrumb of the app shell,
/// and the phone form (same fields, rules and Save) in one new-look card.
class DesktopChangePassword extends StatelessWidget {
  const DesktopChangePassword({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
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
      child: NewLookTheme(
        child: NLCard(
          key: const ValueKey('change-password-card'),
          padding: const EdgeInsets.all(32),
          child: Builder(
            builder: (context) => NLChangePasswordForm(
              onChanged: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
      ),
    );
  }
}
