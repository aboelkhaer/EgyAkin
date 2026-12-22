import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../data/registries_api.dart';
import '../domain/registry_models.dart';
import 'registry_badge.dart';

class MyRegistriesState {
  const MyRegistriesState({
    this.items = const [],
    this.loading = true,
    this.failed = false,
  });

  final List<MyRegistry> items;
  final bool loading;
  final bool failed;
}

class MyRegistriesCubit extends Cubit<MyRegistriesState> {
  MyRegistriesCubit(this._api) : super(const MyRegistriesState());

  final RegistriesApi _api;

  Future<void> load() async {
    emit(const MyRegistriesState());
    try {
      final items = await _api.mine();
      if (!isClosed) emit(MyRegistriesState(items: items, loading: false));
    } catch (_) {
      if (!isClosed) {
        emit(const MyRegistriesState(loading: false, failed: true));
      }
    }
  }
}

/// My registries (spec 3.5): a card per registry with its numbers, stage
/// chips and the About / Manage links.
class MyRegistriesScreen extends StatelessWidget {
  const MyRegistriesScreen({
    super.key,
    required this.onOpenRegistry,
    required this.onOpenLink,
  });

  /// The patients list filtered by the registry.
  final ValueChanged<MyRegistry> onOpenRegistry;

  /// A tool page path (About or Manage).
  final void Function(MyRegistry registry, String path, String kind) onOpenLink;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return NLPageScaffold(
      title: context.tr('My registries'),
      maxWidth: 760,
      desktopMaxWidth: ContentWidth.dashboard,
      child: BlocBuilder<MyRegistriesCubit, MyRegistriesState>(
        builder: (context, s) {
          if (s.loading) {
            return Column(
              key: const ValueKey('registries-skeleton'),
              children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    height: 120,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: c.segmentTrack,
                      borderRadius: BorderRadius.circular(
                        NewLookMetrics.cardRadius,
                      ),
                    ),
                  ),
              ],
            );
          }
          if (s.failed) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NLNotice(
                  text: context.tr("Couldn't load. Try again."),
                  kind: NLNoticeKind.warning,
                  icon: Icons.warning_amber_rounded,
                ),
                const SizedBox(height: 12),
                NLSecondaryButton(
                  key: const ValueKey('registries-retry'),
                  label: context.tr('Retry'),
                  onPressed: context.read<MyRegistriesCubit>().load,
                ),
              ],
            );
          }
          if (s.items.every((r) => (r.cases ?? 0) == 0)) {
            return Padding(
              key: const ValueKey('registries-empty'),
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Icon(Icons.folder_open_outlined, size: 40, color: c.muted),
                  const SizedBox(height: 10),
                  Text(
                    context.tr(
                      'Add a patient to a registry from the patient file',
                    ),
                    textAlign: TextAlign.center,
                    style: type.label.copyWith(color: c.text),
                  ),
                ],
              ),
            );
          }
          if (context.isDesktopLayout) {
            return NLCardGrid(
              key: const ValueKey('registries-grid'),
              children: [
                for (final r in s.items)
                  RegistryCard(
                    registry: r,
                    onTap: () => onOpenRegistry(r),
                    onLink: (path, kind) => onOpenLink(r, path, kind),
                  ),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final r in s.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RegistryCard(
                    registry: r,
                    onTap: () => onOpenRegistry(r),
                    onLink: (path, kind) => onOpenLink(r, path, kind),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class RegistryCard extends StatelessWidget {
  const RegistryCard({
    super.key,
    required this.registry,
    required this.onTap,
    required this.onLink,
  });

  final MyRegistry registry;
  final VoidCallback onTap;
  final void Function(String path, String kind) onLink;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final r = registry;
    final numbers = [
      (context.tr('Cases'), r.cases),
      (context.tr('Minimum reached'), r.minimumComplete),
      (context.tr('Suggestions'), r.pendingSuggestions),
      (context.tr('Events this month'), r.eventsThisMonth),
    ].where((n) => n.$2 != null).toList();
    return InkWell(
      key: ValueKey('registry-card-${r.key}'),
      borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
      onTap: onTap,
      child: NLCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  r.nameFor(lang),
                  style: type.label.copyWith(
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
                if (r.badge != null) RegistryBadge(label: r.badge!),
                if (r.isLead)
                  Container(
                    key: ValueKey('registry-lead-${r.key}'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: c.successFill,
                      borderRadius: BorderRadius.circular(
                        NewLookMetrics.pillRadius,
                      ),
                    ),
                    child: Text(
                      context.tr('You lead it'),
                      style: type.small.copyWith(
                        fontSize: 11,
                        color: c.success,
                      ),
                    ),
                  ),
              ],
            ),
            if (numbers.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final (label, value) in numbers)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$value',
                            style: type.label.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: c.text,
                            ),
                          ),
                          Text(
                            label,
                            maxLines: 2,
                            style: type.small.copyWith(
                              fontSize: 11,
                              color: c.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
            if (r.byStage.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final st in r.byStage)
                    Container(
                      key: ValueKey('registry-stage-${r.key}-${st.key}'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: c.segmentTrack,
                        borderRadius: BorderRadius.circular(
                          NewLookMetrics.pillRadius,
                        ),
                      ),
                      child: Text(
                        '${st.label} · ${st.count}',
                        style: type.small.copyWith(fontSize: 12, color: c.text),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              children: [
                NLLink(
                  key: ValueKey('registry-about-${r.key}'),
                  label: context.tr('About this registry'),
                  onTap: () => _link(r.about, 'about'),
                ),
                if (r.isLead)
                  NLLink(
                    key: ValueKey('registry-manage-${r.key}'),
                    label: context.tr('Manage registry'),
                    onTap: () => _link(r.manage, 'manage'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _link(String path, String kind) {
    unawaited(AppAnalytics.track('registry_link_opened', {'kind': kind}));
    onLink(path, kind);
  }
}
