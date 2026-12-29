import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/change_password/presentation/widgets/desktop/desktop_change_password.dart';
import 'package:egy_akin/features/change_password/presentation/widgets/nl_change_password_form.dart';

import '../../../../exports.dart';

/// Change password in the new look: a plain page on phone and tablet, a
/// card in the app shell on desktop.
class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (context.isDesktopLayout) return const DesktopChangePassword();
    return NewLookTheme(
      child: Builder(
        builder: (context) => NLPageScaffold(
          title: context.tr(AppStrings.changePassword),
          child: HomeSurface(
            padding: const EdgeInsets.all(16),
            child: NLChangePasswordForm(
              onChanged: () => navigatorKey.currentState?.pop(),
            ),
          ),
        ),
      ),
    );
  }
}
