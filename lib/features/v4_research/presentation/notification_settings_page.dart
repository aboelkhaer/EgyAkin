import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/app/services/phone_notifications.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';

import '../../../exports.dart';
import '../data/research_me_api.dart';

/// Opens the page, or null where this build has none (only with the v4
/// patient API).
VoidCallback? notificationSettingsOpener(BuildContext context) =>
    PatientApiSwitch.useV4 && sl.isRegistered<ResearchMeApi>()
    ? () => context.pageNavigator.push(
        MaterialPageRoute<void>(
          builder: (_) => NewLookTheme(
            child: NotificationSettingsPage(api: sl<ResearchMeApi>()),
          ),
        ),
      )
    : null;

/// Settings → Notifications (spec 5.9): one row per category with a Push
/// and an Email switch. Saves on toggle; a failed save puts the switch
/// back. When the phone itself blocks the app's notifications, a notice says
/// so first: these switches change nothing then.
class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({
    super.key,
    required this.api,
    this.phone = const PhoneNotifications(),
  });

  final ResearchMeApi api;
  final PhoneNotifications phone;

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage>
    with WidgetsBindingObserver {
  NotificationPreferences? _prefs;
  bool _failed = false;
  bool _offOnPhone = false;
  final Set<String> _saving = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_checkPhone());
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Back from the phone's settings.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_checkPhone());
  }

  Future<void> _checkPhone() async {
    final off = await widget.phone.areOff();
    if (mounted && off != _offOnPhone) setState(() => _offOnPhone = off);
  }

  Future<void> _turnOn() async {
    await widget.phone.turnOn();
    await _checkPhone();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final prefs = await widget.api.notificationPreferences();
      if (mounted) setState(() => _prefs = prefs);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _toggle(String category, String channel, bool value) async {
    final before = _prefs!;
    final id = '$category.$channel';
    setState(() {
      _prefs = before.withValue(category, channel, value);
      _saving.add(id);
    });
    final messenger = ScaffoldMessenger.of(context);
    final saved = context.tr('Saved');
    final failed = context.tr("Couldn't save. Try again.");
    var ok = true;
    try {
      await widget.api.setNotificationPreference(category, channel, value);
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    setState(() {
      _saving.remove(id);
      if (!ok) _prefs = _prefs!.withValue(category, channel, !value);
    });
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          key: ValueKey(ok ? 'notifications-saved' : 'notifications-failed'),
          content: Text(ok ? saved : failed),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return NLPageScaffold(
      title: context.tr('Notifications'),
      maxWidth: 640,
      child: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    if (_failed) {
      return Column(
        key: const ValueKey('notifications-failed-load'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLNotice(
            text: context.tr("Couldn't load. Try again."),
            kind: NLNoticeKind.warning,
            icon: Icons.warning_amber_rounded,
          ),
          const SizedBox(height: 12),
          NLSecondaryButton(
            key: const ValueKey('notifications-retry'),
            label: context.tr('Retry'),
            icon: Icons.refresh_rounded,
            onPressed: _load,
          ),
        ],
      );
    }
    final prefs = _prefs;
    if (prefs == null) {
      return const Padding(
        key: ValueKey('notifications-loading'),
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    Widget head(String label) => SizedBox(
      width: 64,
      child: Text(
        context.tr(label),
        textAlign: TextAlign.center,
        style: type.small.copyWith(color: c.muted, fontWeight: FontWeight.w600),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_offOnPhone) ...[
          NLNotice(
            key: const ValueKey('notifications-off-on-phone'),
            text: context.tr(
              'Notifications are off on this phone, so nothing reaches you '
              'here, whatever you choose below.',
            ),
            icon: Icons.notifications_off_outlined,
          ),
          const SizedBox(height: 12),
          NLSecondaryButton(
            key: const ValueKey('notifications-turn-on'),
            label: context.tr('Turn on notifications'),
            icon: Icons.notifications_active_outlined,
            onPressed: _turnOn,
          ),
          const SizedBox(height: 16),
        ],
        Text(
          context.tr('Choose what EgyAkin sends you.'),
          style: type.body.copyWith(color: c.muted),
        ),
        const SizedBox(height: 12),
        NLCard(
          key: const ValueKey('notifications-table'),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(child: SizedBox()),
                  head('Push'),
                  head('Email'),
                ],
              ),
              for (final (i, (key, label)) in notificationCategoriesFor(
                communityOnly: signedInIsCommunityOnly(),
              ).indexed)
                Container(
                  key: ValueKey('notifications-$key'),
                  constraints: const BoxConstraints(minHeight: 52),
                  decoration: BoxDecoration(
                    border: i == 0
                        ? null
                        : Border(top: BorderSide(color: c.hairline)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.tr(label),
                          style: type.body.copyWith(color: c.text),
                        ),
                      ),
                      for (final channel in kNotificationChannels)
                        SizedBox(
                          width: 64,
                          child: Center(
                            child: Semantics(
                              label:
                                  '${context.tr(label)} · '
                                  '${context.tr(channel == 'push' ? 'Push' : 'Email')}',
                              child: Switch.adaptive(
                                key: ValueKey('notifications-$key-$channel'),
                                value: prefs.isOn(key, channel),
                                onChanged: _saving.contains('$key.$channel')
                                    ? null
                                    : (v) => _toggle(key, channel, v),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
