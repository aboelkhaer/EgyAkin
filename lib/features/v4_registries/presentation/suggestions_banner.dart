import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/registries_api.dart';
import '../domain/registry_models.dart';

class SuggestionsState {
  const SuggestionsState({
    this.items = const [],
    this.loading = true,
    this.failed = false,
    this.busy = false,
  });

  final List<RegistrySuggestion> items;
  final bool loading;
  final bool failed;
  final bool busy;

  List<List<RegistrySuggestion>> get groups =>
      RegistrySuggestion.grouped(items);
}

/// Registry suggestions of one patient (spec 3.6). Suggestions are never
/// applied by the server; the doctor accepts or dismisses them.
class SuggestionsCubit extends Cubit<SuggestionsState> {
  SuggestionsCubit(
    this._api,
    this.patientId, {
    this.onChanged,
    void Function(String event, Map<String, Object> props)? track,
  }) : _track = track ?? ((_, _) {}),
       super(const SuggestionsState());

  final RegistriesApi _api;
  final String patientId;

  /// After an accept: the file reloads (registries and Journey).
  final VoidCallback? onChanged;
  final void Function(String event, Map<String, Object> props) _track;

  Future<void> load() async {
    try {
      final items = await _api.suggestions(patientId);
      if (!isClosed) emit(SuggestionsState(items: items, loading: false));
    } catch (_) {
      if (!isClosed) {
        emit(const SuggestionsState(loading: false, failed: true));
      }
    }
  }

  Future<void> accept(List<RegistrySuggestion> rows) =>
      _act(rows, accept: true);

  Future<void> dismiss(List<RegistrySuggestion> rows) =>
      _act(rows, accept: false);

  Future<void> _act(
    List<RegistrySuggestion> rows, {
    required bool accept,
  }) async {
    if (rows.isEmpty) return;
    emit(SuggestionsState(items: state.items, loading: false, busy: true));
    final ids = [for (final r in rows) r.id];
    try {
      final pending = accept
          ? await _api.accept(patientId, ids)
          : await _api.dismiss(patientId, ids);
      if (isClosed) return;
      // The server's pending list wins: an accept may add a new one
      // (e.g. the T stage after a transplant).
      emit(
        SuggestionsState(
          items:
              pending ??
              [
                for (final s in state.items)
                  if (!ids.contains(s.id)) s,
              ],
          loading: false,
        ),
      );
      for (final r in rows) {
        _track(accept ? 'suggestion_accepted' : 'suggestion_dismissed', {
          'kind': r.kind ?? '',
        });
        if (accept && r.population) {
          _track('population_confirmed', {'key': r.classificationKey ?? ''});
        }
      }
      if (accept) onChanged?.call();
    } catch (e) {
      if (!isClosed) {
        emit(SuggestionsState(items: state.items, loading: false));
        // 422 suggestion_stale: the case changed (e.g. dialysis open);
        // the list is read again so the old suggestion goes away.
        if (e is PatientApiException &&
            e.failure == PatientApiFailure.invalid) {
          await load();
        }
      }
      rethrow;
    }
  }
}

/// One banner per suggestion group, top of Overview: "Accept both" (or
/// "Accept"), "Choose…" for a group, "Dismiss". [fallback] shows while the
/// list can't load (the overview's own suggestion lines).
class SuggestionsBanner extends StatelessWidget {
  const SuggestionsBanner({super.key, this.canEdit = true, this.fallback});

  final bool canEdit;
  final Widget? fallback;

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } catch (e) {
      if (!context.mounted) return;
      // The server's own words when it refused (e.g. suggestion_stale).
      final message =
          e is PatientApiException &&
              e.failure == PatientApiFailure.invalid &&
              e.message != null
          ? e.message!
          : centersErrorText(context, e);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _choose(
    BuildContext context,
    List<RegistrySuggestion> group,
  ) async {
    final cubit = context.read<SuggestionsCubit>();
    final picked = await showCentersSheet<List<RegistrySuggestion>>(
      context,
      builder: (_) => _ChooseSheet(group: group),
    );
    if (picked == null || !context.mounted) return;
    await _run(context, () => cubit.accept(picked));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return BlocBuilder<SuggestionsCubit, SuggestionsState>(
      builder: (context, s) {
        if (s.loading) return const SizedBox.shrink();
        if (s.failed) return fallback ?? const SizedBox.shrink();
        final cubit = context.read<SuggestionsCubit>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final group in s.groups)
              Container(
                key: ValueKey('suggestion-${group.first.id}'),
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.infoFill,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: c.info.withValues(alpha: .18)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: c.info.withValues(alpha: .12),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(
                            group.every((r) => r.population)
                                ? Icons.groups_2_outlined
                                : Icons.lightbulb_outline_rounded,
                            size: 19,
                            color: c.info,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Spec 6.3: a suggested population group.
                              if (group.every((r) => r.population))
                                Text(
                                  context.tr('Suggested group'),
                                  key: ValueKey(
                                    'suggestion-population-${group.first.id}',
                                  ),
                                  style: type.small.copyWith(
                                    color: c.info,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              for (final row in group)
                                NLOwnText(
                                  row.message,
                                  style: type.small.copyWith(
                                    fontSize: 13.5,
                                    height: 1.4,
                                    fontWeight: FontWeight.w500,
                                    color: c.text,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (canEdit) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.end,
                        children: [
                          TextButton.icon(
                            key: ValueKey(
                              'suggestion-dismiss-${group.first.id}',
                            ),
                            onPressed: s.busy
                                ? null
                                : () =>
                                      _run(context, () => cubit.dismiss(group)),
                            style: TextButton.styleFrom(
                              foregroundColor: c.muted,
                            ),
                            icon: const Icon(Icons.close_rounded, size: 18),
                            label: Text(context.tr('Dismiss')),
                          ),
                          if (group.length > 1)
                            TextButton.icon(
                              key: ValueKey(
                                'suggestion-choose-${group.first.id}',
                              ),
                              onPressed: s.busy
                                  ? null
                                  : () => _choose(context, group),
                              style: TextButton.styleFrom(
                                foregroundColor: c.accent,
                              ),
                              icon: const Icon(
                                Icons.checklist_rounded,
                                size: 18,
                              ),
                              label: Text(context.tr('Choose…')),
                            ),
                          IntrinsicWidth(
                            child: NLPrimaryButton(
                              key: ValueKey(
                                'suggestion-accept-${group.first.id}',
                              ),
                              label: group.length > 1
                                  ? context.tr('Accept both')
                                  : group.single.population
                                  ? context.tr('Confirm')
                                  : context.tr('Accept'),
                              icon: Icons.check_rounded,
                              height: NewLookMetrics.denseButtonHeight,
                              fontSize: 14,
                              onPressed: s.busy
                                  ? null
                                  : () => _run(
                                      context,
                                      () => cubit.accept(group),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ChooseSheet extends StatefulWidget {
  const _ChooseSheet({required this.group});

  final List<RegistrySuggestion> group;

  @override
  State<_ChooseSheet> createState() => _ChooseSheetState();
}

class _ChooseSheetState extends State<_ChooseSheet> {
  late final Set<String> _on = {for (final s in widget.group) s.id};

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Choose what to accept'),
            style: type.label.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 8),
          for (final s in widget.group)
            NLOptionRow(
              key: ValueKey('suggestion-pick-${s.id}'),
              multiple: true,
              selected: _on.contains(s.id),
              onTap: () => setState(
                () => _on.contains(s.id) ? _on.remove(s.id) : _on.add(s.id),
              ),
              child: Text(
                s.label ?? s.message,
                style: type.small.copyWith(color: c.text),
              ),
            ),
          const SizedBox(height: 12),
          NLPrimaryButton(
            key: const ValueKey('suggestion-pick-save'),
            label: context.tr('Accept'),
            icon: Icons.check_rounded,
            onPressed: _on.isEmpty
                ? null
                : () => Navigator.of(context).pop([
                    for (final s in widget.group)
                      if (_on.contains(s.id)) s,
                  ]),
          ),
        ],
      ),
    );
  }
}
