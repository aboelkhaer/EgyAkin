import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import '../../../../../exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

class HomeSearchField extends StatelessWidget {
  final bool isDark;
  final VoidCallback? onTap;

  const HomeSearchField({super.key, required this.isDark, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = isDark ? NewLookColors.dark : NewLookColors.light;
    final radius = BorderRadius.circular(16);
    return HomePress(
      enabled: onTap != null,
      scale: .98,
      child: Semantics(
        button: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: homeShadow(c),
          ),
          child: Material(
            color: c.field,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(color: c.hairline),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 50),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 14, 8),
                  child: Row(
                    children: [
                      const NLIconTile(Icons.search_rounded, size: 34),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.tr(
                            signedInIsCommunityOnly()
                                ? AppStrings.searchDoctorsAndDoses
                                : AppStrings.searchPatientsDoctorsAndDoses,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: c.muted,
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
      ),
    );
  }
}
