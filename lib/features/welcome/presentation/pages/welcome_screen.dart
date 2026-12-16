import '../../../../exports.dart';
import '../../../onboarding/presentation/widgets/nl_onboarding_view.dart';

/// The welcome screen is now the last onboarding slide, so this route shows
/// the same slides. It still sets "welcomed" before going to sign-in or
/// register.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => const NLOnboardingView();
}
