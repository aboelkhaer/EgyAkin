import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../data/research_me_api.dart';

/// "Show my name on the public contributors page". Hidden until (or unless)
/// it loads; saves at once and goes back if the save fails.
class ContributorOptInCard extends StatefulWidget {
  const ContributorOptInCard({super.key, required this.api, this.track});

  final ResearchMeApi api;
  final void Function(String event, Map<String, Object> props)? track;

  @override
  State<ContributorOptInCard> createState() => _ContributorOptInCardState();
}

class _ContributorOptInCardState extends State<ContributorOptInCard> {
  bool? _on;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final status = await widget.api.certificates();
      if (mounted) setState(() => _on = status.publicContributor);
    } catch (_) {
      // Hidden when the server has no contributors page yet.
    }
  }

  Future<void> _set(bool value) async {
    setState(() {
      _on = value;
      _saving = true;
    });
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.tr("Couldn't save. Try again.");
    try {
      await widget.api.setPublicContributor(value);
      (widget.track ?? (e, p) => unawaited(AppAnalytics.track(e, p)))(
        'contributor_opt_in',
        {'on': value},
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _on = !value);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failed)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final on = _on;
    if (on == null) return const SizedBox.shrink();
    final c = context.nl;
    final type = context.nlType;
    final label = context.tr('Show my name on the public contributors page');
    return NLCard(
      key: const ValueKey('visibility-contributor'),
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          const NLIconTile(Icons.groups_outlined, size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: type.label.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr(
                    'A public list of doctors who added cases. It works on its own, also when your public page is off.',
                  ),
                  style: type.small.copyWith(fontSize: 13, color: c.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            label: label,
            child: Switch.adaptive(
              key: const ValueKey('contributor-opt-in'),
              value: on,
              onChanged: _saving ? null : _set,
            ),
          ),
        ],
      ),
    );
  }
}
