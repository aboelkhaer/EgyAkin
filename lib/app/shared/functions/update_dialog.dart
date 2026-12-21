import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';

import '../../../exports.dart';

bool _isUpdateDialogOpen = false;

void showUpdateDialog({
  required BuildContext context,
  required VoidCallback onDismissed,
}) {
  if (_isUpdateDialogOpen) return;
  _isUpdateDialogOpen = true;

  final themeState = context.read<ThemeBloc>().state;
  final isDark = themeState is ThemeLoaded && themeState.isDarkMode;

  showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.tr(AppStrings.dismiss),
    barrierColor: Colors.black.withOpacity(0.55),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (context, animation, secondaryAnimation) {
      return _WhatsNewDialog(isDark: isDark);
    },
    transitionBuilder: nlDialogTransition,
  ).then((_) {
    _isUpdateDialogOpen = false;
    onDismissed();
  });
}

class _WhatsNewDialog extends StatelessWidget {
  final bool isDark;

  const _WhatsNewDialog({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return NewLookTheme(
      isDark: isDark,
      child: Builder(builder: _build),
    );
  }

  Widget _build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.86;

    // The v4 release is told only where its screens are on.
    final v4 = PatientApiSwitch.useV4;
    final features = v4 ? _v4Features(context) : <_WhatsNewFeature>[
      _WhatsNewFeature(
        icon: Icons.chat_bubble_rounded,
        title: context.tr(AppStrings.updateFeatureChatTitle),
        body: context.tr(AppStrings.updateFeatureChatBody),
      ),
      _WhatsNewFeature(
        icon: Icons.medical_information_rounded,
        title: context.tr(AppStrings.updateFeatureCaseGroupChatTitle),
        body: context.tr(AppStrings.updateFeatureCaseGroupChatBody),
      ),
      _WhatsNewFeature(
        icon: Icons.groups_rounded,
        title: context.tr(AppStrings.updateFeatureSocialGroupChatTitle),
        body: context.tr(AppStrings.updateFeatureSocialGroupChatBody),
      ),
      _WhatsNewFeature(
        icon: Icons.notifications_active_rounded,
        title: context.tr(AppStrings.updateFeatureNotificationsTitle),
        body: context.tr(AppStrings.updateFeatureNotificationsBody),
      ),
      _WhatsNewFeature(
        icon: Icons.ios_share_rounded,
        title: context.tr(AppStrings.updateFeatureSharePostsTitle),
        body: context.tr(AppStrings.updateFeatureSharePostsBody),
      ),
      _WhatsNewFeature(
        icon: Icons.auto_awesome_rounded,
        title: context.tr(AppStrings.updateFeatureDesignTitle),
        body: context.tr(AppStrings.updateFeatureDesignBody),
      ),
      _WhatsNewFeature(
        icon: Icons.bug_report_outlined,
        title: context.tr(AppStrings.updateFeatureBugFixesTitle),
        body: context.tr(AppStrings.updateFeatureBugFixesBody),
      ),
    ];

    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 440, maxHeight: maxHeight),
              child: DecoratedBox(
                key: const ValueKey('whats-new-dialog'),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius:
                      BorderRadius.circular(NewLookMetrics.cardRadius),
                  border: Border.all(color: c.hairline),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 40,
                      offset: Offset(0, 16),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius:
                      BorderRadius.circular(NewLookMetrics.cardRadius),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      NLGridPanel(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              context.tr(AppStrings.newRelease).toUpperCase(),
                              style: type.mono.copyWith(
                                color: c.panelAccent,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              context.tr(
                                v4
                                    ? 'A new patient file'
                                    : AppStrings.appFullyRedesignedTitle,
                              ),
                              style: type.heading2.copyWith(
                                color: c.panelText,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              context.tr(
                                v4
                                    ? 'One place for the case: the data, labs over time, medicines and the report.'
                                    : AppStrings.appFullyRedesignedSubtitle,
                              ),
                              style: type.small.copyWith(
                                color: c.panelMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 18, 24, 4),
                        child: Text(
                          context.tr(AppStrings.whatsNew),
                          style: type.label.copyWith(color: c.text),
                        ),
                      ),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < features.length; i++) ...[
                                if (i > 0)
                                  Divider(height: 25, color: c.hairline),
                                _WhatsNewRow(feature: features[i]),
                              ],
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                        child: NLPrimaryButton(
                          key: const ValueKey('whats-new-done'),
                          label: context.tr(AppStrings.gotItExploreTheApp),
                          height: 50,
                          arrow: false,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

List<_WhatsNewFeature> _v4Features(BuildContext context) => [
  _WhatsNewFeature(
    icon: Icons.folder_shared_outlined,
    title: context.tr('Patient file'),
    body: context.tr(
      'The overview shows what matters now and what is still missing.',
    ),
  ),
  _WhatsNewFeature(
    icon: Icons.show_chart_rounded,
    title: context.tr('Labs & trends'),
    body: context.tr(
      'Every reading with its date, on a chart and in one table.',
    ),
  ),
  _WhatsNewFeature(
    icon: Icons.medication_outlined,
    title: context.tr('Medications'),
    body: context.tr(
      'Medicines with their dose and dates, and ready templates.',
    ),
  ),
  _WhatsNewFeature(
    icon: Icons.account_tree_outlined,
    title: context.tr('My registries'),
    body: context.tr(
      'CKD, dialysis, transplant and more, each with its own questions.',
    ),
  ),
  _WhatsNewFeature(
    icon: Icons.science_outlined,
    title: context.tr('My research'),
    body: context.tr('Your studies, their patients and what they still need.'),
  ),
  _WhatsNewFeature(
    icon: Icons.description_outlined,
    title: context.tr('Patient report'),
    body: context.tr('See the report before you share it.'),
  ),
];

class _WhatsNewFeature {
  final IconData icon;
  final String title;
  final String body;

  const _WhatsNewFeature({
    required this.icon,
    required this.title,
    required this.body,
  });
}

class _WhatsNewRow extends StatelessWidget {
  final _WhatsNewFeature feature;

  const _WhatsNewRow({required this.feature});

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: c.segmentTrack,
            borderRadius: BorderRadius.circular(NewLookMetrics.radius),
          ),
          child: Icon(feature.icon, size: 19, color: c.accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(feature.title, style: type.label.copyWith(color: c.text)),
              const SizedBox(height: 2),
              Text(feature.body, style: type.small.copyWith(color: c.muted)),
            ],
          ),
        ),
      ],
    );
  }
}
