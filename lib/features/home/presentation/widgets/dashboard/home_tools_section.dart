import 'package:egy_akin/features/home/data/models/home_dashboard_fake_data.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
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
    final c = context.nl;
    final rows = <List<Widget>>[
      if (tools.isNotEmpty)
        [
          for (final tool in tools)
            _Tool(
              icon: _iconFor(tool.iconName),
              label: _labelFor(context, tool),
              onTap: () => _onToolTap(context, tool),
              count: tool.iconName == 'stethoscope'
                  ? homeDataModel.pendingConsultationCount
                  : null,
            ),
        ],
      for (var r = 0; r < extraEntries.length; r += 4)
        [
          for (final entry in extraEntries.skip(r).take(4))
            _Tool(
              key: ValueKey('home-entry-${entry.key}'),
              icon: entry.icon,
              label: entry.label,
              onTap: entry.open,
              count: entry.count,
              hint: entry.hint,
            ),
        ],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tools.isNotEmpty) ...[
          HomeSectionHeader(
            title: context.tr(AppStrings.tools),
            isDark: isDark,
          ),
          SizedBox(height: 12.h),
        ],
        if (rows.isNotEmpty)
          HomeSurface(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Column(
              children: [
                for (final (i, row) in rows.indexed) ...[
                  if (i > 0)
                    Divider(
                      height: 9,
                      indent: 12,
                      endIndent: 12,
                      color: c.hairline,
                    ),
                  // A label may take two lines: the tiles of a row stay one height.
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final tile in row) Expanded(child: tile),
                        if (rows.length > 1)
                          for (var n = row.length; n < 4; n++) const Spacer(),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.count,
    this.hint,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int? count;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return HomePress(
      scale: .92,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: c.accent.withValues(alpha: .08),
        highlightColor: c.accent.withValues(alpha: .04),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(3, 10, 3, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          c.accent.withValues(alpha: c.isDark ? .2 : .11),
                          c.accent.withValues(alpha: c.isDark ? .08 : .04),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: c.accent.withValues(alpha: c.isDark ? .18 : .1),
                      ),
                    ),
                    child: Icon(icon, size: 23, color: c.accent),
                  ),
                  if ((count ?? 0) > 0)
                    PositionedDirectional(
                      top: -5,
                      end: -7,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(1.5),
                          child: HomeEntryBadge(count: count!),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  color: c.text,
                ),
              ),
              if (hint != null)
                Text(
                  hint!,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.5, color: c.muted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
