import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import '../../../../../exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_look.dart';

class HomeSearchField extends StatelessWidget {
  final bool isDark;
  final VoidCallback? onTap;

  const HomeSearchField({
    super.key,
    required this.isDark,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38.h,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          color: HomeLook.of(context).fieldBg,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: HomeLook.of(context).border),
        ),
        child: Row(
          children: [
            Icon(
              Icons.search_rounded,
              size: 18.sp,
              color: HomeLook.of(context).subtitle,
            ),
            SizedBox(width: 8.w),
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
                  fontSize: 12.sp,
                  color: HomeLook.of(context).subtitle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
