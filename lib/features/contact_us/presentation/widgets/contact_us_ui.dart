import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

class ContactSectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const ContactSectionCard({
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

class ContactSectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;

  const ContactSectionHeader({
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

class ContactHeroBanner extends StatelessWidget {
  const ContactHeroBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return HomeSurface(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: c.accent.withValues(alpha: c.isDark ? .14 : .07),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.accent.withValues(alpha: .14)),
            ),
            child: Image.asset(
              AppImages.appIcon,
              height: 40,
              width: 40,
              color: c.isDark ? c.text : null,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr(AppStrings.contactUs),
                  style: type.heading2.copyWith(fontSize: 18, color: c.text),
                ),
                const SizedBox(height: 2),
                Text(
                  context.tr(AppStrings.contactUsSubtitle),
                  style: type.small.copyWith(fontSize: 13, color: c.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ContactInfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const ContactInfoTile({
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
        decoration: BoxDecoration(
          color: c.isDark ? c.text.withValues(alpha: .05) : c.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.hairline.withValues(alpha: .7)),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                NLIconTile(icon, size: 38),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: type.small.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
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
