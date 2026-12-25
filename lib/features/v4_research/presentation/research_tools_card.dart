import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../web_tools/data/web_tool_models.dart';
import '../../web_tools/data/web_tools_repository.dart';
import '../../web_tools/presentation/site_tools_loader.dart';

/// Opens a tool page at [path], under [title].
typedef OpenToolPage = void Function(String path, String title);

/// The doors to the research pages on top of My research: start a study,
/// choose a group of patients, compare two, ask for data; then the pages of
/// the committee, a registry's lead and the medical reviewer, each only for
/// those it is open to, with how many things wait for them.
class ResearchToolsCard extends StatelessWidget {
  const ResearchToolsCard({super.key, required this.onOpen, this.repository});

  final OpenToolPage onOpen;
  final WebToolsRepository? repository;

  static const _actions = [
    ('New study', Icons.add_rounded, '/studies/build', 'new-study'),
    ('Groups of patients', Icons.groups_outlined, '/cohorts', 'cohorts'),
    ('Compare', Icons.compare_arrows_rounded, '/compare', 'compare'),
    ('Ask for data', Icons.lock_open_rounded, '/access', 'access'),
  ];

  @override
  Widget build(BuildContext context) => SiteToolsLoader(
    repository: repository,
    keys: const ['research', 'registries', 'clinical-review', 'research-feed'],
    builder: (context, tools) {
      if (tools.isEmpty) return const SizedBox.shrink();
      final research = tools.where((t) => t.key == 'research').firstOrNull;
      return NLCard(
        key: const ValueKey('research-tools'),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (research != null) _buttons(context, research.path),
            for (final t in tools)
              if (t.key != 'research')
                ToolLine(tool: t, onTap: () => _open(context, t))
              else
                ToolLine(
                  tool: t,
                  // The committee's page lists what waits for it; the others'
                  // lists their studies and requests.
                  title: context.tr('Studies and requests'),
                  onTap: () => _open(context, t),
                ),
          ],
        ),
      );
    },
  );

  void _open(BuildContext context, SiteTool t) =>
      onOpen(t.path, t.titleFor(context.currentLocale?.languageCode));

  Widget _buttons(BuildContext context, String base) => LayoutBuilder(
    builder: (context, box) {
      final perRow = box.maxWidth >= 760 ? 4 : 2;
      const gap = 10.0;
      final width = (box.maxWidth - gap * (perRow - 1)) / perRow;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (label, icon, path, key) in _actions)
              SizedBox(
                width: width.floorToDouble(),
                child: _ToolButton(
                  key: ValueKey('research-tool-$key'),
                  label: context.tr(label),
                  icon: icon,
                  onTap: () => onOpen('$base$path', context.tr(label)),
                ),
              ),
          ],
        ),
      );
    },
  );
}

/// A square button: its icon over a name that may take two lines.
class _ToolButton extends StatelessWidget {
  const _ToolButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      button: true,
      child: Material(
        color: c.field,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NewLookMetrics.radius),
          side: BorderSide(color: c.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 84),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 22, color: c.accent),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.nlType.label.copyWith(
                      fontSize: 14,
                      color: c.text,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A tool page as a line: icon, name, how many things wait, arrow.
class ToolLine extends StatelessWidget {
  const ToolLine({
    super.key,
    required this.tool,
    required this.onTap,
    this.title,
  });

  final SiteTool tool;
  final VoidCallback onTap;

  /// Another name than the tool's own.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final waiting = tool.waiting ?? 0;
    return InkWell(
      key: ValueKey('tool-line-${tool.key}'),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: NewLookMetrics.minTap),
        child: Row(
          children: [
            Icon(SiteToolsLoader.iconOf(tool.key), size: 20, color: c.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title ?? tool.titleFor(context.currentLocale?.languageCode),
                style: type.body.copyWith(color: c.text),
              ),
            ),
            if (waiting > 0)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 4),
                child: NLBadge(
                  key: ValueKey('tool-waiting-${tool.key}'),
                  label: context
                      .tr('{n} waiting')
                      .replaceAll('{n}', '$waiting'),
                ),
              ),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.muted),
          ],
        ),
      ),
    );
  }
}
