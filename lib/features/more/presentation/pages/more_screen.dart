import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_syndicate_card_banner.dart';
import 'package:egy_akin/features/home/presentation/widgets/start/syndicate_card_sheet.dart';
import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/features/agreements/agreements.dart';
import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';
import 'dart:convert';

import 'package:egy_akin/app/constants/website_links.dart';
import 'package:egy_akin/app/shared/widgets/admin_only_badge.dart';
import 'package:egy_akin/app/utilities/open_website.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/more/presentation/cubit/more_state.dart';
import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../app/shared/functions/app_update_message_utils.dart';
import '../../../../exports.dart';
import '../../../chat/data/api/chat_v4_api.dart';
import '../../../chat/presentation/pages/who_can_message_page.dart';
import '../../../v4_medications/data/medications_api.dart';
import '../../../v4_medications/data/templates_api.dart';
import '../../../v4_medications/presentation/my_templates_page.dart';
import '../../../v4_patient_api/patient_api_switch.dart';
import '../../../v4_research/presentation/notification_settings_page.dart';
import '../../../v4_home/home_v4_navigation.dart';
import '../../../web_tools/data/web_tool_models.dart';
import '../../../web_tools/presentation/site_tools_loader.dart';
import '../widgets/desktop/desktop_settings_view.dart';
import '../widgets/searchable_permissions_dialog.dart';

class MoreScreen extends StatefulWidget {
  final DoctorModel currentDoctorModel;
  final bool accountVerification;
  final HomeModelResponse homeDataModel;

  const MoreScreen({
    super.key,
    required this.currentDoctorModel,
    required this.accountVerification,
    required this.homeDataModel,
  });

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  @override
  void initState() {
    super.initState();
    context.read<MoreCubit>().getFcmTokenTest();
  }

  bool get _showEmailVerification => widget.homeDataModel.verified != true;

  bool get _showSyndicate =>
      !isVerifiedUser(widget.homeDataModel.isSyndicateCardRequired) &&
      widget.homeDataModel.verified == true &&
      widget.homeDataModel.userType != 'normal';

  String _versionLabel(BuildContext context) {
    final home = context.read<HomeCubit>();
    return 'v${home.currentUserVersion} (${home.currentUserBuildNumber}-${ApiEndPoint.versioning}) ${ApiEndPoint.baseUrl == 'https://test.egyakin.com' ? 'T' : 'P'}';
  }

  void _openCalculators() => HomeActions.openCalculators(
    homeCubit: context.read<HomeCubit>(),
    currentDoctorModel: widget.currentDoctorModel,
    homeDataModel: widget.homeDataModel,
  );

  /// Research, registries and medical review, for those they are open to.
  void _openTool(SiteTool tool) => unawaited(
    HomeV4Navigation(
      homeCubit: context.read<HomeCubit>(),
      doctor: widget.currentDoctorModel,
      homeData: widget.homeDataModel,
    ).openTool(
      context,
      tool: tool.key,
      title: tool.titleFor(context.currentLocale?.languageCode),
    ),
  );

  /// The doctor's own medicine templates: only with the v4 patient API.
  VoidCallback? get _templates =>
      PatientApiSwitch.useV4 &&
          !signedInIsCommunityOnly() &&
          sl.isRegistered<TemplatesApi>()
      ? () => unawaited(
          openMyTemplates(
            navigatorKey.currentContext ?? context,
            api: sl<TemplatesApi>(),
            medicationsApi: sl<MedicationsApi>(),
          ),
        )
      : null;

  /// Only with the v4 patient API.
  VoidCallback? _whoCanMessage(BuildContext context) =>
      PatientApiSwitch.useV4 && sl.isRegistered<ChatV4Api>()
      ? () => WhoCanMessagePage.open(context)
      : null;

  /// Settings → Notifications (spec 5.9).
  VoidCallback? _notifications(BuildContext context) =>
      notificationSettingsOpener(context);

  void _openAnalytics(BuildContext context, bool isDark) =>
      HomeActions.openAnalytics(
        context: context,
        currentDoctorModel: widget.currentDoctorModel,
        isDark: isDark,
      );

  /// A page of egyakin.com, in the app's language, without leaving the app.
  void _openWebsite(String path) {
    openWebsite(WebsiteLinks.url(
      path,
      languageCode: context.currentLocale?.languageCode,
    ));
  }

  void _openEmailVerification() {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.emailVerification,
      arguments: AppRoutesArgs.emailVerificationRouteArgs(
        currentDoctorModel: widget.currentDoctorModel,
      ),
    );
  }

  void _openCommunityRules(BuildContext context) =>
      unawaited(Agreements.show(context, Agreement.communityRules));

  void _openDeleteAccount() =>
      navigatorKey.currentState?.pushNamed(AppRoutes.deleteAccount);

  void _openPrivacyPolicy(BuildContext context) {
    launchURL(
      url: WebsiteLinks.url(
        WebsiteLinks.policy,
        languageCode: context.currentLocale?.languageCode,
      ),
      onError: (error) {
        showErrorDialog(context, error);
      },
    );
  }

  Future<void> _clearUpdateFlag(BuildContext context) async {
    try {
      await AppUpdateMessageUtils.clearDismissedFlag(sl<AppPreferences>());
      if (context.mounted) {
        customSnackBar(
          context: context,
          message: context.tr(AppStrings.updateMessageFlagClearedSuccessfully),
        );
      }
    } catch (e) {
      debugPrint('clear update flag failed: $e');
      if (context.mounted) {
        customSnackBar(
          context: context,
          message:
              context.tr(AppStrings.failedToClearUpdateMessageFlag),
        );
      }
    }
  }

  Future<void> _showPermissions(BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final permissions = prefs.getString(AppLocalStrings.permissions);

      if (permissions != null) {
        final decoded = jsonDecode(permissions);
        final List<dynamic> permissionsList = decoded is List<dynamic>
            ? decoded
            : (decoded is List
                ? List<dynamic>.from(decoded)
                : <dynamic>[decoded.toString()]);
        final permissionStrings =
            permissionsList.map((e) => e.toString()).toList();
        if (!context.mounted) return;
        await showSearchablePermissionsDialog(
          context,
          permissions: permissionStrings,
        );
      }
    } catch (e) {
      debugPrint('show permissions failed: $e');
      if (context.mounted) {
        customSnackBar(
          context: context,
          message:
              context.tr('Failed to show current user permissions'),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = MoreCubit.get(context);
    if (context.isDesktopLayout) {
      return DesktopSettingsView(
        moreCubit: cubit,
        homeDataModel: widget.homeDataModel,
        showEmailVerification: _showEmailVerification,
        showSyndicate: _showSyndicate,
        onCalculators: _openCalculators,
        onTemplates: _templates,
        onTool: PatientApiSwitch.useV4 ? _openTool : null,
        onNotifications: _notifications(context),
        onWhoCanMessage: _whoCanMessage(context),
        onAnalytics: () => _openAnalytics(
          context,
          Theme.of(context).brightness == Brightness.dark,
        ),
        onChangePassword: () =>
            navigatorKey.currentState?.pushNamed(AppRoutes.changePassword),
        onEmailVerification: _openEmailVerification,
        onBlockedUsers: () =>
            navigatorKey.currentState?.pushNamed(AppRoutes.blockedUsers),
        onPrivacyPolicy: () => _openPrivacyPolicy(context),
        onWebsite: _openWebsite,
        onCommunityRules: () => _openCommunityRules(context),
        onDeleteAccount: _openDeleteAccount,
        onContactUs: () =>
            navigatorKey.currentState?.pushNamed(AppRoutes.contactUs),
        onAboutUs: () => navigatorKey.currentState?.pushNamed(AppRoutes.aboutUs),
        onClearUpdateFlag: () => _clearUpdateFlag(context),
        onShowPermissions: () => _showPermissions(context),
        versionLabel: () => _versionLabel(context),
      );
    }

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final scaffold = HomeDashboardColors.scaffold(isDark);
        final primary = HomeDashboardColors.primary(isDark);
        final titleColor = HomeDashboardColors.title(isDark);
        final muted = HomeDashboardColors.subtitle(isDark);

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: isDark
              ? SystemUiOverlayStyle.light
                  .copyWith(statusBarColor: Colors.transparent)
              : SystemUiOverlayStyle.dark
                  .copyWith(statusBarColor: Colors.transparent),
          child: Scaffold(
            backgroundColor: scaffold,
            body: Column(
              children: [
                _MoreHeader(
                  isDark: isDark,
                  scaffold: scaffold,
                  primary: primary,
                  titleColor: titleColor,
                  muted: muted,
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 100.h),
                    children: [
                      _SectionLabel(
                        isDark: isDark,
                        title: context.tr(AppStrings.general).toUpperCase(),
                      ),
                      SizedBox(height: 6.h),
                      _SettingsGroup(
                        isDark: isDark,
                        children: [
                          _MoreTile(
                            isDark: isDark,
                            iconBg: const Color(0xFFD2566A),
                            icon: Icons.calculate_outlined,
                            key: const ValueKey('more-calculators'),
                            title: context.tr(
                              PatientApiSwitch.useV4
                                  ? 'Calculators'
                                  : AppStrings.gfrCalculator,
                            ),
                            subtitle: context.tr(AppStrings.clinicalTools),
                            onTap: _openCalculators,
                          ),
                          if (_templates case final open?) ...[
                            _MoreDivider(isDark: isDark),
                            _MoreTile(
                              key: const ValueKey('more-templates'),
                              isDark: isDark,
                              iconBg: const Color(0xFFD2566A),
                              icon: Icons.playlist_add_check_rounded,
                              title: context.tr('My templates'),
                              subtitle: context.tr(
                                'Medicine lists to use again',
                              ),
                              onTap: open,
                            ),
                          ],
                          if (PatientApiSwitch.useV4)
                            SiteToolsLoader(
                              keys: SiteToolsLoader.moreKeys,
                              builder: (context, tools) => Column(
                                children: [
                                  for (final tool in tools) ...[
                                    _MoreDivider(isDark: isDark),
                                    _MoreTile(
                                      key: ValueKey('more-tool-${tool.key}'),
                                      isDark: isDark,
                                      iconBg: const Color(0xFFD2566A),
                                      icon: SiteToolsLoader.iconOf(tool.key),
                                      title: tool.titleFor(
                                        context.currentLocale?.languageCode,
                                      ),
                                      subtitle: tool.waitingText(context.tr),
                                      onTap: () => _openTool(tool),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          // Numbers of patients: not for a community account.
                          if (!signedInIsCommunityOnly()) ...[
                            _MoreDivider(isDark: isDark),
                            _MoreTile(
                              isDark: isDark,
                              iconBg: const Color(0xFFD2566A),
                              icon: Icons.analytics_outlined,
                              title: context.tr(AppStrings.analytics),
                              subtitle:
                                  context.tr(AppStrings.insightsAndReports),
                              onTap: () => _openAnalytics(context, isDark),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 12.h),
                      _SectionLabel(
                        isDark: isDark,
                        title: context
                            .tr(AppStrings.egyakinWebsite)
                            .toUpperCase(),
                      ),
                      SizedBox(height: 6.h),
                      _SettingsGroup(
                        isDark: isDark,
                        children: [
                          _MoreTile(
                            isDark: isDark,
                            iconBg: const Color(0xFF41131F),
                            icon: Icons.menu_book_outlined,
                            title: context.tr(AppStrings.articlesAndNews),
                            subtitle:
                                context.tr(AppStrings.articlesAndNewsSubtitle),
                            onTap: () => _openWebsite(WebsiteLinks.articles),
                          ),
                          _MoreDivider(isDark: isDark),
                          _MoreTile(
                            isDark: isDark,
                            iconBg: const Color(0xFFD2566A),
                            icon: Icons.local_library_outlined,
                            title: context.tr(AppStrings.kidneyGuides),
                            subtitle:
                                context.tr(AppStrings.kidneyGuidesSubtitle),
                            onTap: () => _openWebsite(WebsiteLinks.guides),
                          ),
                          _MoreDivider(isDark: isDark),
                          _MoreTile(
                            isDark: isDark,
                            iconBg: const Color(0xFFD2566A),
                            icon: Icons.ondemand_video_outlined,
                            title: context.tr(AppStrings.videoLibrary),
                            subtitle:
                                context.tr(AppStrings.videoLibrarySubtitle),
                            onTap: () => _openWebsite(WebsiteLinks.learn),
                          ),
                          _MoreDivider(isDark: isDark),
                          _MoreTile(
                            isDark: isDark,
                            iconBg: const Color(0xFFD2566A),
                            icon: Icons.event_outlined,
                            title: context.tr(AppStrings.websiteEvents),
                            subtitle:
                                context.tr(AppStrings.websiteEventsSubtitle),
                            onTap: () => _openWebsite(WebsiteLinks.events),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      _SectionLabel(
                        isDark: isDark,
                        title: context
                            .tr(AppStrings.privacySecurity)
                            .toUpperCase(),
                      ),
                      SizedBox(height: 6.h),
                      _SettingsGroup(
                        isDark: isDark,
                        children: [
                          _MoreTile(
                            isDark: isDark,
                            iconBg: const Color(0xFFD2566A),
                            icon: Icons.lock_outline_rounded,
                            title: context.tr(AppStrings.changePassword),
                            subtitle: context.tr(AppStrings.accountSecurity),
                            onTap: () {
                              navigatorKey.currentState
                                  ?.pushNamed(AppRoutes.changePassword);
                            },
                          ),
                          if (_showEmailVerification) ...[
                            _MoreDivider(isDark: isDark),
                            _MoreTile(
                              isDark: isDark,
                              iconBg: const Color(0xFFD23A4E),
                              icon: Icons.mark_email_unread_outlined,
                              title: context.tr(AppStrings.emailVerification),
                              subtitle: context.tr(AppStrings.verifyYourEmail),
                              onTap: _openEmailVerification,
                            ),
                          ],
                          if (_showSyndicate) ...[
                            _MoreDivider(isDark: isDark),
                            _SyndicateTile(
                              isDark: isDark,
                              primary: primary,
                            ),
                          ],
                          _MoreDivider(isDark: isDark),
                          if (_whoCanMessage(context) case final open?) ...[
                            KeyedSubtree(
                              key: const ValueKey('more-who-can-message'),
                              child: _MoreTile(
                                isDark: isDark,
                                iconBg: const Color(0xFFD2566A),
                                icon: Icons.mark_chat_unread_outlined,
                                title: context.tr('Who can message me'),
                                subtitle: context.tr(
                                  'Choose who may start a chat with you',
                                ),
                                onTap: open,
                              ),
                            ),
                            _MoreDivider(isDark: isDark),
                          ],
                          _MoreTile(
                            isDark: isDark,
                            iconBg: const Color(0xFFD23A4E),
                            icon: Icons.block_rounded,
                            title: context.tr(AppStrings.blockedUsers),
                            subtitle: context.tr(AppStrings.privacySecurity),
                            onTap: () {
                              navigatorKey.currentState
                                  ?.pushNamed(AppRoutes.blockedUsers);
                            },
                          ),
                          _MoreDivider(isDark: isDark),
                          _MoreTile(
                            isDark: isDark,
                            iconBg: const Color(0xFF6A6470),
                            icon: Icons.privacy_tip_outlined,
                            title: context.tr(AppStrings.privacyPolicy),
                            subtitle: context.tr(AppStrings.legalInformation),
                            onTap: () => _openPrivacyPolicy(context),
                          ),
                          _MoreDivider(isDark: isDark),
                          _MoreTile(
                            isDark: isDark,
                            iconBg: const Color(0xFF6A6470),
                            icon: Icons.gavel_rounded,
                            title: context.tr(AppStrings.communityRules),
                            subtitle: context.tr(AppStrings.communityRulesHint),
                            onTap: () => _openCommunityRules(context),
                          ),
                          _MoreDivider(isDark: isDark),
                          _MoreTile(
                            isDark: isDark,
                            iconBg: const Color(0xFFD23A4E),
                            icon: Icons.delete_outline_rounded,
                            title: context.tr(AppStrings.deleteAccount),
                            subtitle: context.tr(AppStrings.deleteAccountRow),
                            onTap: _openDeleteAccount,
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      _SectionLabel(
                        isDark: isDark,
                        title: context.tr(AppStrings.support).toUpperCase(),
                      ),
                      SizedBox(height: 6.h),
                      _SettingsGroup(
                        isDark: isDark,
                        children: [
                          _MoreTile(
                            isDark: isDark,
                            iconBg: const Color(0xFFD2566A),
                            icon: Icons.mail_outline_rounded,
                            title: context.tr(AppStrings.contactUs),
                            subtitle: context.tr(AppStrings.getInTouch),
                            onTap: () {
                              navigatorKey.currentState
                                  ?.pushNamed(AppRoutes.contactUs);
                            },
                          ),
                          _MoreDivider(isDark: isDark),
                          _MoreTile(
                            isDark: isDark,
                            iconBg: const Color(0xFFD2566A),
                            icon: Icons.info_outline_rounded,
                            title: context.tr(AppStrings.aboutUs),
                            subtitle: context.tr(AppStrings.aboutEgyAkin),
                            onTap: () {
                              navigatorKey.currentState
                                  ?.pushNamed(AppRoutes.aboutUs);
                            },
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      _SectionLabel(
                        isDark: isDark,
                        title: context.tr(AppStrings.preferences).toUpperCase(),
                      ),
                      SizedBox(height: 6.h),
                      _SettingsGroup(
                        isDark: isDark,
                        children: [
                          LanguageSelector(moreCubit: cubit),
                          _MoreDivider(isDark: isDark),
                          _ThemeTile(isDark: isDark),
                          if (_notifications(context) case final open?) ...[
                            _MoreDivider(isDark: isDark),
                            KeyedSubtree(
                              key: const ValueKey('more-notifications'),
                              child: _MoreTile(
                                isDark: isDark,
                                iconBg: const Color(0xFFD2566A),
                                icon: Icons.notifications_none_rounded,
                                title: context.tr('Notifications'),
                                subtitle: context.tr(
                                  'Choose what EgyAkin sends you.',
                                ),
                                onTap: open,
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 14.h),
                      BlocBuilder<MoreCubit, MoreState>(
                        builder: (context, state) {
                          return state.maybeWhen(
                            orElse: () => const SizedBox.shrink(),
                            loaded: () => Center(
                              child: Text(
                                _versionLabel(context),
                                style: TextStyle(
                                  color: muted,
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      BlocBuilder<MoreCubit, MoreState>(
                        builder: (context, state) {
                          return state.maybeWhen(
                            orElse: () => const SizedBox.shrink(),
                            loaded: () => widget.homeDataModel.role == 'Admin'
                                ? SelectableText(
                                    cubit.fcmToken,
                                    style: const TextStyle(
                                      color: Colors.transparent,
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          );
                        },
                      ),
                      PermissionGuard(
                        permission: AppPermissions
                            .viewClearUpdateMessageButtonInMore,
                        child: Column(
                          children: [
                            SizedBox(height: 12.h),
                            Center(
                              child: AdminOnlyBadge(
                                style: BadgeStyle.premium,
                                glowEffect: true,
                                pulseAnimation: true,
                                fontSize: 8.sp,
                                badgePadding: EdgeInsets.symmetric(
                                  horizontal: 5.w,
                                  vertical: 1.h,
                                ),
                                tooltipMessage: context.tr(AppStrings
                                    .adminOnlyClearUpdateMessageFlag),
                                child: _AdminActionButton(
                                  isDark: isDark,
                                  primary: primary,
                                  label: context.tr(AppStrings
                                      .clearUpdateMessageToShowItAgain),
                                  onTap: () => _clearUpdateFlag(context),
                                ),
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Center(
                              child: AdminOnlyBadge(
                                style: BadgeStyle.premium,
                                glowEffect: true,
                                pulseAnimation: true,
                                fontSize: 8.sp,
                                badgePadding: EdgeInsets.symmetric(
                                  horizontal: 5.w,
                                  vertical: 1.h,
                                ),
                                tooltipMessage: context.tr(
                                  AppStrings.showCurrentUserPermissions,
                                ),
                                child: _AdminActionButton(
                                  isDark: isDark,
                                  primary: primary,
                                  label: context.tr(
                                    AppStrings.showCurrentUserPermissions,
                                  ),
                                  onTap: () => _showPermissions(context),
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
          ),
        );
      },
    );
  }
}

class _MoreHeader extends StatelessWidget {
  final bool isDark;
  final Color scaffold;
  final Color primary;
  final Color titleColor;
  final Color muted;
  final VoidCallback onBack;

  const _MoreHeader({
    required this.isDark,
    required this.scaffold,
    required this.primary,
    required this.titleColor,
    required this.muted,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [
                  HomeDashboardColors.headerDark,
                  scaffold,
                ]
              : [
                  HomeDashboardColors.headerLight,
                  scaffold,
                ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(10.w, 2.h, 14.w, 10.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(tooltip: MaterialLocalizations.of(context).backButtonTooltip, 
                    onPressed: onBack,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 16.sp,
                      color: titleColor,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      context.tr(AppStrings.settingsAndMore),
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsetsDirectional.only(start: 48.w),
                child: Text(
                  context.tr(AppStrings.settingsAndMoreHeaderSubtitle),
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w500,
                    color: muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final bool isDark;
  final String title;

  const _SectionLabel({required this.isDark, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 9.5.sp,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: HomeDashboardColors.subtitle(isDark),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final bool isDark;
  final List<Widget> children;

  const _SettingsGroup({
    required this.isDark,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: HomeDashboardDecor.card(isDark),
      child: Column(children: children),
    );
  }
}

class _MoreDivider extends StatelessWidget {
  final bool isDark;

  const _MoreDivider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 52.w,
      color: HomeDashboardColors.border(isDark).withValues(alpha: 0.6),
    );
  }
}

class _MoreTile extends StatelessWidget {
  final bool isDark;
  final Color iconBg;
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _MoreTile({
    super.key,
    required this.isDark,
    required this.iconBg,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
          child: Row(
            children: [
              Container(
                width: 32.r,
                height: 32.r,
                decoration: BoxDecoration(
                  color: iconBg.withValues(alpha: isDark ? 0.30 : 0.12),
                  borderRadius: BorderRadius.circular(9.r),
                ),
                child: Icon(
                  icon,
                  size: 15.sp,
                  color: onDarkTint(iconBg, dark: isDark),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w700,
                        color: HomeDashboardColors.title(isDark),
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: 1.h),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5.sp,
                          fontWeight: FontWeight.w500,
                          color: HomeDashboardColors.subtitle(isDark),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              trailing ??
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16.sp,
                    color: HomeDashboardColors.subtitle(isDark),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SyndicateTile extends StatelessWidget {
  final bool isDark;
  final Color primary;

  const _SyndicateTile({
    required this.isDark,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    // Changes as soon as the card is sent.
    final isPending = isSyndicateCardPending(
      context.watch<HomeCubit>().homeDataModel,
    );

    return _MoreTile(
      isDark: isDark,
      iconBg: isPending ? const Color(0xFFC96A12) : const Color(0xFFD2566A),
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

class _ThemeTile extends StatelessWidget {
  final bool isDark;

  const _ThemeTile({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocalizationBloc, LocalizationState>(
      buildWhen: (prev, next) =>
          prev is LocalizationLoaded && next is LocalizationLoaded
              ? prev.locale != next.locale
              : prev.runtimeType != next.runtimeType,
      builder: (context, _) {
        return BlocBuilder<ThemeBloc, ThemeState>(
          builder: (context, themeState) {
            final dark = themeState is ThemeLoaded && themeState.isDarkMode;
            final primary = HomeDashboardColors.primary(isDark);
            return _MoreTile(
              isDark: isDark,
              iconBg: const Color(0xFFD2566A),
              icon: dark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
              title: dark ? context.tr('Dark Mode') : context.tr('Light Mode'),
              subtitle: context.tr(AppStrings.appearance),
              trailing: Transform.scale(
                scale: 0.7,
                child: CupertinoSwitch(
                  value: dark,
                  onChanged: (_) {
                    context.read<ThemeBloc>().add(ToggleTheme());
                  },
                  activeTrackColor: primary,
                ),
              ),
              onTap: () {
                context.read<ThemeBloc>().add(ToggleTheme());
              },
            );
          },
        );
      },
    );
  }
}

class _AdminActionButton extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final String label;
  final VoidCallback onTap;

  const _AdminActionButton({
    required this.isDark,
    required this.primary,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: primary,
      borderRadius: BorderRadius.circular(10.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
