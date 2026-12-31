import 'package:egy_akin/app/shared/widgets/sheet_scroll_controller.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart'
    show HomeSurface;

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_form/domain/number_normalizer.dart';
import '../../v4_form/domain/number_range.dart';
import '../../v4_form/domain/question_search.dart';
import '../../v4_form/domain/reading_moment.dart';
import '../../v4_form/presentation/widgets/reading_fields.dart';
import '../../v4_form/presentation/widgets/section_form_look.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../domain/lab_table.dart';
import 'day_readings_look.dart';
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
  /// Pulling either page down at its top pulls the sheet with it.
  final _listScroll = SheetScrollController();
  final _formScroll = SheetScrollController();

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

  @override
  void dispose() {
    _listScroll.dispose();
    _formScroll.dispose();
    super.dispose();
  }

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

  Widget _head(String title) => DayReadingsHead(
    title: title,
    patientName: widget.patientName,
    patientKey: const ValueKey('add-patient'),
  );

  @override
  Widget build(BuildContext context) {
    final table = context.read<LabsTableCubit>().state.table;
    final lab = _lab;
    return lab == null && !_extra
        ? _picker(context, table)
        : _form(context, table, lab);
  }

  /// First the lab.
  Widget _picker(BuildContext context, LabTable table) {
    final search = QuestionSearch(_search);
    final labs = _matching(table, search);
    final onlyClose =
        labs.isNotEmpty && labs.first.matchFor(search) == SearchMatch.close;
    final groups = onlyClose
        ? [(context.tr('Did you mean?'), Icons.help_outline_rounded, labs)]
        : [
            (
              context.tr('Labs'),
              Icons.science_outlined,
              [...labs.where((r) => !r.isVital)],
            ),
            (
              context.tr('Vital signs'),
              Icons.monitor_heart_outlined,
              [...labs.where((r) => r.isVital)],
            ),
          ];
    final list = SingleChildScrollView(
      controller: _listScroll,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          if (_savedLine case final line?)
            NLNotice(
              key: const ValueKey('add-saved'),
              text: line,
              kind: NLNoticeKind.success,
              icon: Icons.check_circle_outline_rounded,
            ),
          for (final (title, icon, rows) in groups)
            if (rows.isNotEmpty)
              _LabGroup(title: title, icon: icon, labs: rows, onPick: _pick),
          // The server files a typed lab without a question id (P2-L13),
          // so this is offered even when the form has no extra-lab field.
          DayAddLab(
            key: const ValueKey('add-lab-extra-open'),
            label: context.tr('Not in the list? Add it'),
            trailing: Icons.chevron_right_rounded,
            onTap: () => setState(() {
              _extra = true;
              _savedLine = null;
              _error = null;
              _value = '';
              _name = _search.trim();
            }),
          ),
        ],
      ),
    );
    return Column(
      key: const ValueKey('add-reading-sheet'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _head(context.tr('Add reading')),
              const SizedBox(height: 12),
              NLSearchBox(
                key: const ValueKey('add-lab-search'),
                clearKey: const ValueKey('add-lab-search-clear'),
                query: _search,
                hint: context.tr('Lab name'),
                onChanged: (v) => setState(() => _search = v),
              ),
            ],
          ),
        ),
        // A phone's sheet keeps its height, so the search box stays where it
        // is while the list gets shorter.
        if (context.isDesktopLayout)
          Flexible(child: list)
        else
          Expanded(child: list),
      ],
    );
  }

  /// Then its value and day.
  Widget _form(BuildContext context, LabTable table, LabRow? lab) {
    final c = context.nl;
    final type = context.nlType;
    return SectionFormLook(
      child: NLSoftFields(
        child: SingleChildScrollView(
          key: const ValueKey('add-reading-sheet'),
          controller: _formScroll,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _head(lab?.nameWithoutUnit ?? context.tr('Add a lab')),
              const SizedBox(height: 12),
              if (_extra) ...[
                DayReadingsCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      NLTextField(
                        key: const ValueKey('extra-name'),
                        label: context.tr('Lab name'),
                        required: true,
                        initialValue: _name,
                        onChanged: (v) => setState(() => _name = v),
                      ),
                      if (_name.trim().length >= 2)
                        ..._listedAlready(context, table),
                      const SizedBox(height: 12),
                      NLTextField(
                        key: const ValueKey('extra-unit'),
                        label: context.tr('Unit'),
                        hint: 'ng/mL',
                        ltr: true,
                        onChanged: (v) => _extraUnit = v,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 1),
                            child: Icon(
                              Icons.info_outline_rounded,
                              size: 15,
                              color: c.muted,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              context.tr(
                                'Charts, calculations and statistics leave it out until it is reviewed.',
                              ),
                              style: type.small.copyWith(
                                fontSize: 12,
                                color: c.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              DayReadingsCard(
                child: ReadingFields(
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
              ),
              if (_asksEpisode) ...[
                const SizedBox(height: 10),
                DayReadingsCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      NLFieldLabel(
                        context.tr('Which episode is this reading for?'),
                        required: true,
                      ),
                      for (final e in _episodes)
                        DayEpisodeChoice(
                          key: ValueKey('add-episode-${e.id}'),
                          title: e.name,
                          selected: _episodeId == e.id,
                          onTap: () => setState(() => _episodeId = e.id),
                        ),
                    ],
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 10),
                NLNotice(
                  text: _error!,
                  kind: NLNoticeKind.danger,
                  icon: Icons.error_outline_rounded,
                ),
              ],
              const SizedBox(height: 14),
              NLPrimaryButton(
                key: const ValueKey('add-save'),
                icon: Icons.check_rounded,
                label: context.tr('Save'),
                height: 52,
                fontSize: 16,
                radius: 16,
                loading: _saving,
                missing: [
                  if (_extra && _name.trim().length < 2) context.tr('Lab name'),
                  if (_value.trim().isEmpty || !_isValueValid)
                    context.tr('Value'),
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
        ),
      ),
    );
  }
}

/// The labs under one title: a name, its unit, and a plus to take it.
class _LabGroup extends StatelessWidget {
  const _LabGroup({
    required this.title,
    required this.icon,
    required this.labs,
    required this.onPick,
  });

  final String title;
  final IconData icon;
  final List<LabRow> labs;
  final ValueChanged<LabRow> onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            NLIconTile(icon, size: 28),
            const SizedBox(width: 9),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: type.label.copyWith(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        HomeSurface(
          radius: 18,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, lab) in labs.indexed) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    indent: 14,
                    endIndent: 14,
                    color: c.hairline,
                  ),
                Semantics(button: true, child: _row(context, lab)),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, LabRow lab) {
    final c = context.nl;
    final small = context.nlType.small;
    return InkWell(
      key: ValueKey('add-lab-${lab.key}'),
      onTap: () => onPick(lab),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 50),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: NLOwnText(
                  lab.nameWithoutUnit,
                  style: small.copyWith(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: c.text,
                  ),
                ),
              ),
              if (lab.unit case final unit?) ...[
                const SizedBox(width: 10),
                Container(
                  constraints: const BoxConstraints(maxWidth: 130),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: SectionFormLook.inset(c),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    unit,
                    textDirection: TextDirection.ltr,
                    style: small.copyWith(fontSize: 12.5, color: c.muted),
                  ),
                ),
              ],
              const SizedBox(width: 10),
              Icon(Icons.add_circle_outline_rounded, size: 20, color: c.accent),
            ],
          ),
        ),
      ),
    );
  }
}
