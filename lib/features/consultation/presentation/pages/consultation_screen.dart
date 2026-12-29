import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/widgets/desktop/app_tabs.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/consultation_filter.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/desktop/desktop_consultations_view.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/new_consultation.dart';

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
        final c = isDark ? NewLookColors.dark : NewLookColors.light;

        return NewLookTheme(
          isDark: isDark,
          child: Scaffold(
            backgroundColor: c.background,
            body: Column(
              children: [
                _ConsultationHeader(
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
  final int selectedIndex;
  final String myLabel;
  final String receivedLabel;
  final VoidCallback onBack;
  final ValueChanged<int> onTabChanged;

  /// "New consultation"; null leaves the button out.
  final VoidCallback? onNew;

  const _ConsultationHeader({
    required this.selectedIndex,
    required this.myLabel,
    required this.receivedLabel,
    required this.onBack,
    required this.onTabChanged,
    this.onNew,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return NLWineHeader(
      title: context.tr(AppStrings.consultations),
      subtitle: context.tr(AppStrings.reviewConsultationsSubtitle),
      onBack: onBack,
      backTooltip: context.tr('Back'),
      actions: [
        if (onNew != null)
          TextButton.icon(
            key: const ValueKey('new-consultation'),
            onPressed: onNew,
            style: TextButton.styleFrom(
              foregroundColor: c.panelText,
              backgroundColor: Colors.white.withValues(alpha: .1),
              minimumSize: const Size(48, 40),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
                side: BorderSide(color: Colors.white.withValues(alpha: .13)),
              ),
            ),
            icon: const Icon(Icons.add_comment_outlined, size: 17),
            label: Text(
              context.tr('New consultation'),
              style: context.nlType.small.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: c.panelText,
              ),
            ),
          ),
      ],
      below: Container(
        padding: const EdgeInsets.all(4),
        decoration: nlWineGlass(radius: 16),
        child: Row(
          children: [
            Expanded(
              child: _TabChip(
                label: myLabel,
                icon: Icons.outbox_outlined,
                selected: selectedIndex == 0,
                onTap: () => onTabChanged(0),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: _TabChip(
                label: receivedLabel,
                icon: Icons.inbox_outlined,
                selected: selectedIndex == 1,
                onTap: () => onTabChanged(1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The search and Open / Closed, as on desktop.
class _SearchAndFilter extends StatelessWidget {
  const _SearchAndFilter({
    required this.controller,
    required this.onChanged,
    required this.status,
    required this.onStatus,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ConsultationStatusFilter status;
  final ValueChanged<ConsultationStatusFilter> onStatus;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    OutlineInputBorder outline(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const ValueKey('consultation-search'),
            controller: controller,
            onChanged: onChanged,
            textInputAction: TextInputAction.search,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            style: type.small.copyWith(color: c.text),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: c.surface,
              hintText: context.tr(AppStrings.searchByPatientOrDoctor),
              hintStyle: type.small.copyWith(fontSize: 13.5, color: c.muted),
              prefixIcon: Icon(Icons.search_rounded, size: 20, color: c.muted),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              enabledBorder: outline(c.hairline),
              focusedBorder: outline(context.nlFocus),
            ),
          ),
          const SizedBox(height: 10),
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
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TabChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final ink = selected ? c.paperText : c.panelMuted;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? c.paper : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: ink),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.nlType.small.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: ink,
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
