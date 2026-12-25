import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_form/domain/number_normalizer.dart';
import '../../v4_form/domain/number_range.dart';
import '../../v4_form/domain/question_search.dart';
import '../../v4_form/domain/reading_moment.dart';
import '../../v4_form/presentation/widgets/reading_fields.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../domain/lab_table.dart';
import 'labs_table_cubit.dart';

/// Add a reading (spec 2.8): pick a lab, unit (G23), value and date; or
/// "Not in the list? Add it" for a lab the admin hasn't listed (G22).
/// Pops with the save warning (or ''). "Save and add another" stays open on
/// the same day.
class AddReadingSheet extends StatefulWidget {
  const AddReadingSheet({
    super.key,
    this.episodes = const [],
    this.patientName,
  });

  /// Opens the sheet and says "Saved", with the warning if there is one.
  /// Needs the [cubit] of the table with its labs.
  static Future<void> show(
    BuildContext context, {
    required LabsTableCubit cubit,
    List<({String id, String name})> episodes = const [],
    String? patientName,
  }) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final saved = context.tr('Saved');
    final warning = await showCentersSheet<String>(
      context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: AddReadingSheet(episodes: episodes, patientName: patientName),
      ),
    );
    if (warning == null) return;
    messenger?.showSnackBar(
      SnackBar(content: Text(warning.isEmpty ? saved : '$saved. $warning')),
    );
  }

  /// Whose reading it is, under the title.
  final String? patientName;

  /// The patient's open episodes. With more than one the doctor says which
  /// one the reading belongs to.
  final List<({String id, String name})> episodes;

  @override
  State<AddReadingSheet> createState() => _AddReadingSheetState();
}

class _AddReadingSheetState extends State<AddReadingSheet> {
  String _search = '';
  LabRow? _lab;
  bool _extra = false;
  String _name = '';
  String _extraUnit = '';
  String? _unit;
  String? _episodeId;
  String _value = '';
  ReadingMoment _moment = ReadingMoment.today();
  bool _saving = false;
  String? _error;

  /// Said about the reading just saved, before the next one.
  String? _savedLine;

  /// The labs of the form a number is typed for.
  List<LabRow> _matching(LabTable table, QuestionSearch search) => search.pick(
    table.rows.where((r) => !r.extra && !r.computed && r.isNumber),
    (r) => r.matchFor(search),
  );

  void _pick(LabRow lab) => setState(() {
    // A value typed before the listed lab was found stays.
    if (!_extra) _value = '';
    _extra = false;
    _savedLine = null;
    _error = null;
    _lab = lab;
    _unit = lab.unitChoices.firstOrNull;
  });

  /// The open episodes whose form asks for the picked lab: a reading saved
  /// on another one would not show in any form.
  List<({String id, String name})> get _episodes {
    final ids = _lab?.episodeIds ?? const <String>{};
    return ids.isEmpty
        ? widget.episodes
        : [
            for (final e in widget.episodes)
              if (ids.contains(e.id)) e,
          ];
  }

  bool get _asksEpisode => _episodes.length > 1;

  /// Sent only when the patient has more than one open episode.
  String? get _targetEpisode => _asksEpisode || widget.episodes.length < 2
      ? _episodeId
      : _episodes.firstOrNull?.id;

  bool get _canSave =>
      !_saving &&
      (!_asksEpisode || _episodeId != null) &&
      _value.trim().isNotEmpty &&
      _isValueValid &&
      (_lab != null || (_extra && _name.trim().length >= 2));

  /// A listed lab takes a number; a typed one also words ("Positive").
  bool get _isValueValid => _extra || NumberNormalizer.isReading(_value);

  Future<void> _save({bool another = false}) async {
    if (!_canSave) return;
    final cubit = context.read<LabsTableCubit>();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final warning = _extra
          ? await cubit.addExtraLab(
              name: _name,
              unit: _extraUnit,
              value: _value,
              at: _moment,
              episodeId: _targetEpisode,
            )
          : await cubit.addReading(
              row: _lab!,
              value: _value,
              at: _moment,
              unit: _unit,
              episodeId: _targetEpisode,
            );
      if (!mounted) return;
      if (!another) {
        Navigator.of(context).pop(warning ?? '');
        return;
      }
      final name = _lab?.nameWithoutUnit ?? _name.trim();
      final unit = _lab == null ? _extraUnit.trim() : _unit ?? '';
      setState(() {
        _saving = false;
        _savedLine = [
          '${context.tr('Saved')}: $name ${context.ltr('${_value.trim()} $unit'.trim())}',
          if (warning != null && warning.isNotEmpty) warning,
        ].join('. ');
        _lab = null;
        _extra = false;
        _name = _extraUnit = _value = _search = '';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e is PatientApiException && e.message != null
            ? e.message
            : centersErrorText(context, e);
      });
    }
  }

  /// The labs of the list that the typed name may stand for: one press takes
  /// the listed one, which charts and calculations read.
  List<Widget> _listedAlready(BuildContext context, LabTable table) {
    final c = context.nl;
    final labs = _matching(table, QuestionSearch(_name)).take(3).toList();
    if (labs.isEmpty) return const [];
    return [
      const SizedBox(height: 8),
      Text(
        context.tr('In the list already:'),
        key: const ValueKey('extra-listed'),
        style: context.nlType.small.copyWith(color: c.muted),
      ),
      for (final r in labs)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: ValueKey('extra-use-${r.key}'),
            onPressed: () => _pick(r),
            icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
            label: Text(
              context.tr('Use {name}').replaceAll('{name}', r.nameWithoutUnit),
            ),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final table = context.read<LabsTableCubit>().state.table;
    final lab = _lab;

    Widget heading(String t) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t,
            style: type.label.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          if (widget.patientName case final name?)
            NLOwnText(
              name,
              key: const ValueKey('add-patient'),
              style: type.small.copyWith(color: c.muted),
            ),
        ],
      ),
    );

    if (lab == null && !_extra) {
      final search = QuestionSearch(_search);
      final labs = _matching(table, search);
      final onlyClose =
          labs.isNotEmpty && labs.first.matchFor(search) == SearchMatch.close;
      final groups = onlyClose
          ? [(context.tr('Did you mean?'), labs)]
          : [
              (context.tr('Labs'), [...labs.where((r) => !r.isVital)]),
              (context.tr('Vital signs'), [...labs.where((r) => r.isVital)]),
            ];
      return SingleChildScrollView(
        key: const ValueKey('add-reading-sheet'),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading(context.tr('Add reading')),
            if (_savedLine case final line?) ...[
              NLNotice(
                key: const ValueKey('add-saved'),
                text: line,
                kind: NLNoticeKind.success,
                icon: Icons.check_circle_outline_rounded,
              ),
              const SizedBox(height: 12),
            ],
            NLTextField(
              key: const ValueKey('add-lab-search'),
              label: context.tr('Search'),
              hint: context.tr('Lab name'),
              onChanged: (v) => setState(() => _search = v),
              suffixIcon: const Icon(Icons.search_rounded, size: 20),
            ),
            const SizedBox(height: 8),
            for (final (title, rows) in groups)
              if (rows.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 2),
                  child: Text(
                    title,
                    style: type.small.copyWith(
                      fontWeight: FontWeight.w700,
                      color: c.muted,
                    ),
                  ),
                ),
                for (final r in rows)
                  InkWell(
                    key: ValueKey('add-lab-${r.key}'),
                    onTap: () => _pick(r),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: NLOwnText(
                              r.nameWithoutUnit,
                              style: type.small.copyWith(color: c.text),
                            ),
                          ),
                          if (r.unit != null)
                            Text(
                              r.unit!,
                              textDirection: TextDirection.ltr,
                              style: type.small.copyWith(color: c.muted),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            // The server files a typed lab without a question id (P2-L13),
            // so this is offered even when the form has no extra-lab field.
            ...[
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: NLLink(
                  key: const ValueKey('add-lab-extra-open'),
                  icon: Icons.add_rounded,
                  label: context.tr('Not in the list? Add it'),
                  onTap: () => setState(() {
                    _extra = true;
                    _savedLine = null;
                    _error = null;
                    _value = '';
                    _name = _search.trim();
                  }),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return SingleChildScrollView(
      key: const ValueKey('add-reading-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading(lab?.nameWithoutUnit ?? context.tr('Add a lab')),
          if (_extra) ...[
            NLTextField(
              key: const ValueKey('extra-name'),
              label: context.tr('Lab name'),
              required: true,
              initialValue: _name,
              onChanged: (v) => setState(() => _name = v),
            ),
            if (_name.trim().length >= 2) ..._listedAlready(context, table),
            const SizedBox(height: 10),
            NLTextField(
              key: const ValueKey('extra-unit'),
              label: context.tr('Unit'),
              hint: 'ng/mL',
              ltr: true,
              onChanged: (v) => _extraUnit = v,
            ),
            const SizedBox(height: 8),
            Text(
              context.tr(
                'Charts, calculations and statistics leave it out until it is reviewed.',
              ),
              style: type.small.copyWith(fontSize: 12, color: c.muted),
            ),
            const SizedBox(height: 10),
          ],
          ReadingFields(
            key: ValueKey('add-fields-${lab?.key ?? 'extra'}'),
            id: 'add',
            isNumber: !_extra,
            range: lab?.range ?? const NumberRange(),
            units: lab?.units ?? const [],
            unit: _unit,
            moment: _moment,
            autofocus: !_extra,
            enabled: !_saving,
            initialValue: _value,
            onValue: (text, unit) => setState(() {
              _value = text;
              if (!_extra) _unit = unit;
              _error = null;
            }),
            onMoment: (at) => setState(() => _moment = at),
            onSubmit: _save,
          ),
          if (_asksEpisode) ...[
            const SizedBox(height: 10),
            NLFieldLabel(
              context.tr('Which episode is this reading for?'),
              required: true,
              style: type.small.copyWith(color: c.muted),
            ),
            for (final e in _episodes)
              ChoiceRow(
                key: ValueKey('add-episode-${e.id}'),
                title: e.name,
                selected: _episodeId == e.id,
                onTap: () => setState(() => _episodeId = e.id),
              ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 8),
            NLNotice(
              text: _error!,
              kind: NLNoticeKind.danger,
              icon: Icons.error_outline_rounded,
            ),
          ],
          const SizedBox(height: 12),
          NLPrimaryButton(
            key: const ValueKey('add-save'),
            icon: Icons.check_rounded,
            label: context.tr('Save'),
            loading: _saving,
            missing: [
              if (_extra && _name.trim().length < 2) context.tr('Lab name'),
              if (_value.trim().isEmpty || !_isValueValid) context.tr('Value'),
              if (_asksEpisode && _episodeId == null) context.tr('Episode'),
            ],
            onPressed: _canSave ? _save : null,
          ),
          const SizedBox(height: 10),
          NLSecondaryButton(
            key: const ValueKey('add-save-another'),
            icon: Icons.playlist_add_rounded,
            label: context.tr('Save and add another'),
            onPressed: _canSave ? () => _save(another: true) : null,
          ),
        ],
      ),
    );
  }
}
