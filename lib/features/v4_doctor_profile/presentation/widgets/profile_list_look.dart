import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:flutter/material.dart';

import '../../../v4_patient_file/presentation/widgets/patient_panel_parts.dart'
    show PatientPanel, panelGlass;

Color profileInset(NewLookColors c) =>
    c.isDark ? c.text.withValues(alpha: .06) : c.background;

/// The wine head of a page opened from a doctor's profile.
class ProfileListHeader extends StatelessWidget {
  const ProfileListHeader({
    super.key,
    required this.title,
    this.name,
    this.trailing,
    this.below,
    this.maxWidth = 680,
  });

  final String title;

  /// The page's name in the trail; [title] when null.
  final String? name;
  final Widget? trailing;
  final Widget? below;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final pad = MediaQuery.paddingOf(context);
    return PatientPanel(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(26)),
      padding: EdgeInsets.fromLTRB(14, pad.top + 6, 16, 16),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  IconButton(
                    key: const ValueKey('nl-page-back'),
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                    style: IconButton.styleFrom(
                      fixedSize: const Size.square(40),
                      minimumSize: const Size.square(40),
                      padding: EdgeInsets.zero,
                      backgroundColor: Colors.white.withValues(alpha: .1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    icon: Icon(
                      Icons.arrow_back_rounded,
                      size: 20,
                      color: c.panelText,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PageFromLine(
                      name: name ?? title,
                      color: c.panelMuted,
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.nlType.label.copyWith(
                            fontSize: 18,
                            height: 1.25,
                            fontWeight: FontWeight.w700,
                            color: c.panelText,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (trailing case final trailing?) ...[
                    const SizedBox(width: 10),
                    trailing,
                  ],
                ],
              ),
              if (below case final below?) ...[
                const SizedBox(height: 14),
                below,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A count on the wine head.
class ProfileListCount extends StatelessWidget {
  const ProfileListCount({super.key, required this.icon, required this.count});

  final IconData icon;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: panelGlass(radius: 13),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: c.panelMuted),
          const SizedBox(width: 6),
          Text(
            '$count',
            textDirection: TextDirection.ltr,
            style: context.nlType.label.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: c.panelText,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tabs on the wine head: the chosen one on a white pill.
class ProfileListTabs extends StatelessWidget {
  const ProfileListTabs({
    super.key,
    required this.options,
    required this.icons,
    required this.selected,
    required this.onSelect,
  });

  final List<String> options;
  final List<IconData> icons;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final duration = NewLookMetrics.reduceMotion(context)
        ? Duration.zero
        : NewLookMetrics.tap;
    final chosen = c.isDark ? const Color(0xFF7A1E31) : c.primary;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: panelGlass(radius: 16),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: duration,
              curve: Curves.easeOutCubic,
              alignment: AlignmentDirectional(
                options.length < 2
                    ? 0
                    : -1 + 2 * selected / (options.length - 1),
                0,
              ),
              child: FractionallySizedBox(
                widthFactor: 1 / options.length,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .18),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: Row(
              children: [
                for (final (i, label) in options.indexed)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: i == selected,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => onSelect(i),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 40),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  icons[i],
                                  size: 17,
                                  color: i == selected ? chosen : c.panelMuted,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.nlType.label.copyWith(
                                      fontSize: 14,
                                      fontWeight: i == selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: i == selected
                                          ? chosen
                                          : c.panelText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What an empty list shows.
class ProfileListEmpty extends StatelessWidget {
  const ProfileListEmpty({
    super.key,
    required this.icon,
    required this.title,
    this.text,
    this.footer,
  });

  final IconData icon;
  final String title;
  final String? text;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    Widget halo(double size, double alpha, Widget child) => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c.accent.withValues(alpha: c.isDark ? alpha * 1.6 : alpha),
      ),
      child: child,
    );
    return HomeSurface(
      padding: const EdgeInsets.fromLTRB(22, 28, 22, 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          halo(
            116,
            .04,
            halo(
              88,
              .07,
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: c.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: homeShadow(c, tint: c.primary),
                ),
                child: Icon(icon, size: 28, color: c.onPrimary),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: type.label.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          if (text case final text?) ...[
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: type.small.copyWith(
                  fontSize: 13.5,
                  height: 1.45,
                  color: c.muted,
                ),
              ),
            ),
          ],
          if (footer case final footer?) ...[
            const SizedBox(height: 16),
            footer,
          ],
        ],
      ),
    );
  }
}
