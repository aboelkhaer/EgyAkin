import '../../../exports.dart';
import '../data/web_tool_models.dart';
import '../data/web_tools_repository.dart';

/// Reads the tool pages once and gives [builder] those of [keys] that this
/// doctor may open, in the order of [keys]. Empty while it loads and when it
/// fails: a door that does not open is not shown.
class SiteToolsLoader extends StatefulWidget {
  const SiteToolsLoader({
    super.key,
    required this.keys,
    required this.builder,
    this.repository,
  });

  final List<String> keys;
  final Widget Function(BuildContext context, List<SiteTool> tools) builder;

  /// The tools the More page lists. The calculators have their own row there.
  static const moreKeys = [
    'research',
    'registries',
    'clinical-review',
    'research-feed',
  ];

  /// For tests; the app's own by default.
  final WebToolsRepository? repository;

  /// What a tool's row and button show.
  static IconData iconOf(String key) => switch (key) {
    'research' => Icons.science_outlined,
    'registries' => Icons.folder_shared_outlined,
    'clinical-review' => Icons.fact_check_outlined,
    'research-feed' => Icons.newspaper_rounded,
    'calculators' => Icons.calculate_outlined,
    'my-cases-due' => Icons.event_available_outlined,
    _ => Icons.widgets_outlined,
  };

  @override
  State<SiteToolsLoader> createState() => _SiteToolsLoaderState();
}

class _SiteToolsLoaderState extends State<SiteToolsLoader> {
  List<SiteTool> _tools = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final repository = widget.repository ?? sl<WebToolsRepository>();
      final all = await repository.siteTools();
      if (!mounted) return;
      setState(
        () => _tools = [
          for (final key in widget.keys)
            for (final tool in all)
              if (tool.key == key && tool.canOpen) tool,
        ],
      );
    } catch (_) {
      // The rest of the page works without them.
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _tools);
}
