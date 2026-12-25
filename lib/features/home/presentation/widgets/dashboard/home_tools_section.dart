import 'package:egy_akin/features/home/data/models/home_dashboard_fake_data.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';

import '../../../../../exports.dart';
import '../../../../v4_home/home_v4_entries.dart';
import '../../../../v4_patient_api/patient_api_switch.dart';

class HomeToolsSection extends StatelessWidget {
  final bool isDark;
  final List<HomeToolFake> tools;
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;

  const HomeToolsSection({
    super.key,
    required this.isDark,
    required this.tools,
    required this.currentDoctorModel,
    required this.homeDataModel,
    this.extraEntries = const [],
  });

  /// v4 entries, drawn in the same tile style in rows of 4. On their own
  /// (no [tools]) they have no title and stand under the search box.
  final List<HomeV4Entry> extraEntries;

  IconData _iconFor(String name) {
    switch (name) {
      case 'calculate':
        return Icons.calculate_outlined;
      case 'stethoscope':
        return Icons.monitor_heart_outlined;
      case 'analytics':
        return Icons.bar_chart_rounded;
      case 'bookmark':
        return Icons.bookmark_border_rounded;
      default:
        return Icons.widgets_outlined;
    }
  }

  String _labelFor(BuildContext context, HomeToolFake tool) {
    switch (tool.iconName) {
      case 'calculate':
        return context.tr(
          PatientApiSwitch.useV4 ? 'Calculators' : AppStrings.gfrCalc,
        );
      case 'stethoscope':
        return context.tr(AppStrings.consults);
      case 'analytics':
        return context.tr(AppStrings.analytics);
      case 'bookmark':
        return context.tr(AppStrings.marked);
      default:
        return tool.label;
    }
  }

  void _onToolTap(BuildContext context, HomeToolFake tool) {
    switch (tool.iconName) {
      case 'calculate':
        HomeActions.openCalculators(
          homeCubit: context.read<HomeCubit>(),
          currentDoctorModel: currentDoctorModel,
          homeDataModel: homeDataModel,
        );
        break;
      case 'stethoscope':
        HomeActions.openConsultations(
          homeDataModel: homeDataModel,
          currentDoctorModel: currentDoctorModel,
        );
        break;
      case 'analytics':
        HomeActions.openAnalytics(
          context: context,
          currentDoctorModel: currentDoctorModel,
          isDark: isDark,
        );
        break;
      case 'bookmark':
        HomeActions.openMarkedPatients(
          currentDoctorModel: currentDoctorModel,
          homeDataModel: homeDataModel,
        );
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final nl = HomeLook.of(context).nl;
    final cardBg =
        nl?.surface ?? (isDark ? const Color(0xFF342E31) : Colors.white);
    final iconBg = nl?.segmentTrack ??
        (isDark
            ? const Color(0xFF342E31)
            : HomeLook.of(context).primary.withOpacity(0.1));
    final iconColor = nl?.accent ??
        (isDark ? const Color(0xFFD2566A) : HomeLook.of(context).primary);
    final labelColor = nl?.text ??
        (isDark ? const Color(0xFFE0E0E0) : HomeLook.of(context).title);

    Widget tile({
      required IconData icon,
      required String label,
      required VoidCallback onTap,
      Key? key,
      int? count,
      String? hint,
    }) {
      final base = Material(
        color: cardBg,
        borderRadius: BorderRadius.circular(18.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18.r),
          child: Container(
            padding: EdgeInsets.fromLTRB(4.w, 14.h, 4.w, 12.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18.r),
              border: nl != null ? Border.all(color: nl.hairline) : null,
              boxShadow: isDark || nl != null
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42.r,
                  height: 42.r,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Icon(icon, size: 22.sp, color: iconColor),
                ),
                SizedBox(height: 10.h),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: labelColor,
                  ),
                ),
                if (hint != null)
                  Text(
                    hint,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: nl?.muted ?? labelColor,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      if ((count ?? 0) <= 0) {
        return key == null ? base : KeyedSubtree(key: key, child: base);
      }
      return Stack(
        key: key,
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          base,
          PositionedDirectional(
            top: 6.h,
            end: 6.w,
            child: HomeEntryBadge(count: count!),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (tools.isNotEmpty) ...[
        Text(
          context.tr(AppStrings.tools),
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: HomeLook.of(context).title,
          ),
        ),
        SizedBox(height: 12.h),
        // A label may take two lines: the tiles of a row stay one height.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < tools.length; i++) ...[
                if (i > 0) SizedBox(width: 10.w),
                Expanded(
                  child: tile(
                    icon: _iconFor(tools[i].iconName),
                    label: _labelFor(context, tools[i]),
                    onTap: () => _onToolTap(context, tools[i]),
                    count: tools[i].iconName == 'stethoscope'
                        ? homeDataModel.pendingConsultationCount
                        : null,
                  ),
                ),
              ],
            ],
          ),
        ),
        ],
        for (var r = 0; r < extraEntries.length; r += 4) ...[
          if (r > 0 || tools.isNotEmpty) SizedBox(height: 10.h),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = r; i < r + 4; i++) ...[
                  if (i > r) SizedBox(width: 10.w),
                  Expanded(
                    child: i < extraEntries.length
                        ? tile(
                            key: ValueKey('home-entry-${extraEntries[i].key}'),
                            icon: extraEntries[i].icon,
                            label: extraEntries[i].label,
                            onTap: extraEntries[i].open,
                            count: extraEntries[i].count,
                            hint: extraEntries[i].hint,
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
