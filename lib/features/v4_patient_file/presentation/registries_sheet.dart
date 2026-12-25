import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/center_tiles.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../../v4_patient_api/patient_api_models.dart' as v4;
import '../../v4_patient_api/patient_api_v4.dart';
import '../domain/patient_overview.dart';
import 'registry_names.dart';

/// The CKD stage of a patient on dialysis: the server sets and ends it with
/// HD and PD, so it is never picked by hand.
const _dialysisStage = 'ckd_g5d';
const _dialysisKeys = {'hd', 'pd'};

/// What the sheet changed. [warning] is a part that was not saved.
class RegistriesChange {
  const RegistriesChange({this.warning});

  final String? warning;
}

/// "Manage" on the Registries card: a new admission or registry, a new
/// stage, or the end of an episode. Pops with a [RegistriesChange] once
/// something was saved.
class RegistriesSheet extends StatefulWidget {
  const RegistriesSheet({
    super.key,
    required this.api,
    required this.overview,
    this.hasUnsavedAnswers = false,
    this.pickCenter,
    this.now,
  });

  final PatientApiV4 api;
  final PatientOverview overview;

  /// The Data tab holds answers that are not saved. A change here gives a
  /// registry another form, so they are saved first.
  final bool hasUnsavedAnswers;

  /// Null keeps the file's center.
  final Future<v4.Center?> Function(String? currentId)? pickCenter;
  final DateTime? now;

  @override
  State<RegistriesSheet> createState() => _RegistriesSheetState();
}

enum _Step { list, pick, add, stage, end }

class _RegistriesSheetState extends State<RegistriesSheet> {
  _Step _step = _Step.list;
  List<v4.ClassificationNode>? _tree;
  bool _treeFailed = false;
  bool _busy = false;
  String? _error;

  v4.ClassificationNode? _node;
  PatientEpisode? _episode;
  String? _stage;
  String _reason = '';
  late DateTime _date = _today;
  late v4.Center? _center = widget.overview.center;

  DateTime get _today {
    final n = widget.now ?? DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  List<PatientEpisode> get _episodes => widget.overview.episodes;

  @override
  void initState() {
    super.initState();
    unawaited(_loadTree());
  }

  Future<void> _loadTree() async {
    setState(() => _treeFailed = false);
    try {
      final tree = await widget.api.classifications();
      if (mounted) setState(() => _tree = tree);
    } catch (_) {
      if (mounted) setState(() => _treeFailed = true);
    }
  }

  PatientEpisode? _activeOf(String key) => _episodes
      .where((e) => e.isActive && e.classificationKey == key)
      .firstOrNull;

  bool get _onDialysis => _dialysisKeys.any((k) => _activeOf(k) != null);

  v4.ClassificationNode? _nodeOf(String? key) =>
      _tree?.where((n) => n.key == key).firstOrNull;

  /// The stages a doctor can pick.
  List<v4.ClassificationNode> _stagesOf(v4.ClassificationNode? node) => [
    for (final s in node?.children ?? const <v4.ClassificationNode>[])
      if (s.key != _dialysisStage) s,
  ];

  String get _lang => context.currentLocale?.languageCode ?? 'en';

  void _go(_Step step, {v4.ClassificationNode? node, PatientEpisode? on}) =>
      setState(() {
        _step = step;
        _node = node;
        _episode = on;
        _stage = null;
        _reason = '';
        _date = _today;
        _error = null;
      });

  static String _day(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final d = await showNLDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1950),
      lastDate: _today,
    );
    if (d != null && mounted) setState(() => _date = d);
  }

  Future<void> _pickCenter() async {
    final center = await widget.pickCenter!(_center?.id);
    if (center != null && mounted) setState(() => _center = center);
  }

  /// The server's words, when it said why.
  String _message(Object e) {
    if (e is PatientApiException) {
      final field = e.errors.values.expand((m) => m).join('\n');
      if (field.isNotEmpty) return field;
      if (e.message != null) return e.message!;
    }
    return centersErrorText(context, e);
  }

  Future<void> _save(Future<RegistriesChange> Function() send) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final change = await send();
      if (mounted) Navigator.of(context).pop(change);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _message(e);
      });
    }
  }

  Future<RegistriesChange> _add() async {
    final node = _node!;
    final id = widget.overview.id;
    final center = int.tryParse(_center?.id ?? '');
    final day = _day(_date);
    final added = await widget.api.addClassification(id, {
      'classification_key': node.key,
      'started_at': day,
      'center_id': ?center,
    });
    final stage = _stage;
    if (stage == null) return const RegistriesChange();
    try {
      await widget.api.addClassification(id, {
        'classification_key': stage,
        'started_at': day,
        'parent_episode_id': ?int.tryParse(added?.id ?? ''),
        'center_id': ?center,
      });
      return const RegistriesChange();
    } catch (e) {
      // The registry is in the file: say what is left.
      if (!mounted) return const RegistriesChange();
      return RegistriesChange(
        warning:
            '${context.tr('Added, but the stage was not saved.')} ${_message(e)}',
      );
    }
  }

  Future<RegistriesChange> _changeStage() async {
    await widget.api.addClassification(widget.overview.id, {
      'classification_key': _stage,
      'started_at': _day(_date),
      'parent_episode_id': ?int.tryParse(_episode!.id),
    });
    return const RegistriesChange();
  }

  Future<RegistriesChange> _end() async {
    await widget.api.updateClassification(widget.overview.id, _episode!.id, {
      'status': 'ended',
      'ended_at': _day(_date),
      'end_reason': _reason.trim(),
    });
    return const RegistriesChange();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return SingleChildScrollView(
      key: const ValueKey('registries-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            switch (_step) {
              _Step.list => context.tr('Registries'),
              _Step.pick => context.tr('Add a registry or admission'),
              _Step.add => _node!.nameFor(_lang),
              _Step.stage => _episode!.name,
              _Step.end => _episode!.name,
            },
            style: type.label.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 12),
          if (widget.hasUnsavedAnswers) ...[
            NLNotice(
              key: const ValueKey('registries-unsaved'),
              text: context.tr(
                'Some answers are not saved yet. Save them in the Data tab first, then change the registries.',
              ),
              kind: NLNoticeKind.warning,
              icon: Icons.warning_amber_rounded,
            ),
            const SizedBox(height: 12),
          ],
          if (_error != null) ...[
            NLNotice(
              key: const ValueKey('registries-error'),
              text: _error!,
              kind: NLNoticeKind.danger,
              icon: Icons.error_outline_rounded,
            ),
            const SizedBox(height: 12),
          ],
          ...switch (_step) {
            _Step.list => _list(context),
            _Step.pick => _pick(context),
            _Step.add => _addForm(context),
            _Step.stage => _stageForm(context),
            _Step.end => _endForm(context),
          },
        ],
      ),
    );
  }

  List<Widget> _treeState(BuildContext context) => [
    if (_treeFailed) ...[
      NLNotice(
        text: context.tr("Couldn't load. Try again."),
        kind: NLNoticeKind.warning,
        icon: Icons.warning_amber_rounded,
      ),
      const SizedBox(height: 8),
      NLSecondaryButton(
        key: const ValueKey('registries-retry'),
        icon: Icons.refresh_rounded,
        label: context.tr('Retry'),
        onPressed: _loadTree,
      ),
    ] else if (_tree == null)
      const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
  ];

  List<Widget> _list(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final active = _episodes.where((e) => e.isActive).toList();
    final can = !widget.hasUnsavedAnswers;
    return [
      if (active.isEmpty)
        Text(
          context.tr('No open registry.'),
          style: type.small.copyWith(color: c.muted),
        ),
      for (final (i, e) in active.indexed) ...[
        if (i > 0) Divider(height: 1, color: c.hairline),
        Padding(
          key: ValueKey('manage-episode-${e.id}'),
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                registryWithStage(context, _episodes, e),
                style: type.label.copyWith(color: c.text),
              ),
              if (e.startedAt != null)
                Text(
                  context
                      .tr('Since {date}')
                      .replaceAll(
                        '{date}',
                        context.nlDates().format(e.startedAt!),
                      ),
                  style: type.small.copyWith(color: c.muted),
                ),
              if (!e.endsByHand)
                Text(
                  context.tr('Ends with the final submit.'),
                  style: type.small.copyWith(color: c.muted),
                ),
              if (_dialysisHoldsStage(e))
                Text(
                  context.tr(
                    'On dialysis: the stage changes when dialysis ends.',
                  ),
                  key: ValueKey('stage-by-dialysis-${e.id}'),
                  style: type.small.copyWith(color: c.muted),
                ),
              Wrap(
                spacing: 4,
                children: [
                  if (_stagesOf(_nodeOf(e.classificationKey)).isNotEmpty &&
                      !_dialysisHoldsStage(e))
                    TextButton.icon(
                      key: ValueKey('episode-stage-${e.id}'),
                      onPressed: can ? () => _go(_Step.stage, on: e) : null,
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: Text(
                        context.tr(
                          e.stageKey == null ? 'Set the stage' : 'Change stage',
                        ),
                      ),
                    ),
                  if (e.endsByHand)
                    TextButton.icon(
                      key: ValueKey('episode-end-${e.id}'),
                      onPressed: can ? () => _go(_Step.end, on: e) : null,
                      icon: const Icon(Icons.event_busy_outlined, size: 18),
                      label: Text(context.tr('End')),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 8),
      ..._treeState(context),
      if (_tree != null)
        NLPrimaryButton(
          key: const ValueKey('registries-add'),
          icon: Icons.add_rounded,
          label: context.tr('Add a registry or admission'),
          arrow: false,
          onPressed: can ? () => _go(_Step.pick) : null,
        ),
    ];
  }

  /// G5D follows HD and PD while one of them is open.
  bool _dialysisHoldsStage(PatientEpisode e) =>
      e.stageKey == _dialysisStage && _onDialysis;

  List<Widget> _pick(BuildContext context) {
    final c = context.nl;
    return [
      // Pregnancy and the like sit inside a registry episode; the file
      // suggests them.
      for (final n in _tree ?? const <v4.ClassificationNode>[])
        if (n.kind != 'population')
          Builder(
            builder: (context) {
              final open = _activeOf(n.key);
              return ChoiceRow(
                key: ValueKey('registries-pick-${n.key}'),
                title: n.badge == null
                    ? n.nameFor(_lang)
                    : '${n.nameFor(_lang)} · ${n.badge}',
                detail: _pickDetail(context, n, open),
                selected: false,
                trailing: open == null
                    ? Icon(Icons.chevron_right_rounded, color: c.muted)
                    : null,
                onTap: open == null ? () => _go(_Step.add, node: n) : null,
              );
            },
          ),
      const SizedBox(height: 12),
      _backButton(context, _Step.list),
    ];
  }

  String? _pickDetail(
    BuildContext context,
    v4.ClassificationNode n,
    PatientEpisode? open,
  ) {
    if (open != null) {
      return context.tr(
        open.endsByHand
            ? 'Already open'
            : 'Already open. Submit it first to add a new admission.',
      );
    }
    final before = _episodes
        .where((e) => e.classificationKey == n.key)
        .map((e) => e.endedAt ?? e.submittedAt)
        .whereType<DateTime>();
    if (before.isEmpty) return null;
    final last = before.reduce((a, b) => a.isAfter(b) ? a : b);
    return context
        .tr('New admission. The last one ended on {date}.')
        .replaceAll('{date}', context.nlDates().format(last));
  }

  /// Registries and stages the server opens with this one.
  String? _alsoAdds(v4.ClassificationNode node) {
    final names = [
      for (final n in _tree ?? const <v4.ClassificationNode>[]) ...[
        if (node.implies.contains(n.key) && _activeOf(n.key) == null)
          n.nameFor(_lang),
        for (final s in n.children)
          if (node.implies.contains(s.key) &&
              _activeOf(n.key)?.stageKey != s.key)
            s.nameFor(_lang),
      ],
    ];
    return names.isEmpty ? null : names.join(', ');
  }

  /// The open episode whose current stage this registry replaces (HD moves
  /// CKD to G5D).
  PatientEpisode? _movesStageOf(v4.ClassificationNode node) {
    for (final n in _tree ?? const <v4.ClassificationNode>[]) {
      for (final s in n.children) {
        final open = _activeOf(n.key);
        if (node.implies.contains(s.key) &&
            open?.stageKey != null &&
            open!.stageKey != s.key) {
          return open;
        }
      }
    }
    return null;
  }

  List<Widget> _addForm(BuildContext context) {
    final node = _node!;
    final also = _alsoAdds(node);
    final moved = _movesStageOf(node);
    final center = _center;
    return [
      if (also != null) ...[
        NLNotice(
          text: context.tr('Also adds {names}').replaceAll('{names}', also),
          icon: Icons.info_outline_rounded,
        ),
        const SizedBox(height: 12),
      ],
      if (moved != null) ..._stageNote(context, moved),
      _dateField(context, 'Start date'),
      if (center != null || widget.pickCenter != null) ...[
        const SizedBox(height: 10),
        NLFieldLabel(context.tr('Case center')),
        const SizedBox(height: 8),
        PickBox.center(
          key: ValueKey('registries-center-${center?.id}'),
          center: center,
          language: _lang,
          empty: context.tr('Choose a center'),
          onTap: widget.pickCenter == null ? null : _pickCenter,
        ),
      ],
      ..._stageChoices(context, node, optional: true),
      ..._buttons(
        context,
        label: 'Add',
        onSave: () => _save(_add),
        back: _Step.pick,
      ),
    ];
  }

  List<Widget> _stageForm(BuildContext context) {
    final e = _episode!;
    return [
      if (e.stageKey != null) ..._stageNote(context, e),
      _dateField(context, 'Date'),
      ..._stageChoices(
        context,
        _nodeOf(e.classificationKey)!,
        current: e.stageKey,
      ),
      ..._buttons(
        context,
        label: 'Save',
        missing: _stage == null ? 'New stage' : null,
        onSave: () => _save(_changeStage),
        back: _Step.list,
      ),
    ];
  }

  List<Widget> _stageNote(BuildContext context, PatientEpisode e) => [
    NLNotice(
      key: const ValueKey('registries-stage-note'),
      text: context
          .tr(
            'What was filled in {name} so far stays in the file with stage {stage}. Its form starts again for the new stage.',
          )
          .replaceAll('{name}', e.name)
          .replaceAll('{stage}', e.stageLabel ?? '—'),
      icon: Icons.info_outline_rounded,
    ),
    const SizedBox(height: 12),
  ];

  List<Widget> _stageChoices(
    BuildContext context,
    v4.ClassificationNode node, {
    String? current,
    bool optional = false,
  }) {
    final stages = _stagesOf(node);
    if (stages.isEmpty) return const [];
    return [
      const SizedBox(height: 12),
      NLFieldLabel(
        context.tr(optional ? 'Stage (optional)' : 'New stage'),
        required: !optional,
        style: context.nlType.small.copyWith(color: context.nl.muted),
      ),
      for (final s in stages)
        ChoiceRow(
          key: ValueKey('registries-stage-${s.key}'),
          title: s.nameFor(_lang),
          detail: s.key == current ? context.tr('Current stage') : null,
          selected: _stage == s.key,
          onTap: () => setState(
            () => _stage = optional && _stage == s.key ? null : s.key,
          ),
        ),
    ];
  }

  List<Widget> _endForm(BuildContext context) => [
    _dateField(context, 'End date'),
    const SizedBox(height: 10),
    NLTextField(
      key: const ValueKey('registries-reason'),
      label: context.tr('Reason'),
      required: true,
      initialValue: '',
      onChanged: (v) => setState(() => _reason = v),
    ),
    const SizedBox(height: 8),
    Text(
      context.tr(
        'Its answers stay in the file. An ended registry cannot be opened again, only added as a new admission.',
      ),
      style: context.nlType.small.copyWith(color: context.nl.muted),
    ),
    ..._buttons(
      context,
      label: 'End',
      missing: _reason.trim().isEmpty ? 'Reason' : null,
      onSave: () => _save(_end),
      back: _Step.list,
    ),
  ];

  Widget _dateField(BuildContext context, String label) => NLTextField(
    key: ValueKey('registries-date-${_day(_date)}'),
    label: context.tr(label),
    initialValue: _day(_date),
    readOnly: true,
    ltr: true,
    onTap: _pickDate,
  );

  Widget _backButton(BuildContext context, _Step to) => NLSecondaryButton(
    key: const ValueKey('registries-back'),
    icon: Icons.arrow_back_rounded,
    label: context.tr('Back'),
    onPressed: _busy ? null : () => _go(to),
  );

  List<Widget> _buttons(
    BuildContext context, {
    required String label,
    required VoidCallback onSave,
    required _Step back,
    String? missing,
  }) => [
    const SizedBox(height: 16),
    NLMissingLine(
      padding: const EdgeInsets.only(bottom: 8),
      [if (missing != null) context.tr(missing)],
    ),
    Row(
      children: [
        Expanded(child: _backButton(context, back)),
        const SizedBox(width: 12),
        Expanded(
          child: NLPrimaryButton(
            key: const ValueKey('registries-save'),
            icon: Icons.check_rounded,
            label: context.tr(label),
            arrow: false,
            loading: _busy,
            onPressed: _busy || missing != null ? null : onSave,
          ),
        ),
      ],
    ),
  ];
}
