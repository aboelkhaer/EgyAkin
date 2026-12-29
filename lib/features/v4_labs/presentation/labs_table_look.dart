import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

import '../../../exports.dart';

/// The soft fill of a strip inside the labs cards.
Color labsInset(NewLookColors c) =>
    c.isDark ? c.text.withValues(alpha: .06) : c.background;

/// A way to add labs: a tile with an icon over its words.
class LabsAction extends StatelessWidget {
  const LabsAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.detail,
    this.primary = false,
  });

  final IconData icon;
  final String label;
  final String? detail;
  final VoidCallback onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final radius = BorderRadius.circular(16);
    final ink = primary ? c.onPrimary : c.text;
    final mark = Container(
      width: detail == null ? 30 : 36,
      height: detail == null ? 30 : 36,
      decoration: BoxDecoration(
        color: primary
            ? Colors.white.withValues(alpha: .15)
            : c.accent.withValues(alpha: c.isDark ? .16 : .08),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(
        icon,
        size: detail == null ? 17 : 19,
        color: primary ? c.onPrimary : c.accent,
      ),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: type.label.copyWith(
            fontSize: detail == null ? 13 : 14.5,
            height: 1.25,
            fontWeight: FontWeight.w700,
            color: ink,
          ),
        ),
        if (detail != null) ...[
          const SizedBox(height: 2),
          Text(
            detail!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: type.small.copyWith(
              fontSize: 12.5,
              height: 1.3,
              color: primary ? c.onPrimary.withValues(alpha: .8) : c.muted,
            ),
          ),
        ],
      ],
    );
    return HomePress(
      scale: .97,
      child: Semantics(
        button: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: primary ? c.primaryGradient : null,
            color: primary ? null : c.surface,
            borderRadius: radius,
            border: primary
                ? null
                : Border.all(color: c.hairline.withValues(alpha: .9)),
            boxShadow: primary ? homeShadow(c, tint: c.primary) : homeShadow(c),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              onTap: onPressed,
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  detail == null ? 8 : 10,
                  detail == null ? 9 : 12,
                  detail == null ? 8 : 12,
                  detail == null ? 9 : 12,
                ),
                child: Row(
                  children: [
                    mark,
                    SizedBox(width: detail == null ? 8 : 12),
                    Expanded(child: words),
                    if (detail != null)
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: primary ? c.onPrimary : c.muted,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The flask of the empty page, on soft rings with a few floating marks.
class LabsEmptyArt extends StatelessWidget {
  const LabsEmptyArt({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    Widget ring(double size, double alpha) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c.accent.withValues(alpha: alpha),
      ),
    );
    Widget badge(IconData icon, Color color) => Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: c.hairline),
        boxShadow: homeShadow(c),
      ),
      child: Icon(icon, size: 17, color: color),
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: 190,
        height: 150,
        child: Stack(
          alignment: Alignment.center,
          children: [
            ring(146, .05),
            ring(108, .09),
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                gradient: c.primaryGradient,
                borderRadius: BorderRadius.circular(22),
                boxShadow: homeShadow(c, tint: c.primary),
              ),
              child: Icon(Icons.science_outlined, size: 34, color: c.onPrimary),
            ),
            PositionedDirectional(
              top: 14,
              end: 10,
              child: badge(Icons.show_chart_rounded, c.info),
            ),
            PositionedDirectional(
              bottom: 16,
              start: 8,
              child: badge(Icons.water_drop_outlined, c.accent),
            ),
            PositionedDirectional(
              bottom: 8,
              end: 26,
              child: badge(Icons.calendar_today_rounded, c.warning),
            ),
          ],
        ),
      ),
    );
  }
}

/// The title of the table and what its colours mean.
class LabsTableTitle extends StatelessWidget {
  const LabsTableTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    Widget key(Color color, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            style: type.small.copyWith(fontSize: 11.5, color: c.muted),
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const NLIconTile(Icons.science_outlined, size: 32),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  context.tr('Lab results'),
                  style: type.label.copyWith(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              key(c.warning, context.tr('Outside normal')),
              key(c.danger, context.tr('Unusual value')),
            ],
          ),
        ],
      ),
    );
  }
}
