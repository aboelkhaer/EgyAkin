import 'package:egy_akin/app/shared/functions/blocked_dialog.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_email_verification_banner.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_syndicate_card_banner.dart';
import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';
import 'package:egy_akin/features/home/presentation/widgets/start/syndicate_card_sheet.dart';

import '../../../exports.dart';

/// A page the account may not open: why, and the one button that helps.
/// "Try again" is for a page that only did not load.
class NoAccessView extends StatelessWidget {
  const NoAccessView({
    super.key,
    required this.title,
    this.text,
    this.icon = Icons.lock_outline_rounded,
    required this.button,
    required this.buttonIcon,
    required this.onPressed,
  });

  /// Why this account can't open patient pages, or null when nothing of the
  /// account keeps them closed. [needsCard] says what the card is for.
  static NoAccessView? ofAccount(
    BuildContext context, {
    String needsCard = 'Verify your syndicate card to use this.',
  }) {
    if (!sl.isRegistered<HomeCubit>()) return null;
    return ofHome(
      context,
      home: resolveHomeCubit(),
      needsCard: needsCard,
    );
  }

  /// [ofAccount] of a given [home].
  static NoAccessView? ofHome(
    BuildContext context, {
    required HomeCubit home,
    String needsCard = 'Verify your syndicate card to use this.',
  }) {
    final doctor = home.currentDoctorModel;
    final data = home.homeDataModel;
    if (data.isUserBlocked == true) {
      return NoAccessView(
        title: context.tr(AppStrings.nlAccountBlockedTitle),
        text: context.tr(AppStrings.nlAccountBlockedBody),
        icon: Icons.block_rounded,
        button: context.tr(AppStrings.nlContactSupport),
        buttonIcon: Icons.mail_outline_rounded,
        onPressed: () => unawaited(openSupportEmail(context)),
      );
    }
    if (home.hideClinicalTabs) return doctorsOnly(context, home: home);
    // Until Home has loaded once nothing is known of the account.
    final card = data.isSyndicateCardRequired;
    if (card == null || !isResearchMember(data, doctor: doctor)) return null;
    if (!isDoctorEmailVerified(doctor: doctor, homeData: data)) {
      return NoAccessView(
        title: context.tr('Verify your e-mail to use this.'),
        icon: Icons.mark_email_unread_outlined,
        button: context.tr('Verify e-mail'),
        buttonIcon: Icons.mark_email_read_outlined,
        onPressed: () => navigatorKey.currentState?.pushNamed(
          AppRoutes.emailVerification,
          arguments: AppRoutesArgs.emailVerificationRouteArgs(
            currentDoctorModel: doctor,
          ),
        ),
      );
    }
    if (isVerifiedUser(card)) return null;
    final waiting = isSyndicateCardPending(data);
    return NoAccessView(
      title: context.tr(needsCard),
      text: waiting
          ? context.tr(
              'We are checking your card. It takes up to two days.',
            )
          : null,
      icon: Icons.badge_outlined,
      button: context.tr(waiting ? 'See the card' : 'Upload syndicate card'),
      buttonIcon: waiting ? Icons.badge_outlined : Icons.upload_rounded,
      onPressed: () => unawaited(showSyndicateCardSheet(from: context)),
    );
  }

  /// A page of patients or studies, asked for by a community account.
  static NoAccessView doctorsOnly(BuildContext context, {HomeCubit? home}) {
    final cubit =
        home ?? (sl.isRegistered<HomeCubit>() ? resolveHomeCubit() : null);
    return NoAccessView(
      title: context.tr('This page is for doctors with an approved card.'),
      button: context.tr('Go to Community'),
      buttonIcon: Icons.groups_outlined,
      onPressed: () {
        final navigator = navigatorKey.currentState;
        if (cubit == null || !cubit.hideClinicalTabs) {
          navigator?.maybePop();
          return;
        }
        HomeActions.goToCommunity(cubit);
      },
    );
  }

  /// The server refused a patient's file. [wasOpen] says the doctor had it
  /// on screen: the access ended meanwhile.
  static NoAccessView patient(
    BuildContext context, {
    bool gone = false,
    bool wasOpen = false,
  }) {
    if (!gone) {
      final account = ofAccount(context);
      if (account != null) return account;
    }
    return NoAccessView(
      title: context.tr(
        gone
            ? "This file was deleted or doesn't exist."
            : wasOpen
            ? 'You no longer have access to this case.'
            : "You don't have access to this file.",
      ),
      text: gone
          ? null
          : context.tr("Only the case's doctor and the colleagues they add can open it."),
      icon: gone ? Icons.folder_off_outlined : Icons.lock_outline_rounded,
      button: context.tr(
        wasOpen && !gone ? 'Back to Consultations' : 'Back to my patients',
      ),
      buttonIcon: wasOpen && !gone
          ? Icons.forum_outlined
          : Icons.people_outline_rounded,
      onPressed: () {
        if (!sl.isRegistered<HomeCubit>()) {
          navigatorKey.currentState?.maybePop();
          return;
        }
        final home = resolveHomeCubit();
        if (wasOpen && !gone) {
          HomeActions.goHome();
          HomeActions.openReceivedConsultations(
            homeDataModel: home.homeDataModel,
            currentDoctorModel: home.currentDoctorModel,
          );
        } else {
          HomeActions.goToPatients(home);
        }
      },
    );
  }

  final String title;
  final String? text;
  final IconData icon;
  final String button;
  final IconData buttonIcon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => NewLookTheme(
    child: Builder(
      builder: (context) {
        final c = context.nl;
        final type = context.nlType;
        return Center(
          key: const ValueKey('no-access'),
          heightFactor: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 40, color: c.accent),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: type.label.copyWith(fontSize: 17, color: c.text),
                  ),
                  if (text != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      text!,
                      textAlign: TextAlign.center,
                      style: type.small.copyWith(color: c.muted),
                    ),
                  ],
                  const SizedBox(height: 16),
                  NLPrimaryButton(
                    key: const ValueKey('no-access-button'),
                    label: button,
                    icon: buttonIcon,
                    arrow: false,
                    expand: false,
                    height: 46,
                    fontSize: 15,
                    onPressed: onPressed,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
