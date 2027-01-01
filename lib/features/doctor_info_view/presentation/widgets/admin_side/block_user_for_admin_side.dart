import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/doctor_info_view/presentation/widgets/admin_side/admin_action_card.dart';

import '../../../../../exports.dart';

class BlockUserForAdminSide extends StatelessWidget {
  final HomeModelResponse homeDataModel;
  final DoctorInfoViewModelResponse doctorInfo;
  final bool isDarkMode;
  final DoctorInfoViewCubit cubit;

  const BlockUserForAdminSide({
    super.key,
    required this.homeDataModel,
    required this.doctorInfo,
    required this.isDarkMode,
    required this.cubit,
  });

  Future<void> _ask(BuildContext context) async {
    final blocked = cubit.doctorBlocked;
    final sure = await askNLQuestion(
      context,
      title: context.tr(
        blocked ? 'Unblock this doctor?' : 'Block this doctor?',
      ),
      message: context.tr(
        blocked
            ? 'They can use the app again.'
            : 'They can’t use the app until you unblock them.',
      ),
      yes: context.tr(blocked ? 'Unblock' : 'Block'),
      yesIcon: blocked ? Icons.lock_open_rounded : Icons.block_rounded,
      no: context.tr(AppStrings.cancel),
      destructive: !blocked,
    );
    if (!sure || !context.mounted) return;
    await showAdminProblem(
      context,
      cubit.changeBlockUserStatus(doctorInfo.data!.id.toString()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final blocked = doctorInfo.data!.blocked.toString() == 'true';

    return PermissionGuard(
      permission: AppPermissions.blockUser,
      child: Padding(
        padding: EdgeInsets.only(top: 8.h),
        child: AdminActionCard(
          isDark: isDarkMode,
          icon: Icons.block_rounded,
          accent: const Color(0xFFD23A4E),
          title: context.tr(AppStrings.blocked),
          subtitle: blocked
              ? context.tr(AppStrings.yes)
              : context.tr(AppStrings.no),
          value: cubit.doctorBlocked,
          onChanged: cubit.isChanging ? null : (_) => _ask(context),
        ),
      ),
    );
  }
}
