import 'package:egy_akin/app/theme/new_look/new_look.dart';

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
    final groups = <String, List<SiteToolItem>>{};
    for (final item in _items) {
      (groups[item.group] ??= []).add(item);
    }
    return NLPageScaffold(
      title: context.tr('Calculators'),
      maxWidth: 720,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLCard(
            padding: EdgeInsets.zero,
            child: _CalculatorRow(
              key: const ValueKey('calculator-gfr'),
              icon: Icons.calculate_outlined,
              title: context.tr(AppStrings.gfrCalculator),
              summary: context.tr(
                widget.fromPatient
                    ? "Opens with this patient's values"
                    : 'CKD-EPI, MDRD and Sobh, from creatinine or cystatin C',
              ),
              onTap: widget.onOpenGfr,
            ),
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator()),
            )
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
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
                child: Semantics(
                  header: true,
                  child: Text(
                    group.first.groupFor(lang),
                    style: context.nlType.label.copyWith(
                      color: context.nl.muted,
                    ),
                  ),
                ),
              ),
              NLCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final (i, item) in group.indexed) ...[
                      if (i > 0) Divider(height: 1, color: context.nl.hairline),
                      _CalculatorRow(
                        key: ValueKey('calculator-${item.key}'),
                        icon: CalculatorsPage.iconOf(item.key),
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

class _CalculatorRow extends StatelessWidget {
  const _CalculatorRow({
    super.key,
    required this.icon,
    required this.title,
    required this.summary,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 24, color: c.accent),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: type.body.copyWith(
                        color: c.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (summary.isNotEmpty)
                      Text(summary, style: type.small.copyWith(color: c.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, size: 20, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }
}
