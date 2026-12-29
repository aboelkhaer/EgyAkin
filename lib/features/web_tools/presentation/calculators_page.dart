import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/widgets/profile_list_look.dart'
    show ProfileListCount, ProfileListHeader;
import 'package:egy_akin/features/v4_patient_file/presentation/widgets/patient_panel_parts.dart'
    show PatientPanel, panelGlass;

import '../../../exports.dart';
import '../data/web_tool_models.dart';
import '../data/web_tools_repository.dart';

/// Every calculator in one list: the app's own GFR calculator first, which
/// works without a connection, then the ones of the server under their groups.
class CalculatorsPage extends StatefulWidget {
  const CalculatorsPage({
    super.key,
    required this.onOpenGfr,
    required this.onOpen,
    this.fromPatient = false,
    this.repository,
  });

  final VoidCallback onOpenGfr;

  /// Opens one calculator of the server by its path.
  final void Function(String path, String title) onOpen;

  /// Opened from a patient's file: the GFR calculator starts with the
  /// patient's values.
  final bool fromPatient;

  /// For tests; the app's own by default.
  final WebToolsRepository? repository;

  /// The server's page of the same equations as the app's GFR calculator.
  static const String gfrKey = 'egfr-ckd-epi';

  static IconData iconOf(String key) => switch (key) {
    'cockcroft-gault' => Icons.medication_outlined,
    'kfre' => Icons.trending_up_rounded,
    'aki-stage' => Icons.stacked_line_chart_rounded,
    'albuminuria' => Icons.grid_on_rounded,
    'fractional-excretion' => Icons.water_drop_outlined,
    'anion-gap' => Icons.balance_rounded,
    'corrected-calcium' => Icons.science_outlined,
    'tsat' => Icons.bloodtype_outlined,
    'dialysis-adequacy' => Icons.sync_rounded,
    'uf-rate' => Icons.speed_rounded,
    'body-measures' => Icons.accessibility_new_rounded,
    _ => Icons.calculate_outlined,
  };

  @override
  State<CalculatorsPage> createState() => _CalculatorsPageState();
}

class _CalculatorsPageState extends State<CalculatorsPage> {
  List<SiteToolItem> _items = const [];
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var items = const <SiteToolItem>[];
    var failed = false;
    try {
      final repository = widget.repository ?? sl<WebToolsRepository>();
      final tools = await repository.siteTools();
      items = [
        for (final tool in tools)
          if (tool.key == 'calculators' && tool.canOpen)
            for (final item in tool.items)
              if (item.key != CalculatorsPage.gfrKey) item,
      ];
    } catch (_) {
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _items = items;
      _failed = failed;
      _loading = false;
    });
  }

  void _retry() {
    setState(() => _loading = true);
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.currentLocale?.languageCode;
    final c = context.nl;
    final groups = <String, List<SiteToolItem>>{};
    for (final item in _items) {
      (groups[item.group] ??= []).add(item);
    }
    final title = context.tr('Calculators');
    return NLPageScaffold(
      title: title,
      maxWidth: 720,
      phoneHeader: ProfileListHeader(
        title: title,
        maxWidth: 720,
        trailing: _loading || _failed
            ? null
            : ProfileListCount(
                icon: Icons.calculate_outlined,
                count: _items.length + 1,
              ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _GfrCard(
            key: const ValueKey('calculator-gfr'),
            title: context.tr(AppStrings.gfrCalculator),
            summary: context.tr(
              widget.fromPatient
                  ? "Opens with this patient's values"
                  : 'CKD-EPI, MDRD and Sobh, from creatinine or cystatin C',
            ),
            onTap: widget.onOpenGfr,
          ),
          if (_loading)
            const _CalculatorsLoading()
          else if (_failed) ...[
            const SizedBox(height: 16),
            NLNotice(
              text: context.tr(
                'The other calculators need the internet. Check the connection and try again.',
              ),
              kind: NLNoticeKind.warning,
              icon: Icons.wifi_off_rounded,
            ),
            const SizedBox(height: 12),
            NLSecondaryButton(
              key: const ValueKey('calculators-retry'),
              label: context.tr('Try again'),
              icon: Icons.refresh_rounded,
              onPressed: _retry,
            ),
          ] else
            for (final group in groups.values) ...[
              _GroupHead(
                group: group.first.group,
                title: group.first.groupFor(lang),
                count: group.length,
              ),
              HomeSurface(
                child: Column(
                  children: [
                    for (final (i, item) in group.indexed) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 70,
                          endIndent: 14,
                          color: c.hairline.withValues(alpha: .8),
                        ),
                      _CalculatorRow(
                        key: ValueKey('calculator-${item.key}'),
                        icon: CalculatorsPage.iconOf(item.key),
                        tone: _toneOf(c, item.group),
                        title: item.titleFor(lang),
                        summary: item.summaryFor(lang),
                        onTap: () =>
                            widget.onOpen(item.path, item.titleFor(lang)),
                      ),
                    ],
                  ],
                ),
              ),
            ],
        ],
      ),
    );
  }
}

Color _toneOf(NewLookColors c, String group) => switch (group) {
  'risk' => c.warning,
  'labs' => c.info,
  'dialysis' => c.isDark ? const Color(0xFFB69CFF) : const Color(0xFF6D3FC0),
  'body' => c.success,
  'research' => c.isDark ? const Color(0xFF5CCFD6) : const Color(0xFF0E7490),
  _ => c.accent,
};

IconData _groupIcon(String group) => switch (group) {
  'function' => Icons.water_drop_outlined,
  'risk' => Icons.insights_rounded,
  'labs' => Icons.science_outlined,
  'dialysis' => Icons.autorenew_rounded,
  'body' => Icons.monitor_weight_outlined,
  'research' => Icons.biotech_outlined,
  _ => Icons.calculate_outlined,
};

Color _inset(NewLookColors c) =>
    c.isDark ? c.text.withValues(alpha: .06) : c.background;

/// The app's own GFR calculator, first and foremost.
class _GfrCard extends StatelessWidget {
  const _GfrCard({
    super.key,
    required this.title,
    required this.summary,
    required this.onTap,
  });

  final String title;
  final String summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return HomePress(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: homeShadow(c, tint: c.primary),
        ),
        child: PatientPanel(
          borderRadius: BorderRadius.circular(22),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: c.paper,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.calculate_outlined,
                        size: 27,
                        color: NewLookColors.light.accent,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: type.heading2.copyWith(
                              fontSize: 17,
                              height: 1.3,
                              color: c.panelText,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            summary,
                            style: type.small.copyWith(
                              fontSize: 13,
                              height: 1.4,
                              color: c.panelMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: panelGlass(radius: 12),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: c.panelText,
                      ),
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

class _GroupHead extends StatelessWidget {
  const _GroupHead({
    required this.group,
    required this.title,
    required this.count,
  });

  final String group;
  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final tone = _toneOf(c, group);
    final fill = tone.withValues(alpha: c.isDark ? .16 : .1);
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 22, 2, 10),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(_groupIcon(group), size: 15, color: tone),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.label.copyWith(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              '$count',
              style: type.small.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: tone,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalculatorRow extends StatelessWidget {
  const _CalculatorRow({
    super.key,
    required this.icon,
    required this.tone,
    required this.title,
    required this.summary,
    required this.onTap,
  });

  final IconData icon;
  final Color tone;
  final String title;
  final String summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: c.isDark ? .16 : .09),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: tone.withValues(alpha: .14)),
              ),
              child: Icon(icon, size: 22, color: tone),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: type.label.copyWith(
                      fontSize: 14.5,
                      height: 1.3,
                      color: c.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      summary,
                      style: type.small.copyWith(
                        fontSize: 12.5,
                        height: 1.4,
                        color: c.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: _inset(c),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.chevron_right_rounded,
                size: 17,
                color: c.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalculatorsLoading extends StatelessWidget {
  const _CalculatorsLoading();

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    Widget bone(double width, double height, {double radius = 6}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: c.segmentTrack,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    return Semantics(
      label: context.tr('Loading'),
      child: Padding(
        padding: const EdgeInsets.only(top: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: bone(130, 16),
            ),
            const SizedBox(height: 14),
            HomeSurface(
              child: Shimmer.fromColors(
                baseColor: c.segmentTrack,
                highlightColor: c.isDark ? c.border : c.surface,
                child: Column(
                  children: [
                    for (var i = 0; i < 4; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        child: Row(
                          children: [
                            bone(44, 44, radius: 14),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  bone(i.isEven ? 150 : 120, 12),
                                  const SizedBox(height: 8),
                                  bone(200, 10),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
