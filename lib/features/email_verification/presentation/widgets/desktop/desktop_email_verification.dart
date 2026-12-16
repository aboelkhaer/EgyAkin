import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../../exports.dart';

/// Desktop email verification (opened from Settings, Home, comments and
/// consultations, so no breadcrumb): the page title of the app shell and
/// one new-look card holding [child], the same form as on the phone.
class DesktopEmailVerification extends StatelessWidget {
  const DesktopEmailVerification({super.key, required this.child});

  /// Usually `NLEmailVerificationForm`.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppPageBody(
      title: context.tr(AppStrings.emailVerification),
      maxWidth: ContentWidth.form,
      child: NewLookTheme(
        child: NLCard(
          key: const ValueKey('email-verification-card'),
          padding: const EdgeInsets.all(32),
          child: child,
        ),
      ),
    );
  }
}
