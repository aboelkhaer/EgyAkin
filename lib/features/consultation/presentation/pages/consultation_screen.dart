import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/shared/widgets/desktop/app_tabs.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/consultation_filter.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/desktop/desktop_consultations_view.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/new_consultation.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import '../../../../exports.dart';

class ConsultationScreen extends StatefulWidget {
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;
  final int initialTab;

  const ConsultationScreen({
    super.key,
    required this.homeDataModel,
    required this.currentDoctorModel,
    required this.initialTab,
  });

  @override
  State<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends State<ConsultationScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _search = TextEditingController();
  String _query = '';
  ConsultationStatusFilter _status = ConsultationStatusFilter.all;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    )..addListener(() {
        if (mounted) setState(() {});
      });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (context.isDesktopLayout) {
      return DesktopConsultationsView(
        currentDoctorModel: widget.currentDoctorModel,
        homeDataModel: widget.homeDataModel,
        initialTab: widget.initialTab,
      );
    }
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final scaffold = HomeDashboardColors.scaffold(isDark);
        final primary = HomeDashboardColors.primary(isDark);
        final muted = HomeDashboardColors.subtitle(isDark);

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: isDark
              ? SystemUiOverlayStyle.light
                  .copyWith(statusBarColor: Colors.transparent)
              : SystemUiOverlayStyle.dark
                  .copyWith(statusBarColor: Colors.transparent),
          child: Scaffold(
            backgroundColor: scaffold,
            body: Column(
              children: [
                _ConsultationHeader(
                  isDark: isDark,
                  scaffold: scaffold,
                  primary: primary,
                  muted: muted,
                  selectedIndex: _tabController.index,
                  myLabel: context.tr(AppStrings.myConsultations),
                  receivedLabel: context.tr(AppStrings.received),
                  onBack: () => Navigator.of(context).maybePop(),
                  onTabChanged: (index) => _tabController.animateTo(index),
                  onNew: canStartConsultation()
                      ? () => startConsultation(
                          context,
                          home: widget.homeDataModel,
                          doctor: widget.currentDoctorModel,
                        )
                      : null,
                ),
                _SearchAndFilter(
                  isDark: isDark,
                  controller: _search,
                  onChanged: (v) => setState(() => _query = v),
                  status: _status,
                  onStatus: (v) => setState(() => _status = v),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      MyConsultationsTab(
                        currentDoctorModel: widget.currentDoctorModel,
                        homeDataModel: widget.homeDataModel,
                        status: _status,
                        query: _query,
                      ),
                      ReceivedTab(
                        currentDoctorModel: widget.currentDoctorModel,
                        homeDataModel: widget.homeDataModel,
                        status: _status,
                        query: _query,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ConsultationHeader extends StatelessWidget {
  final bool isDark;
  final Color scaffold;
  final Color primary;
  final Color muted;
  final int selectedIndex;
  final String myLabel;
  final String receivedLabel;
  final VoidCallback onBack;
  final ValueChanged<int> onTabChanged;

  /// "New consultation"; null leaves the button out.
  final VoidCallback? onNew;

  const _ConsultationHeader({
    required this.isDark,
    required this.scaffold,
    required this.primary,
    required this.muted,
    required this.selectedIndex,
    required this.myLabel,
    required this.receivedLabel,
    required this.onBack,
    required this.onTabChanged,
    this.onNew,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            HomeDashboardColors.header(isDark),
            scaffold,
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(14.w, 4.h, 14.w, 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Material(
                    color: isDark ? const Color(0xFF3A3337) : Colors.white,
                    shape: const CircleBorder(),
                    child: Semantics(
                      button: true,
                      label: context.tr('Back'),
                      child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onBack,
                      child: Container(
                        width: 36.w,
                        height: 36.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF463E42)
                                : HomeDashboardColors.border(isDark),
                          ),
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 16.sp,
                          color: HomeDashboardColors.title(isDark),
                        ),
                      ),
                    ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: PageFromLine(
                      color: HomeDashboardColors.subtitle(isDark),
                      child: Text(
                        context.tr(AppStrings.consultations),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          color: HomeDashboardColors.title(isDark),
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                  ),
                  if (onNew != null)
                    TextButton.icon(
                      key: const ValueKey('new-consultation'),
                      onPressed: onNew,
                      style: TextButton.styleFrom(
                        foregroundColor: primary,
                        minimumSize: const Size(48, 44),
                      ),
                      icon: Icon(Icons.add_comment_outlined, size: 18.sp),
                      label: Text(
                        context.tr('New consultation'),
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 8.h),
              Text(
                context.tr(AppStrings.reviewConsultationsSubtitle),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w500,
                  color: muted,
                ),
              ),
              SizedBox(height: 12.h),
              Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: HomeDashboardColors.cardBg(isDark),
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: HomeDashboardColors.border(isDark),
                  ),
                  boxShadow: isDark
                      ? null
                      : [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _TabChip(
                        isDark: isDark,
                        primary: primary,
                        label: myLabel,
                        icon: Icons.outbox_outlined,
                        selected: selectedIndex == 0,
                        onTap: () => onTabChanged(0),
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: _TabChip(
                        isDark: isDark,
                        primary: primary,
                        label: receivedLabel,
                        icon: Icons.inbox_outlined,
                        selected: selectedIndex == 1,
                        onTap: () => onTabChanged(1),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The search and Open / Closed, as on desktop.
class _SearchAndFilter extends StatelessWidget {
  const _SearchAndFilter({
    required this.isDark,
    required this.controller,
    required this.onChanged,
    required this.status,
    required this.onStatus,
  });

  final bool isDark;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ConsultationStatusFilter status;
  final ValueChanged<ConsultationStatusFilter> onStatus;

  @override
  Widget build(BuildContext context) {
    final muted = HomeDashboardColors.subtitle(isDark);
    OutlineInputBorder outline(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14.r),
      borderSide: BorderSide(color: color),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 4.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const ValueKey('consultation-search'),
            controller: controller,
            onChanged: onChanged,
            textInputAction: TextInputAction.search,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            style: TextStyle(
              fontSize: 13.sp,
              color: HomeDashboardColors.title(isDark),
            ),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: HomeDashboardColors.cardBg(isDark),
              hintText: context.tr(AppStrings.searchByPatientOrDoctor),
              hintStyle: TextStyle(fontSize: 12.sp, color: muted),
              prefixIcon: Icon(Icons.search_rounded, size: 20.sp, color: muted),
              contentPadding: EdgeInsets.symmetric(vertical: 11.h),
              enabledBorder: outline(HomeDashboardColors.border(isDark)),
              focusedBorder: outline(HomeDashboardColors.primary(isDark)),
            ),
          ),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (f, label) in const [
                (ConsultationStatusFilter.all, AppStrings.all),
                (ConsultationStatusFilter.open, 'consultation_open'),
                (ConsultationStatusFilter.closed, 'consultation_closed'),
              ])
                AppFilterPill(
                  key: ValueKey('consultation-filter-${f.name}'),
                  label: context.tr(label),
                  selected: status == f,
                  onTap: () => onStatus(f),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TabChip({
    required this.isDark,
    required this.primary,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
          decoration: BoxDecoration(
            color: selected
                ? primary.withOpacity(isDark ? 0.22 : 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(11.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15.sp,
                color: selected
                    ? primary
                    : HomeDashboardColors.subtitle(isDark),
              ),
              SizedBox(width: 5.w),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? (isDark ? Colors.white : primary)
                        : HomeDashboardColors.subtitle(isDark),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
