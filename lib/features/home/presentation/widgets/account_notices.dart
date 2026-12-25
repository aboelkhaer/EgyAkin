import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';

/// On Home of an account the EGYAKIN team limited: what is closed, and who
/// to ask.
class LimitedAccountNotice extends StatelessWidget {
  const LimitedAccountNotice({super.key, required this.onContact});

  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) => NewLookTheme(
    child: Builder(
      builder: (context) => Column(
        key: const ValueKey('limited-account-notice'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLNotice(
            kind: NLNoticeKind.warning,
            icon: Icons.lock_outline_rounded,
            text: context.tr(
              'Your account is limited now. You can open your patients, but you can’t add or change anything.',
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const ValueKey('limited-account-contact'),
              onPressed: onContact,
              icon: const Icon(Icons.support_agent_rounded, size: 18),
              label: Text(context.tr(AppStrings.contactUs)),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Home never loaded: what went wrong, and a way to try again. Nothing is
/// known about the numbers, so none are shown.
class HomeFailedNotice extends StatelessWidget {
  const HomeFailedNotice({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => NewLookTheme(
    child: Builder(
      builder: (context) => Column(
        key: const ValueKey('home-failed'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLNotice(
            kind: NLNoticeKind.warning,
            icon: Icons.sync_problem_rounded,
            text: [
              context.tr("Your numbers and patients didn't load."),
              if (message.trim().isNotEmpty) context.tr(message.trim()),
            ].join(' '),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const ValueKey('home-failed-retry'),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(context.tr(AppStrings.tryAgain)),
            ),
          ),
        ],
      ),
    ),
  );
}

/// On a community account's feed: the way to a doctor account, which
/// nothing else points to. Closing it is remembered on this device.
class FollowPatientsCard extends StatefulWidget {
  const FollowPatientsCard({super.key, required this.onSwitch});

  final VoidCallback onSwitch;

  static const _closedKey = 'follow_patients_card_closed';

  @override
  State<FollowPatientsCard> createState() => _FollowPatientsCardState();
}

class _FollowPatientsCardState extends State<FollowPatientsCard> {
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final closed = await sl<AppPreferences>().getString(
      FollowPatientsCard._closedKey,
    );
    if (mounted && closed != '1') setState(() => _shown = true);
  }

  void _close() {
    setState(() => _shown = false);
    unawaited(sl<AppPreferences>().setData(FollowPatientsCard._closedKey, '1'));
  }

  @override
  Widget build(BuildContext context) {
    if (!_shown) return const SizedBox.shrink();
    return NewLookTheme(
      child: Builder(
        builder: (context) {
          final c = context.nl;
          final type = context.nlType;
          return Padding(
            padding: context.isDesktopLayout
                ? const EdgeInsets.only(bottom: 16)
                : const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: NLCard(
              key: const ValueKey('follow-patients-card'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.medical_information_outlined,
                        size: 24,
                        color: c.accent,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.tr('Do you follow patients?'),
                          style: type.label.copyWith(color: c.text),
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('follow-patients-close'),
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).closeButtonTooltip,
                        onPressed: _close,
                        icon: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: c.muted,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    context.tr(
                      'Your account is for the community only. Doctors switch it in Edit Profile and send their syndicate card.',
                    ),
                    style: type.small.copyWith(color: c.muted),
                  ),
                  const SizedBox(height: 4),
                  TextButton.icon(
                    key: const ValueKey('follow-patients-switch'),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: widget.onSwitch,
                    icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                    label: Text(context.tr('Switch my account')),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
