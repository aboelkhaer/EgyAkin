import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_form/domain/number_normalizer.dart';
import '../../v4_form/domain/question_search.dart';
import '../../v4_form/presentation/widgets/smart_number_field.dart'
    show NormalizingNumberFormatter;
import '../../v4_patient_api/patient_api_exception.dart';
import '../domain/lab_table.dart';
import 'labs_table_cubit.dart';

/// Add a reading (spec 2.8): pick a lab, unit (G23), value and date; or
/// "Not in the list? Add it" for a lab the admin hasn't listed (G22).
/// Pops with the save warning (or '').
class AddReadingSheet extends StatefulWidget {
  const AddReadingSheet({super.key, this.episodes = const []});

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
  DateTime _date = DateTime.now();
  bool _saving = false;
  String? _error;

  /// The labs of the form a number is typed for.
  List<LabRow> _matching(LabTable table, QuestionSearch search) => search.pick(
    table.rows.where((r) => !r.extra && r.isNumber),
    (r) => r.matchFor(search),
  );

  void _pick(LabRow lab) => setState(() {
    _extra = false;
    _lab = lab;
    _unit = lab.unitChoices.firstOrNull;
  });

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 30),
      lastDate: now,
    );
    if (d != null && mounted) setState(() => _date = d);
  }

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

  Future<void> _save() async {
    if (_saving) return;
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
              date: _date,
              episodeId: _targetEpisode,
            )
          : await cubit.addReading(
              row: _lab!,
              value: _value,
              date: _date,
              unit: _unit,
              episodeId: _targetEpisode,
            );
      if (mounted) Navigator.of(context).pop(warning ?? '');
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
      child: Text(
        t,
        style: type.label.copyWith(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: c.text,
        ),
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
                    _name = _search.trim();
                  }),
                ),
              ),
            ],
          ],
        ),
      );
    }

    final units = lab?.unitChoices ?? const <String>[];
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
          if (units.length > 1) ...[
            Text(
              context.tr('Unit'),
              style: type.small.copyWith(color: c.muted),
            ),
            const SizedBox(height: 6),
            Directionality(
              textDirection: TextDirection.ltr,
              child: NLSegmented(
                key: const ValueKey('add-unit'),
                options: units,
                selected: units.indexOf(_unit ?? units.first).clamp(0, 99),
                onSelect: (i) => setState(() => _unit = units[i]),
              ),
            ),
            const SizedBox(height: 10),
          ],
          NLTextField(
            key: const ValueKey('add-value'),
            label: units.length == 1
                ? '${context.tr('Value')} (${units.first})'
                : context.tr('Value'),
            required: true,
            ltr: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            // ١٫٥ and 1,5 become 1.5 while typing.
            inputFormatters: [if (!_extra) const NormalizingNumberFormatter()],
            onChanged: (v) => setState(() => _value = v),
          ),
          if (!_isValueValid && !NumberNormalizer.isUnfinished(_value)) ...[
            const SizedBox(height: 6),
            Text(
              context.tr('Enter a number, for example 1.5'),
              key: const ValueKey('add-value-error'),
              style: type.small.copyWith(color: c.danger),
            ),
          ],
          const SizedBox(height: 10),
          InkWell(
            key: const ValueKey('add-date'),
            onTap: _pickDate,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.event_outlined, size: 18, color: c.muted),
                  const SizedBox(width: 8),
                  Text(
                    context.nlDates().format(_date),
                    style: type.small.copyWith(color: c.text),
                  ),
                ],
              ),
            ),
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
        ],
      ),
    );
  }
}
