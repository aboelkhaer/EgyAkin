import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/app/services/phone_notifications.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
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
    final prefs = _failed ? null : _prefs;
    final title = context.tr('Notifications');
    return NLPageScaffold(
      title: title,
      maxWidth: 640,
      phoneHeader: NLWineHeader(
        title: title,
        subtitle: prefs == null
            ? null
            : context.tr('Choose what EgyAkin sends you.'),
        backKey: const ValueKey('nl-page-back'),
        maxWidth: 720,
        below: prefs == null ? null : _ChannelSummary(prefs: prefs),
      ),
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
      return const NLSkeleton(
        key: ValueKey('notifications-loading'),
        kind: NLSkeletonKind.rows,
        padding: EdgeInsets.zero,
      );
    }
    final categories = notificationCategoriesFor(
      communityOnly: signedInIsCommunityOnly(),
    );
    final groups = [
      (
        'Reports and research',
        [
          for (final category in categories)
            if (_reportCategories.contains(category.$1)) category,
        ],
      ),
      (
        'People and activity',
        [
          for (final category in categories)
            if (!_reportCategories.contains(category.$1)) category,
        ],
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (context.isDesktopLayout) ...[
          NLWinePanel(
            borderRadius: BorderRadius.circular(22),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.tr('Choose what EgyAkin sends you.'),
                  style: type.label.copyWith(color: c.panelText),
                ),
                const SizedBox(height: 12),
                _ChannelSummary(prefs: prefs),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (_offOnPhone) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.warningFill,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: c.warning.withValues(alpha: .25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  key: const ValueKey('notifications-off-on-phone'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Tile(Icons.notifications_off_outlined, c.warning),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.tr(
                          'Notifications are off on this phone, so nothing reaches you '
                          'here, whatever you choose below.',
                        ),
                        style: type.small.copyWith(color: c.text),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                NLSecondaryButton(
                  key: const ValueKey('notifications-turn-on'),
                  label: context.tr('Turn on notifications'),
                  icon: Icons.notifications_active_outlined,
                  height: 46,
                  radius: 14,
                  fontSize: 15,
                  onPressed: _turnOn,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        Column(
          key: const ValueKey('notifications-table'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            for (final (name, rows) in groups)
              if (rows.isNotEmpty)
                HomeSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        color: c.field,
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          14,
                          10,
                          8,
                          10,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Semantics(
                                header: true,
                                child: Text(
                                  context.tr(name),
                                  style: type.label.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: c.muted,
                                  ),
                                ),
                              ),
                            ),
                            for (final channel in kNotificationChannels)
                              SizedBox(
                                width: _channelWidth,
                                child: Column(
                                  children: [
                                    Icon(
                                      _channelIcon(channel),
                                      size: 16,
                                      color: c.accent,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      context.tr(_channelLabel(channel)),
                                      textAlign: TextAlign.center,
                                      style: type.small.copyWith(
                                        fontSize: 10.5,
                                        height: 1.2,
                                        color: c.muted,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      for (final (i, (key, label)) in rows.indexed)
                        Container(
                          key: ValueKey('notifications-$key'),
                          constraints: const BoxConstraints(minHeight: 60),
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            12,
                            8,
                            8,
                            8,
                          ),
                          decoration: BoxDecoration(
                            border: i == 0
                                ? null
                                : Border(top: BorderSide(color: c.hairline)),
                          ),
                          child: Row(
                            children: [
                              _Tile.of(context, key),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  context.tr(label),
                                  style: type.label.copyWith(
                                    fontSize: 14.5,
                                    height: 1.3,
                                    color: c.text,
                                  ),
                                ),
                              ),
                              for (final channel in kNotificationChannels)
                                SizedBox(
                                  width: _channelWidth,
                                  child: Center(
                                    child: Semantics(
                                      label:
                                          '${context.tr(label)} · '
                                          '${context.tr(_channelLabel(channel))}',
                                      child: Switch.adaptive(
                                        key: ValueKey(
                                          'notifications-$key-$channel',
                                        ),
                                        value: prefs.isOn(key, channel),
                                        onChanged:
                                            _saving.contains('$key.$channel')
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
        ),
      ],
    );
  }
}

const _channelWidth = 62.0;

const _reportCategories = {
  'weekly_digest',
  'monthly_report',
  'data_queries',
  'study_updates',
};

String _channelLabel(String channel) => channel == 'push' ? 'Push' : 'Email';

IconData _channelIcon(String channel) =>
    channel == 'push' ? Icons.phone_iphone_rounded : Icons.mail_outline_rounded;

/// How many categories each channel has on.
class _ChannelSummary extends StatelessWidget {
  const _ChannelSummary({required this.prefs});

  final NotificationPreferences prefs;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final categories = notificationCategoriesFor(
      communityOnly: signedInIsCommunityOnly(),
    );
    return Row(
      spacing: 10,
      children: [
        for (final channel in kNotificationChannels)
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: nlWineGlass(radius: 16),
              child: Row(
                children: [
                  Icon(_channelIcon(channel), size: 20, color: c.panelAccent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.tr(_channelLabel(channel)),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: type.small.copyWith(
                        fontSize: 12.5,
                        height: 1.25,
                        fontWeight: FontWeight.w600,
                        color: c.panelMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${categories.where((e) => prefs.isOn(e.$1, channel)).length}'
                    '/${categories.length}',
                    textDirection: TextDirection.ltr,
                    style: type.label.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: c.panelText,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.icon, this.color);

  factory _Tile.of(BuildContext context, String category) {
    final c = context.nl;
    final (icon, color) = switch (category) {
      'weekly_digest' => (Icons.calendar_view_week_rounded, c.info),
      'monthly_report' => (Icons.insert_chart_outlined_rounded, c.info),
      'data_queries' => (Icons.fact_check_outlined, c.warning),
      'study_updates' => (Icons.science_outlined, c.success),
      'community' => (Icons.groups_outlined, c.accent),
      'chats' => (Icons.chat_bubble_outline_rounded, c.info),
      'consultations' => (Icons.medical_services_outlined, c.success),
      'achievements' => (Icons.emoji_events_outlined, c.warning),
      _ => (Icons.notifications_none_rounded, c.accent),
    };
    return _Tile(icon, color);
  }

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(
      color: color.withValues(alpha: context.nl.isDark ? .18 : .1),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, size: 19, color: color),
  );
}
