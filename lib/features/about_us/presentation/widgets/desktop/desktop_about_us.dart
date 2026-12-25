import 'package:egy_akin/app/constants/website_links.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';

import '../../../../../exports.dart';

/// One feature of the app, as the phone page lists them.
typedef AboutFeature = ({IconData icon, String title, String desc});

/// Desktop about us: the phone sections as cards, with the features and
/// the team in grids, and contact beside the disclaimer.
class DesktopAboutUs extends StatelessWidget {
  const DesktopAboutUs({
    super.key,
    required this.features,
    required this.onOpenUrl,
  });

  final List<AboutFeature> features;

  /// Opens a `mailto:` or web link, as the phone page does.
  final ValueChanged<String> onOpenUrl;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final title = context.tr(AppStrings.aboutUs);
    return AppPageBody(
      title: title,
      breadcrumbs: [
        AppBreadcrumb(
          context.tr(AppStrings.settingsAndMore),
          onTap: () => Navigator.of(context).maybePop(),
        ),
        AppBreadcrumb(title),
      ],
      maxWidth: ContentWidth.reading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Section(
            title: context.tr(AppStrings.ourMission),
            child: Text(
              context.tr(AppStrings.ourMissionDescription),
              style: AppText.body.copyWith(color: t.inkSoft),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          _Section(
            key: const ValueKey('about-features'),
            title: context.tr(AppStrings.keyFeatures),
            child: _Grid(
              minTileWidth: 200,
              children: [
                for (final feature in features)
                  _Tile(
                    icon: feature.icon,
                    title: feature.title,
                    subtitle: feature.desc,
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          _Section(
            key: const ValueKey('about-team'),
            title: context.tr('The team'),
            child: _Grid(
              minTileWidth: 200,
              children: [
                _Tile(
                  icon: Icons.medical_information_outlined,
                  title: context.tr(AppStrings.mostafaAbdelsalam),
                  subtitle:
                      '${context.tr('Medical lead')}\n'
                      '${context.tr(AppStrings.mostafaAbdelsalamDesc)}',
                ),
                for (final name in [
                  AppStrings.mohamedIbrahiem,
                  AppStrings.moatzAboElyazed,
                ])
                  _Tile(
                    icon: Icons.person_outline_rounded,
                    title: context.tr(name),
                    subtitle: context.tr('App team'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          _Grid(
            minTileWidth: 300,
            gap: AppSpace.lg,
            children: [
              _Section(
                key: const ValueKey('about-contact'),
                title: context.tr(AppStrings.contactUs),
                subtitle: context.tr(AppStrings.contactUsText),
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    AppListRow(
                      key: const ValueKey('about-privacy'),
                      leading: Icon(
                        Icons.privacy_tip_outlined,
                        size: 20,
                        color: t.primary,
                      ),
                      title: context.tr(AppStrings.privacyPolicy),
                      subtitle: 'egyakin.com/policy',
                      onTap: () => onOpenUrl(
                        WebsiteLinks.url(
                          WebsiteLinks.policy,
                          languageCode: context.currentLocale?.languageCode,
                        ),
                      ),
                    ),
                    AppListRow(
                      key: const ValueKey('about-email'),
                      leading: Icon(
                        Icons.email_outlined,
                        size: 20,
                        color: t.primary,
                      ),
                      title: context.tr(AppStrings.contactUsEmailSupport),
                      subtitle: SupportContact.email,
                      onTap: () => onOpenUrl(
                        SupportContact.mailLink,
                      ),
                    ),
                    AppListRow(
                      key: const ValueKey('about-website'),
                      leading: Icon(
                        Icons.language_outlined,
                        size: 20,
                        color: t.primary,
                      ),
                      title: context.tr(AppStrings.visitOurWebsite),
                      subtitle: 'egyakin.com',
                      onTap: () => onOpenUrl(AppStrings.contactUsWebsiteUrl),
                      showDivider: false,
                    ),
                  ],
                ),
              ),
              _Section(
                title: context.tr(AppStrings.disclaimer),
                child: Text(
                  context.tr(AppStrings.disclaimerText),
                  style: AppText.secondary.copyWith(color: t.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xl),
          Text(
            context.tr(AppStrings.thankYouForChoosingEgyAkin),
            textAlign: TextAlign.center,
            style: AppText.secondary.copyWith(
              color: t.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.padding,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  /// Padding around [child]; the title keeps the card padding.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.xl,
              AppSpace.xl,
              AppSpace.xl,
              AppSpace.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.cardTitle.copyWith(color: t.ink)),
                if (subtitle != null) ...[
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    subtitle!,
                    style: AppText.secondary.copyWith(color: t.muted),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding:
                padding ??
                const EdgeInsets.fromLTRB(
                  AppSpace.xl,
                  0,
                  AppSpace.xl,
                  AppSpace.xl,
                ),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// [children] in equal columns, as many as fit at [minTileWidth].
class _Grid extends StatelessWidget {
  const _Grid({
    required this.children,
    required this.minTileWidth,
    this.gap = AppSpace.md,
  });

  final List<Widget> children;
  final double minTileWidth;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = ((constraints.maxWidth + gap) / (minTileWidth + gap))
            .floor()
            .clamp(1, 3);
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: t.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: t.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.control),
            ),
            child: Icon(icon, size: 18, color: t.primaryText),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.table.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppText.caption.copyWith(color: t.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
