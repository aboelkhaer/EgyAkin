import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_syndicate_card_banner.dart';
import 'package:egy_akin/features/home/presentation/widgets/start/syndicate_card_sheet.dart';
import 'package:egy_akin/app/constants/website_links.dart';
import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/more/presentation/cubit/more_state.dart';
import 'package:egy_akin/features/web_tools/data/web_tool_models.dart';
import 'package:egy_akin/features/web_tools/presentation/site_tools_loader.dart';

import '../../../../../exports.dart';
import '../searchable_permissions_dialog.dart' show plainPermission;

/// Desktop Settings (the More page): the phone items in the same order,
/// grouped in cards over two columns. General and Privacy and security on
/// the left; Preferences, Support and the admin tools on the right.
class DesktopSettingsView extends StatelessWidget {
  const DesktopSettingsView({
    super.key,
    required this.moreCubit,
    required this.homeDataModel,
    required this.showEmailVerification,
    required this.showSyndicate,
    required this.onAnalytics,
    required this.onChangePassword,
    required this.onEmailVerification,
    required this.onBlockedUsers,
    required this.onPrivacyPolicy,
    required this.onContactUs,
    required this.onAboutUs,
    required this.onClearUpdateFlag,
    required this.onShowPermissions,
    required this.versionLabel,
    required this.onCalculators,
    this.onTemplates,
    this.onTool,
    this.onNotifications,
    this.onWhoCanMessage,
    this.onCommunityRules,
    this.onDeleteAccount,
    this.onWebsite,
  });

  /// Opens a page of egyakin.com by its path; null hides the group.
  final ValueChanged<String>? onWebsite;

  final VoidCallback? onCommunityRules;
  final VoidCallback? onDeleteAccount;

  /// Settings → who may write to me (v4); null hides it.
  final VoidCallback? onWhoCanMessage;

  /// Settings → Notifications (v4, spec 5.9); null hides it.
  final VoidCallback? onNotifications;

  /// Every calculator on v4, the GFR calculator before it.
  final VoidCallback onCalculators;

  /// The doctor's own medicine templates; null hides the row.
  final VoidCallback? onTemplates;

  /// Opens research, registries or medical review (v4); null hides them.
  final void Function(SiteTool tool)? onTool;

  final MoreCubit moreCubit;
  final HomeModelResponse homeDataModel;
  final bool showEmailVerification;
  final bool showSyndicate;
  final VoidCallback onAnalytics;
  final VoidCallback onChangePassword;
  final VoidCallback onEmailVerification;
  final VoidCallback onBlockedUsers;
  final VoidCallback onPrivacyPolicy;
  final VoidCallback onContactUs;
  final VoidCallback onAboutUs;
  final VoidCallback onClearUpdateFlag;
  final VoidCallback onShowPermissions;

  /// App version line, read once the page has loaded (as on the phone).
  final String Function() versionLabel;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocalizationBloc, LocalizationState>(
      buildWhen: (prev, next) =>
          prev is LocalizationLoaded && next is LocalizationLoaded
              ? prev.locale != next.locale
              : prev.runtimeType != next.runtimeType,
      builder: (context, _) => _buildSettings(context),
    );
  }

  Widget _buildSettings(BuildContext context) => onTool == null
      ? _settings(context, const [])
      : SiteToolsLoader(keys: SiteToolsLoader.moreKeys, builder: _settings);

  Widget _settings(BuildContext context, List<SiteTool> tools) {
    final t = context.tokens;

    final general = _Group(
      title: context.tr(AppStrings.general),
      rows: [
        SettingsRow(
          key: const ValueKey('more-calculators'),
          color: const Color(0xFFD2566A),
          icon: Icons.calculate_outlined,
          title: context.tr(
            onTool == null ? AppStrings.gfrCalculator : 'Calculators',
          ),
          subtitle: context.tr(AppStrings.clinicalTools),
          onTap: onCalculators,
        ),
        if (onTemplates case final open?)
          SettingsRow(
            key: const ValueKey('more-templates'),
            color: const Color(0xFFD2566A),
            icon: Icons.playlist_add_check_rounded,
            title: context.tr('My templates'),
            subtitle: context.tr('Medicine lists to use again'),
            onTap: open,
          ),
        for (final tool in tools)
          SettingsRow(
            key: ValueKey('more-tool-${tool.key}'),
            color: const Color(0xFFD2566A),
            icon: SiteToolsLoader.iconOf(tool.key),
            title: tool.titleFor(context.currentLocale?.languageCode),
            subtitle: tool.waitingText(context.tr),
            onTap: () => onTool?.call(tool),
          ),
        // Numbers of patients: not for a community account.
        if (!signedInIsCommunityOnly())
          SettingsRow(
          color: const Color(0xFFD2566A),
          icon: Icons.analytics_outlined,
          title: context.tr(AppStrings.analytics),
          subtitle: context.tr(AppStrings.insightsAndReports),
          onTap: onAnalytics,
        ),
      ],
    );

    final privacy = _Group(
      title: context.tr(AppStrings.privacySecurity),
      rows: [
        SettingsRow(
          color: const Color(0xFFD2566A),
          icon: Icons.lock_outline_rounded,
          title: context.tr(AppStrings.changePassword),
          subtitle: context.tr(AppStrings.accountSecurity),
          onTap: onChangePassword,
        ),
        if (showEmailVerification)
          SettingsRow(
            color: const Color(0xFFD23A4E),
            icon: Icons.mark_email_unread_outlined,
            title: context.tr(AppStrings.emailVerification),
            subtitle: context.tr(AppStrings.verifyYourEmail),
            onTap: onEmailVerification,
          ),
        if (showSyndicate) const _SyndicateRow(),
        if (onWhoCanMessage != null)
          SettingsRow(
            key: const ValueKey('settings-who-can-message'),
            color: const Color(0xFFD2566A),
            icon: Icons.mark_chat_unread_outlined,
            title: context.tr('Who can message me'),
            subtitle: context.tr('Choose who may start a chat with you'),
            onTap: onWhoCanMessage!,
          ),
        SettingsRow(
          color: const Color(0xFFD23A4E),
          icon: Icons.block_rounded,
          title: context.tr(AppStrings.blockedUsers),
          subtitle: context.tr(AppStrings.privacySecurity),
          onTap: onBlockedUsers,
        ),
        SettingsRow(
          color: const Color(0xFF6A6470),
          icon: Icons.privacy_tip_outlined,
          title: context.tr(AppStrings.privacyPolicy),
          subtitle: context.tr(AppStrings.legalInformation),
          onTap: onPrivacyPolicy,
        ),
        if (onCommunityRules != null)
          SettingsRow(
            key: const ValueKey('settings-community-rules'),
            color: const Color(0xFF6A6470),
            icon: Icons.gavel_rounded,
            title: context.tr(AppStrings.communityRules),
            subtitle: context.tr(AppStrings.communityRulesHint),
            onTap: onCommunityRules!,
          ),
        if (onDeleteAccount != null)
          SettingsRow(
            key: const ValueKey('settings-delete-account'),
            color: const Color(0xFFD23A4E),
            icon: Icons.delete_outline_rounded,
            title: context.tr(AppStrings.deleteAccount),
            subtitle: context.tr(AppStrings.deleteAccountRow),
            onTap: onDeleteAccount!,
          ),
      ],
    );

    final preferences = _Group(
      title: context.tr(AppStrings.preferences),
      rows: [
        _LanguageRow(moreCubit: moreCubit),
        const _ThemeRow(),
        if (onNotifications != null)
          SettingsRow(
            key: const ValueKey('settings-notifications'),
            color: const Color(0xFFD2566A),
            icon: Icons.notifications_none_rounded,
            title: context.tr('Notifications'),
            subtitle: context.tr('Choose what EgyAkin sends you.'),
            onTap: onNotifications,
          ),
      ],
    );

    final website = _Group(
      key: const ValueKey('settings-website'),
      title: context.tr(AppStrings.egyakinWebsite),
      rows: [
        for (final (path, icon, title, subtitle) in const [
          (
            WebsiteLinks.articles,
            Icons.menu_book_outlined,
            AppStrings.articlesAndNews,
            AppStrings.articlesAndNewsSubtitle,
          ),
          (
            WebsiteLinks.guides,
            Icons.local_library_outlined,
            AppStrings.kidneyGuides,
            AppStrings.kidneyGuidesSubtitle,
          ),
          (
            WebsiteLinks.learn,
            Icons.ondemand_video_outlined,
            AppStrings.videoLibrary,
            AppStrings.videoLibrarySubtitle,
          ),
          (
            WebsiteLinks.events,
            Icons.event_outlined,
            AppStrings.websiteEvents,
            AppStrings.websiteEventsSubtitle,
          ),
        ])
          SettingsRow(
            key: ValueKey('settings-website-$path'),
            color: const Color(0xFFD2566A),
            icon: icon,
            title: context.tr(title),
            subtitle: context.tr(subtitle),
            external: true,
            onTap: () => onWebsite?.call(path),
          ),
      ],
    );

    final support = _Group(
      title: context.tr(AppStrings.support),
      rows: [
        SettingsRow(
          color: const Color(0xFFD2566A),
          icon: Icons.mail_outline_rounded,
          title: context.tr(AppStrings.contactUs),
          subtitle: context.tr(AppStrings.getInTouch),
          onTap: onContactUs,
        ),
        SettingsRow(
          color: const Color(0xFFD2566A),
          icon: Icons.info_outline_rounded,
          title: context.tr(AppStrings.aboutUs),
          subtitle: context.tr(AppStrings.aboutEgyAkin),
          onTap: onAboutUs,
        ),
      ],
    );

    final admin = PermissionGuard(
      permission: AppPermissions.viewClearUpdateMessageButtonInMore,
      child: Padding(
        padding: const EdgeInsets.only(top: 20),
        child: _Group(
          key: const ValueKey('settings-admin'),
          title: context.tr(AppStrings.adminTools),
          rows: [
            SettingsRow(
              color: const Color(0xFFC96A12),
              icon: Icons.restart_alt_rounded,
              title: context.tr(AppStrings.clearUpdateMessageToShowItAgain),
              subtitle: context.tr(AppStrings.adminOnlyClearUpdateMessageFlag),
              onTap: onClearUpdateFlag,
            ),
            SettingsRow(
              color: const Color(0xFF6A6470),
              icon: Icons.admin_panel_settings_outlined,
              title: context.tr(AppStrings.showCurrentUserPermissions),
              onTap: onShowPermissions,
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      backgroundColor: t.page,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 28, 28, 40),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppPageHeader(
                  title: context.tr(AppStrings.settingsAndMore),
                  breadcrumbs: [
                    AppBreadcrumb(
                      context.tr(AppStrings.profile),
                      onTap: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                          return;
                        }
                        navigatorKey.currentState?.popUntil(
                          (route) =>
                              route.settings.name == AppRoutes.home ||
                              route.isFirst,
                        );
                      },
                    ),
                    AppBreadcrumb(context.tr(AppStrings.settingsAndMore)),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [general, const SizedBox(height: 20), privacy],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          preferences,
                          if (onWebsite != null) ...[
                            const SizedBox(height: 20),
                            website,
                          ],
                          const SizedBox(height: 20),
                          support,
                          admin,
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                BlocBuilder<MoreCubit, MoreState>(
                  bloc: moreCubit,
                  builder: (context, state) => state.maybeWhen(
                    orElse: () => const SizedBox.shrink(),
                    loaded: () {
                      return Column(
                        children: [
                          Text(
                            versionLabel(),
                            style: AppText.caption.copyWith(color: t.muted),
                          ),
                          if (homeDataModel.role == 'Admin')
                            SelectableText(
                              moreCubit.fcmToken,
                              style:
                                  const TextStyle(color: Colors.transparent),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({super.key, required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return AppSectionCard(
      title: title,
      child: Column(children: rows),
    );
  }
}

/// [color] as an icon on its own tint: in dark the deep ones are lifted, or
/// the icon and its square go into the card.
Color onDarkTint(Color color, {required bool dark}) {
  if (!dark) return color;
  final hsl = HSLColor.fromColor(color);
  return hsl.lightness >= 0.7 ? color : hsl.withLightness(0.7).toColor();
}

/// One settings row: a tinted icon chip, title and muted subtitle, and a
/// chevron or a custom trailing widget. Draws the divider above itself.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.color,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.external = false,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Opens a page outside the app.
  final bool external;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        hoverColor: t.rowHover,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: t.divider)),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: dark ? 0.30 : 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: onDarkTint(color, dark: dark),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: AppText.table.copyWith(
                        color: t.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.secondary.copyWith(color: t.muted),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.md),
              trailing ??
                  (onTap == null
                      ? const SizedBox.shrink()
                      : external
                          ? Icon(Icons.open_in_new_rounded,
                              size: 17, color: t.muted)
                          : Icon(Icons.chevron_right_rounded,
                              size: 20, color: t.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SyndicateRow extends StatelessWidget {
  const _SyndicateRow();

  @override
  Widget build(BuildContext context) {
    // Changes as soon as the card is sent.
    final isPending = isSyndicateCardPending(
      context.watch<HomeCubit>().homeDataModel,
    );
    return SettingsRow(
      color: isPending ? const Color(0xFFC96A12) : const Color(0xFFD2566A),
      icon: Icons.badge_outlined,
      title: isPending
          ? context.tr(AppStrings.waitingForApproval)
          : context.tr(AppStrings.syndicateCardVerification),
      subtitle: isPending
          ? context.tr(AppStrings.pendingReview)
          : context.tr(AppStrings.uploadSyndicateCard),
      onTap: () => showSyndicateCardSheet(from: context),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({required this.moreCubit});

  final MoreCubit moreCubit;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return BlocBuilder<LocalizationBloc, LocalizationState>(
      builder: (context, state) {
        final current =
            state is LocalizationLoaded ? state.locale.languageCode : 'en';
        return SettingsRow(
          key: const ValueKey('settings-language'),
          color: const Color(0xFFD2566A),
          icon: Icons.language_rounded,
          title: context.tr('language'),
          subtitle: context.tr(AppStrings.appLanguage),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                current == 'en' ? context.tr('english') : context.tr('arabic'),
                style: AppText.secondary.copyWith(color: t.muted),
              ),
              Icon(Icons.chevron_right_rounded, size: 20, color: t.muted),
            ],
          ),
          onTap: () => _showLanguageDialog(context, current),
        );
      },
    );
  }

  void _showLanguageDialog(BuildContext context, String current) {
    final localization = context.read<LocalizationBloc>();
    showAppDialog<void>(
      context: context,
      width: 400,
      builder: (dialogContext) {
        final t = dialogContext.tokens;
        Widget option(String code, String label) {
          final selected = code == current;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.sm),
            child: Material(
              color: selected ? t.primarySoft : Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.control),
                side: BorderSide(
                  color: selected ? t.primary : t.inputBorder,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: ValueKey('language-$code'),
                onTap: () {
                  Navigator.of(dialogContext).pop();
                  localization.add(ChangeLanguage(code));
                  moreCubit.changeLanguage(code);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: AppText.body.copyWith(
                            color: selected ? t.primaryText : t.ink,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                      if (selected)
                        Icon(Icons.check_rounded, size: 18, color: t.primary),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return AppDialog(
          title: dialogContext.tr('language'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              option('en', dialogContext.tr('english')),
              option('ar', dialogContext.tr('arabic')),
            ],
          ),
        );
      },
    );
  }
}

class _ThemeRow extends StatelessWidget {
  const _ThemeRow();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocalizationBloc, LocalizationState>(
      buildWhen: (prev, next) =>
          prev is LocalizationLoaded && next is LocalizationLoaded
              ? prev.locale != next.locale
              : prev.runtimeType != next.runtimeType,
      builder: (context, _) {
        return BlocBuilder<ThemeBloc, ThemeState>(
          builder: (context, state) {
            final dark = state is ThemeLoaded && state.isDarkMode;
            void toggle() => context.read<ThemeBloc>().add(ToggleTheme());
            return SettingsRow(
              key: const ValueKey('settings-theme'),
              color: const Color(0xFFD2566A),
              icon: dark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
              // One name with a switch: on is dark, off is light.
              title: context.tr('Dark Mode'),
              subtitle: context.tr(AppStrings.appearance),
              trailing: Switch(value: dark, onChanged: (_) => toggle()),
              onTap: toggle,
            );
          },
        );
      },
    );
  }
}

/// Desktop version of the searchable permissions dialog (admin only).
Future<void> showDesktopPermissionsDialog(
  BuildContext context, {
  required List<String> permissions,
}) {
  return showAppDialog<void>(
    context: context,
    width: 560,
    builder: (_) => _PermissionsDialog(permissions: permissions),
  );
}

class _PermissionsDialog extends StatefulWidget {
  const _PermissionsDialog({required this.permissions});

  final List<String> permissions;

  @override
  State<_PermissionsDialog> createState() => _PermissionsDialogState();
}

class _PermissionsDialogState extends State<_PermissionsDialog> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final filtered = _query.isEmpty
        ? widget.permissions
        : widget.permissions
            .where((p) => p.toLowerCase().contains(_query))
            .toList();
    return AppDialog(
      title: context.tr(AppStrings.currentUserPermissions),
      actions: [
        AppButton.secondary(
          label: context.tr(AppStrings.close),
          icon: Icons.close_rounded,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            autofocus: true,
            onChanged: (value) =>
                setState(() => _query = value.trim().toLowerCase()),
            decoration: InputDecoration(
              isDense: true,
              hintText: context.tr(AppStrings.searchPermissions),
              prefixIcon: const Icon(Icons.search_rounded, size: 18),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.control),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            '${widget.permissions.length} ${context.tr(AppStrings.permissionsTotal)}',
            style: AppText.caption.copyWith(color: t.muted),
          ),
          const SizedBox(height: AppSpace.sm),
          SizedBox(
            height: 360,
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      context.tr(AppStrings.noPermissionsMatchSearch),
                      style: AppText.secondary.copyWith(color: t.muted),
                    ),
                  )
                : ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) =>
                        Divider(height: 1, color: t.divider),
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: SelectableText(
                        plainPermission(filtered[index]),
                        style: AppText.secondary.copyWith(color: t.ink),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
