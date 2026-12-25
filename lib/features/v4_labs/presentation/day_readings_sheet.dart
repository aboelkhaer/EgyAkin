import 'package:egy_akin/app/shared/widgets/leave_guard.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart'
    show ChoiceRow, centersErrorText, showCentersSheet;
import '../../v4_form/domain/number_normalizer.dart';
import '../../v4_form/domain/question_search.dart';
import '../../v4_form/domain/reading_moment.dart';
import '../../v4_form/presentation/widgets/reading_fields.dart';
import '../../v4_form/presentation/widgets/smart_number_field.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../../v4_patient_api/patient_api_models.dart' show Observation;
import '../domain/lab_table.dart';

/// Saves the readings of one day: `observed_at`, `episode_id?`, `readings`.
typedef DaySaver =
    Future<List<Observation>> Function(Map<String, dynamic> body);

/// The results of one day on one page: a lab sheet, or a dialysis session.
/// The day is asked once and each lab has its own box. True once saved.
Future<bool?> showDayReadingsSheet(
  BuildContext context, {
  required String title,
  required List<LabRow> labs,
  required DaySaver save,
  List<LabRow> more = const [],
  List<({String id, String name})> episodes = const [],
  String? patientName,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final savedText = context.tr('Saved');
  final saved = await showCentersSheet<List<Observation>>(
    context,
    builder: (_) => DayReadingsSheet(
      title: title,
      labs: labs,
      more: more,
      episodes: episodes,
      patientName: patientName,
      save: save,
    ),
  );
  if (saved == null) return null;
  messenger?.showSnackBar(
    SnackBar(
      content: Text(
        [
          savedText,
          ...saved.map((o) => o.warning).nonNulls.toSet().take(2),
        ].join('. '),
      ),
    ),
  );
  return true;
}

class DayReadingsSheet extends StatefulWidget {
  const DayReadingsSheet({
    super.key,
    required this.title,
    required this.labs,
    required this.save,
    this.more = const [],
    this.episodes = const [],
    this.patientName,
  });

  final String title;

  /// Whose results these are, under the title.
  final String? patientName;

  /// The boxes shown at once.
  final List<LabRow> labs;

  /// The other labs, one press away.
  final List<LabRow> more;

  /// The open registries, when there is more than one to save in.
  final List<({String id, String name})> episodes;
  final DaySaver save;

  @override
  State<DayReadingsSheet> createState() => _DayReadingsSheetState();
}

class _DayReadingsSheetState extends State<DayReadingsSheet> {
  ReadingMoment _moment = ReadingMoment.today();
  late String? _episodeId = widget.episodes.firstOrNull?.id;

  /// What is typed, by lab key.
  final Map<String, ({String text, String? unit})> _typed = {};

  /// What the server refused, by lab key.
  Map<String, String> _refused = {};
  final List<LabRow> _added = [];
  String _search = '';
  bool _searching = false;
  bool _saving = false;
  String? _error;

  bool get _asksEpisode => widget.episodes.length > 1;

  /// A lab is saved in a registry whose form asks for it.
  bool _fits(LabRow r) =>
      !_asksEpisode ||
      r.episodeIds.isEmpty ||
      r.episodeIds.contains(_episodeId);

  List<LabRow> get _shown => [
    for (final r in [...widget.labs, ..._added])
      if (_fits(r)) r,
  ];

  /// The labs with a number typed beside them.
  List<LabRow> get _filled => [
    for (final r in _shown)
      if ((_typed[r.key]?.text.trim() ?? '').isNotEmpty) r,
  ];

  bool get _allNumbers => _filled.every(
    (r) => NumberNormalizer.isReading(_typed[r.key]!.text.trim()),
  );

  Future<void> _save() async {
    final rows = _filled;
    if (_saving || rows.isEmpty || !_allNumbers) return;
    final navigator = Navigator.of(context);
    setState(() {
      _saving = true;
      _error = null;
      _refused = {};
    });
    try {
      final saved = await widget.save({
        'observed_at': _moment.stamp,
        if (_asksEpisode) 'episode_id': ?_episodeId,
        'readings': [
          for (final r in rows)
            {
              'question_id': r.questionId,
              'value': _typed[r.key]!.text.trim(),
              'unit': ?_typed[r.key]!.unit,
            },
        ],
      });
      if (!mounted) return;
      // Saved: nothing is left to lose behind the question on leaving.
      setState(_typed.clear);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (navigator.mounted) navigator.pop(saved);
      });
    } catch (e) {
      if (!mounted) return;
      final errors = e is PatientApiException
          ? e.errors
          : const <String, List<String>>{};
      final refused = <String, String>{};
      for (final (i, r) in rows.indexed) {
        final own = errors.entries
            .where(
              (x) => x.key == 'readings.$i' || x.key.startsWith('readings.$i.'),
            )
            .expand((x) => x.value)
            .firstOrNull;
        if (own != null) refused[r.key] = own;
      }
      setState(() {
        _saving = false;
        _refused = refused;
        _error = refused.isNotEmpty
            ? context.tr('Nothing is saved yet. Check the marked values.')
            : (e is PatientApiException ? e.message : null) ??
                  centersErrorText(context, e);
      });
    }
  }

  Widget _box(LabRow r) => SmartNumberField(
    key: ValueKey('day-value-${r.key}'),
    questionId: 'day-${r.key}',
    label: r.nameWithoutUnit,
    range: r.range,
    units: r.units,
    initialValue: _typed[r.key]?.text,
    unit: _typed[r.key]?.unit,
    enabled: !_saving,
    serverMessage: _refused[r.key],
    serverRefused: true,
    onEntry: (text, unit) => setState(() {
      _typed[r.key] = (text: text, unit: unit);
      _refused.remove(r.key);
      _error = null;
    }),
  );

  /// The boxes, two beside each other where they fit.
  Widget _boxes() => LayoutBuilder(
    builder: (context, box) {
      const gap = 16.0;
      final two = box.maxWidth >= 460;
      final width = two ? (box.maxWidth - gap) / 2 : box.maxWidth;
      return Wrap(
        spacing: gap,
        runSpacing: 14,
        children: [
          for (final r in _shown) SizedBox(width: width, child: _box(r)),
        ],
      );
    },
  );

  Widget _moreLabs(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final left = widget.more
        .where((r) => _fits(r) && !_added.contains(r))
        .toList();
    if (left.isEmpty) return const SizedBox.shrink();
    if (!_searching) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: NLLink(
          key: const ValueKey('day-more'),
          icon: Icons.add_rounded,
          label: context.tr('Add another lab'),
          onTap: () => setState(() => _searching = true),
        ),
      );
    }
    final search = QuestionSearch(_search);
    final found = search.pick(left, (r) => r.matchFor(search)).take(8);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NLTextField(
          key: const ValueKey('day-search'),
          label: context.tr('Search'),
          hint: context.tr('Lab name'),
          autofocus: true,
          onChanged: (v) => setState(() => _search = v),
          suffixIcon: const Icon(Icons.search_rounded, size: 20),
        ),
        for (final r in found)
          InkWell(
            key: ValueKey('day-add-${r.key}'),
            onTap: () => setState(() {
              _added.add(r);
              _search = '';
              _searching = false;
            }),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: NLOwnText(
                r.nameWithoutUnit,
                style: type.small.copyWith(color: c.text),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return LeaveGuard(
      unsaved: _filled.isNotEmpty,
      message: context.tr('The values you typed are not saved.'),
      child: Column(
        key: const ValueKey('day-readings-sheet'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.title,
                    style: type.label.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                  if (widget.patientName case final name?)
                    NLOwnText(
                      name,
                      key: const ValueKey('day-patient'),
                      style: type.small.copyWith(color: c.muted),
                    ),
                  const SizedBox(height: 12),
                  ReadingMomentFields(
                    moment: _moment,
                    enabled: !_saving,
                    onChanged: (at) => setState(() => _moment = at),
                  ),
                  if (_asksEpisode) ...[
                    const SizedBox(height: 12),
                    NLFieldLabel(
                      context.tr('Which episode is this reading for?'),
                      required: true,
                      style: type.small.copyWith(color: c.muted),
                    ),
                    for (final e in widget.episodes)
                      ChoiceRow(
                        key: ValueKey('day-episode-${e.id}'),
                        title: e.name,
                        selected: _episodeId == e.id,
                        onTap: () => setState(() => _episodeId = e.id),
                      ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    context.tr(
                      'Fill in what you have. Empty boxes are not saved.',
                    ),
                    style: type.small.copyWith(color: c.muted),
                  ),
                  const SizedBox(height: 12),
                  _boxes(),
                  const SizedBox(height: 12),
                  _moreLabs(context),
                ],
              ),
            ),
          ),
          // Always in sight: the list is long and often one value is typed.
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: NLNotice(
                key: const ValueKey('day-error'),
                text: _error!,
                kind: NLNoticeKind.danger,
                icon: Icons.error_outline_rounded,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: NLPrimaryButton(
              key: const ValueKey('day-save'),
              icon: Icons.check_rounded,
              label: _filled.isEmpty
                  ? context.tr('Save')
                  : context
                        .tr('Save ({count})')
                        .replaceAll('{count}', '${_filled.length}'),
              arrow: false,
              loading: _saving,
              missing: [
                if (_filled.isEmpty || !_allNumbers) context.tr('Value'),
              ],
              onPressed: _saving || _filled.isEmpty || !_allNumbers
                  ? null
                  : _save,
            ),
          ),
        ],
      ),
    );
  }
}
