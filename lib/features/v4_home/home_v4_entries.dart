import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../exports.dart';

/// A v4 entry added to today's home Tools section (spec 2.1, P2-F6). The
/// home, its tiles, the bottom bar and the sidebar stay as they are.
class HomeV4Entry {
  const HomeV4Entry({
    required this.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.count,
    this.hint,
  });

  /// Analytics value of `home_tile_opened`, e.g. `find_patient`.
  final String key;
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  /// Shown as a small badge when above zero.
  final int? count;

  /// A muted hint in place of a count (e.g. "Join first").
  final String? hint;

  void open() {
    unawaited(AppAnalytics.track('home_tile_opened', {'tile': key}));
    onTap();
  }
}

/// The v4 entries, in order. Null callbacks leave their entry out (a
/// screen that is not built yet never shows).
List<HomeV4Entry> homeV4Entries(
  BuildContext context, {
  required VoidCallback onFindPatient,
  VoidCallback? onFollowUpDue,
  int? followUpDueCount,
  VoidCallback? onMyRegistries,
  int? registriesCount,
  VoidCallback? onResearch,
  String? researchHint,
}) => [
  HomeV4Entry(
    key: 'find_patient',
    label: context.tr('Find patient'),
    icon: Icons.person_search_outlined,
    onTap: onFindPatient,
  ),
  if (onMyRegistries != null)
    HomeV4Entry(
      key: 'my_registries',
      label: context.tr('My registries'),
      icon: Icons.folder_special_outlined,
      onTap: onMyRegistries,
      count: registriesCount,
    ),
  if (onFollowUpDue != null)
    HomeV4Entry(
      key: 'follow_up_due',
      label: context.tr('Follow-up due'),
      icon: Icons.event_repeat_rounded,
      onTap: onFollowUpDue,
      count: followUpDueCount,
    ),
  if (onResearch != null)
    HomeV4Entry(
      key: 'research',
      label: context.tr('Research'),
      icon: Icons.science_outlined,
      onTap: onResearch,
      hint: researchHint,
    ),
];

/// Count badge on an entry's icon.
class HomeEntryBadge extends StatelessWidget {
  const HomeEntryBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      constraints: const BoxConstraints(minWidth: 18),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: c.accent,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Desktop: the same entries as one row above the attention list, sharing
/// its width (they wrap only when each would be narrower than 170px).
class DesktopHomeToolsRow extends StatelessWidget {
  const DesktopHomeToolsRow({super.key, required this.entries});

  final List<HomeV4Entry> entries;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 12.0;
        final n = entries.isEmpty ? 1 : entries.length;
        final share = box.maxWidth.isFinite
            ? ((box.maxWidth - gap * (n - 1)) / n).floorToDouble()
            : 0.0;
        final width = share >= 170 ? share : 220.0;
        return _tiles(context, c, type, width, gap);
      },
    );
  }

  Widget _tiles(
    BuildContext context,
    NewLookColors c,
    NewLookType type,
    double width,
    double gap,
  ) {
    return Wrap(
      key: const ValueKey('desktop-home-v4-tools'),
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final e in entries)
          SizedBox(
            width: width,
            child: Material(
              color: c.surface,
              borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
              child: InkWell(
                key: ValueKey('home-entry-${e.key}'),
                onTap: e.open,
                borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
                child: Container(
                  // One height for the row, also when a label takes two lines.
                  constraints: const BoxConstraints(minHeight: 72),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      NewLookMetrics.cardRadius,
                    ),
                    border: Border.all(color: c.hairline),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: c.segmentTrack,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(e.icon, size: 20, color: c.accent),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: type.label.copyWith(
                                fontWeight: FontWeight.w600,
                                color: c.text,
                              ),
                            ),
                            if (e.hint != null)
                              Text(
                                e.hint!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: type.small.copyWith(
                                  fontSize: 12,
                                  color: c.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if ((e.count ?? 0) > 0) HomeEntryBadge(count: e.count!),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
