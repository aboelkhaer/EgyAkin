import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../../exports.dart';

/// Desktop email verification: one new-look card in the middle of the page,
/// holding [child] with its title, the same form as on the phone.
class DesktopEmailVerification extends StatelessWidget {
  const DesktopEmailVerification({super.key, required this.child});

  /// Usually `NLEmailVerificationForm`.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.tokens.page,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.xxl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: NewLookTheme(
              child: NLCard(
                key: const ValueKey('email-verification-card'),
                padding: const EdgeInsets.all(32),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
