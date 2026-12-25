import 'package:egy_akin/app/shared/widgets/no_access_view.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../data/registries_api.dart';
import '../domain/registry_models.dart';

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
      final all = await _api.mine();
      // The ones this doctor leads come first.
      final items = [
        ...all.where((r) => r.isLead),
        ...all.where((r) => !r.isLead),
      ];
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
    this.onOpenStage,
    this.onAddPatient,
  });

  /// The button of a doctor with no case in any registry.
  final VoidCallback? onAddPatient;

  /// The patients list filtered by the registry.
  final ValueChanged<MyRegistry> onOpenRegistry;

  /// The same list on one recorded stage; null stands for "no stage".
  final void Function(MyRegistry registry, RegistryStageCount? stage)?
  onOpenStage;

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
            final closed = NoAccessView.ofAccount(context);
            if (closed != null) return closed;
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
                  icon: Icons.refresh_rounded,
                  label: context.tr('Retry'),
                  onPressed: context.read<MyRegistriesCubit>().load,
                ),
              ],
            );
          }
          // A lead sees the registry also before the first case of their own.
          if (s.items.every((r) => (r.cases ?? 0) == 0 && !r.isLead)) {
            return _empty(context, s.items);
          }
          List<String> names(bool inTrial) => [
            for (final r in s.items)
              if ((r.badge != null) == inTrial)
                r.nameFor(context.currentLocale?.languageCode ?? 'en'),
          ];
          final beta = names(true);
          final ready = names(false);
          // The shorter list of the two is the one named.
          final allBut = ready.isNotEmpty && ready.length < beta.length;
          // Said once, not on almost every card.
          final betaLine = beta.isEmpty
              ? null
              : Padding(
                  key: const ValueKey('registries-beta'),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    context
                        .tr(
                          allBut
                              ? 'All are still in trial except: {names}'
                              : 'Still in trial: {names}',
                        )
                        .replaceAll(
                          '{names}',
                          (allBut ? ready : beta).join(', '),
                        ),
                    style: type.small.copyWith(color: c.muted),
                  ),
                );
          if (context.isDesktopLayout) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?betaLine,
                NLCardGrid(
                  key: const ValueKey('registries-grid'),
                  children: [
                    for (final r in s.items)
                      RegistryCard(
                        registry: r,
                        onTap: () => onOpenRegistry(r),
                        onStage: onOpenStage == null
                            ? null
                            : (stage) => onOpenStage!(r, stage),
                        onLink: (path, kind) => onOpenLink(r, path, kind),
                      ),
                  ],
                ),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?betaLine,
              for (final r in s.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RegistryCard(
                    registry: r,
                    onTap: () => onOpenRegistry(r),
                    onStage: onOpenStage == null
                        ? null
                        : (stage) => onOpenStage!(r, stage),
                    onLink: (path, kind) => onOpenLink(r, path, kind),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// No case in any registry yet: how to start, and what each one is about.
  Widget _empty(BuildContext context, List<MyRegistry> items) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    return Column(
      key: const ValueKey('registries-empty'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        Icon(Icons.folder_open_outlined, size: 40, color: c.muted),
        const SizedBox(height: 10),
        Text(
          context.tr('Add a patient to a registry from the patient file'),
          textAlign: TextAlign.center,
          style: type.label.copyWith(color: c.text),
        ),
        if (onAddPatient != null) ...[
          const SizedBox(height: 16),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: NLPrimaryButton(
                key: const ValueKey('registries-add-patient'),
                label: context.tr('Add a patient'),
                icon: Icons.person_add_alt_1_outlined,
                arrow: false,
                onPressed: onAddPatient,
              ),
            ),
          ),
        ],
        if (items.isNotEmpty) ...[
          const SizedBox(height: 28),
          NLCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.tr('The registries'),
                  style: type.label.copyWith(
                    color: c.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                for (final r in items)
                  _AboutRow(
                    key: ValueKey('registry-read-${r.key}'),
                    name: r.nameFor(lang),
                    onTap: () => onOpenLink(r, r.about, 'about'),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The name of a registry that opens what it is about.
class _AboutRow extends StatelessWidget {
  const _AboutRow({super.key, required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: NewLookMetrics.minTap + 4),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: c.hairline)),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline_rounded, size: 20, color: c.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                name,
                style: context.nlType.body.copyWith(color: c.text),
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.muted),
          ],
        ),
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
    this.onStage,
  });

  final MyRegistry registry;
  final VoidCallback onTap;
  final void Function(String path, String kind) onLink;

  /// The registry's patients on one stage, or on none (null).
  final ValueChanged<RegistryStageCount?>? onStage;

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
    // The list can be asked for a missing stage only where stages are of CKD.
    final noStage = r.key == 'ckd' ? r.withoutStage ?? 0 : 0;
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
                // The numbers stand on one line, however long their names.
                crossAxisAlignment: CrossAxisAlignment.start,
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
            if (r.byStage.any((st) => st.count > 0) || noStage > 0) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final st in r.byStage)
                    if (st.count > 0)
                      _StagePill(
                        key: ValueKey('registry-stage-${r.key}-${st.key}'),
                        label: '${st.label} · ${st.count}',
                        onTap: onStage == null ? null : () => onStage!(st),
                      ),
                  if (noStage > 0)
                    _StagePill(
                      key: ValueKey('registry-stage-${r.key}-none'),
                      label: '${context.tr('No stage')} · $noStage',
                      onTap: onStage == null ? null : () => onStage!(null),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              children: [
                NLLink(
                  key: ValueKey('registry-open-${r.key}'),
                  icon: Icons.format_list_bulleted_rounded,
                  label: context.tr('Open list'),
                  onTap: onTap,
                ),
                NLLink(
                  key: ValueKey('registry-about-${r.key}'),
                  icon: Icons.info_outline_rounded,
                  label: context.tr('About this registry'),
                  onTap: () => _link(r.about, 'about'),
                ),
                if (r.isLead)
                  NLLink(
                    key: ValueKey('registry-manage-${r.key}'),
                    icon: Icons.settings_outlined,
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

/// "G4 · 2": opens the registry's list on that stage.
class _StagePill extends StatelessWidget {
  const _StagePill({super.key, required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      button: onTap != null,
      child: Material(
        color: c.segmentTrack,
        borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: context.nlType.small.copyWith(
                    fontSize: 12,
                    color: c.text,
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 2),
                  Icon(Icons.chevron_right_rounded, size: 14, color: c.muted),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
