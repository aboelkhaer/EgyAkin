import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';

/// Opens the post composer from the top of the feed.
class CreatePostStrip extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final DoctorModel doctor;
  final VoidCallback onTap;

  const CreatePostStrip({
    super.key,
    required this.isDark,
    required this.primary,
    required this.doctor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Prefer HomeCubit's live doctor so the strip shows the real photo even
    // when the route arg is a stale / incomplete DoctorModel.
    final avatarDoctor = resolveDoctorForAvatar(doctor) ?? doctor;

    final c = isDark ? NewLookColors.dark : NewLookColors.light;
    final type = context.nlType;
    return Semantics(
      button: true,
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: c.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    DoctorCircleAvatar(
                      doctor: avatarDoctor,
                      primary: primary,
                      size: 40,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 42),
                        alignment: AlignmentDirectional.centerStart,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: c.background,
                          borderRadius: BorderRadius.circular(21),
                          border: Border.all(color: c.hairline),
                        ),
                        child: Text(
                          context.tr(AppStrings.shareUpdateWithCommunity),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: type.small.copyWith(
                            fontSize: 14,
                            height: 1.3,
                            color: c.muted,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Divider(height: 22, color: c.hairline),
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final (icon, label) in const [
                              (Icons.image_outlined, 'Photo'),
                              (Icons.bar_chart_rounded, 'Poll'),
                            ])
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 4,
                                  end: 14,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(icon, size: 18, color: c.accent),
                                    const SizedBox(width: 6),
                                    Text(
                                      context.tr(label),
                                      style: type.label.copyWith(
                                        fontSize: 13,
                                        color: c.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        gradient: c.primaryGradient,
                        borderRadius: BorderRadius.circular(
                          NewLookMetrics.pillRadius,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            size: 15,
                            color: c.onPrimary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            context.tr(AppStrings.post),
                            style: type.label.copyWith(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: c.onPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
