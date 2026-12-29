import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

BoxDecoration _inset(NewLookColors c) => BoxDecoration(
  color: c.isDark ? c.text.withValues(alpha: .05) : c.background,
  borderRadius: BorderRadius.circular(14),
  border: Border.all(color: c.hairline.withValues(alpha: .7)),
);

class AboutSectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const AboutSectionCard({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return HomeSurface(
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );
  }
}

class AboutSectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;

  const AboutSectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Row(
      crossAxisAlignment: subtitle == null
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        NLIconTile(icon),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: type.label.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: type.small.copyWith(fontSize: 12.5, color: c.muted),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class AboutHeroBanner extends StatelessWidget {
  const AboutHeroBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return HomeSurface(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.accent.withValues(alpha: c.isDark ? .14 : .07),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: c.accent.withValues(alpha: .14)),
            ),
            child: Image.asset(
              AppImages.appIcon,
              height: 52,
              width: 52,
              color: c.isDark ? c.text : null,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            context.tr(AppStrings.welcomeToEgyAkin),
            textAlign: TextAlign.center,
            style: type.heading2.copyWith(color: c.text),
          ),
          const SizedBox(height: 8),
          Text(
            context.tr(AppStrings.egyAkinDescription),
            textAlign: TextAlign.center,
            style: type.small.copyWith(fontSize: 13.5, color: c.muted),
          ),
        ],
      ),
    );
  }
}

class AboutFeatureTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const AboutFeatureTile({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _inset(c),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NLIconTile(icon, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: type.label.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: type.small.copyWith(fontSize: 12.5, color: c.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AboutPersonTile extends StatelessWidget {
  final String name;
  final String? role;
  final IconData icon;

  const AboutPersonTile({
    super.key,
    required this.name,
    this.role,
    this.icon = Icons.person_outline_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _inset(c),
      child: Row(
        crossAxisAlignment: role == null
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: c.accent.withValues(alpha: c.isDark ? .16 : .08),
            child: Icon(icon, color: c.accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: type.label.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
                if (role != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    role!,
                    style: type.small.copyWith(fontSize: 12.5, color: c.muted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AboutLinkTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const AboutLinkTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: _inset(c),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                NLIconTile(icon, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: type.small.copyWith(
                          fontSize: 12,
                          color: c.muted,
                        ),
                      ),
                      Text(
                        value,
                        style: type.label.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
