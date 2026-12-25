import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart'
    show centersErrorText, showCentersSheet;
import '../../v4_form/domain/number_normalizer.dart';
import '../../v4_form/presentation/widgets/smart_number_field.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../../v4_patient_api/patient_api_models.dart' show Observation;
import '../domain/lab_table.dart';
import '../domain/readings_api.dart';

/// The readings of one lab, each with Edit and Delete where the server says
/// this doctor may (the one who typed it, the file's owner, an admin).
/// [where] keeps to one cell of the table. [onChanged] runs after each saved
/// change.
Future<void> showReadingsSheet(
  BuildContext context, {
  required ReadingsApi api,
  required LabRow lab,
  required VoidCallback onChanged,
  bool Function(Observation reading)? where,
}) => showCentersSheet<void>(
  context,
  builder: (_) =>
      ReadingsSheet(api: api, lab: lab, onChanged: onChanged, where: where),
);

class ReadingsSheet extends StatefulWidget {
  const ReadingsSheet({
    super.key,
    required this.api,
    required this.lab,
    required this.onChanged,
    this.where,
  });

  final ReadingsApi api;
  final LabRow lab;
  final VoidCallback onChanged;
  final bool Function(Observation reading)? where;

  @override
  State<ReadingsSheet> createState() => _ReadingsSheetState();
}

/// One reading as the doctor sees it: the same value and time saved in two
/// episodes is one reading, corrected and deleted together.
class _Reading {
  _Reading(Observation first) : rows = [first];

  final List<Observation> rows;

  Observation get shown => rows.first;
  bool get canEdit => rows.every((o) => o.canEdit);

  bool isSame(Observation o) => LabTable.isSameReading(shown, o);
}

class _ReadingsSheetState extends State<ReadingsSheet> {
  List<_Reading>? _readings;
  bool _failed = false;
  bool _busy = false;
  String? _error;

  /// The reading (id) being corrected.
  String? _editing;

  String _value = '';
  String? _unit;
  DateTime? _date;

  LabRow get _lab => widget.lab;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final id = _lab.questionId;
    try {
      final rows = id == null
          ? const <Observation>[]
          : await widget.api.readings(id);
      if (!mounted) return;
      final out = <_Reading>[];
      for (final o in rows) {
        if (widget.where != null && !widget.where!(o)) continue;
        final same = out.where((r) => r.isSame(o)).firstOrNull;
        same == null ? out.add(_Reading(o)) : same.rows.add(o);
      }
      out.sort((a, b) {
        final x = a.shown.observedAt, y = b.shown.observedAt;
        if (x == null || y == null) return x == y ? 0 : (x == null ? 1 : -1);
        return y.compareTo(x);
      });
      setState(() {
        _readings = out;
        _failed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  /// What the doctor typed: the number and unit before the server's
  /// conversion, when it kept them.
  static String _typedValue(Observation o) {
    if (o.originalValue != null && o.originalUnit != null) {
      return LabTable.number(o.originalValue!);
    }
    return o.value != null ? LabTable.number(o.value!) : o.valueText ?? '';
  }

  String? _typedUnit(Observation o) => o.isUnitUnknown
      ? null
      : o.originalValue != null && o.originalUnit != null
      ? o.originalUnit
      : o.unit ?? _lab.unit;

  void _edit(_Reading r) => setState(() {
    _editing = r.shown.id;
    _error = null;
    _value = _typedValue(r.shown);
    _unit = _typedUnit(r.shown);
    final at = r.shown.observedAt?.toLocal();
    _date = at == null ? null : _seconds(at);
  });

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final at = _date ?? now;
    final d = await showDatePicker(
      context: context,
      initialDate: at.isAfter(now) ? now : at,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (d == null || !mounted) return;
    // The time of day stays.
    setState(
      () => _date = DateTime(
        d.year,
        d.month,
        d.day,
        at.hour,
        at.minute,
        at.second,
      ),
    );
  }

  Map<String, dynamic> _changes(Observation o) {
    final value = _value.trim();
    final date = _date;
    final before = o.observedAt?.toLocal();
    final hasUnit = !_lab.extra && _lab.unitChoices.isNotEmpty;
    return {
      if (value != _typedValue(o) || (hasUnit && _unit != _typedUnit(o))) ...{
        'value': value,
        // A new number always says its unit; null keeps it unknown.
        if (hasUnit) 'unit': _unit,
      },
      if (date != null &&
          (before == null || !date.isAtSameMomentAs(_seconds(before))))
        'observed_at': _stamp(date),
    };
  }

  static DateTime _seconds(DateTime d) =>
      DateTime(d.year, d.month, d.day, d.hour, d.minute, d.second);

  static String _stamp(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${LabTable.dayKey(d)}T${two(d.hour)}:${two(d.minute)}:'
        '${two(d.second)}';
  }

  bool get _valueIsValid {
    final v = _value.trim();
    return v.isNotEmpty &&
        (_lab.extra || !_lab.isNumber || NumberNormalizer.isReading(v));
  }

  Future<void> _save(_Reading r) async {
    final changes = {for (final o in r.rows) o.id: _changes(o)}
      ..removeWhere((_, c) => c.isEmpty);
    if (changes.isEmpty) {
      setState(() => _editing = null);
      return;
    }
    await _run('observation_corrected', () async {
      String? warning;
      for (final e in changes.entries) {
        warning = await widget.api.update(e.key, e.value) ?? warning;
      }
      return warning;
    });
  }

  Future<void> _askDelete(BuildContext context, _Reading r) async {
    final o = r.shown;
    final at = o.observedAt?.toLocal();
    final sure = await askToDelete(
      context,
      title: context.tr('Delete this reading?'),
      message: context
          .tr('{reading}. It leaves the table, the chart and the report.')
          .replaceAll(
            '{reading}',
            [
              _lab.nameWithoutUnit,
              _shownValue(context, o),
              if (at != null) context.nlDates().format(at),
            ].join(' · '),
          ),
    );
    if (!sure || !mounted) return;
    setState(() {
      _editing = null;
      _error = null;
    });
    await _delete(r);
  }

  Future<void> _delete(_Reading r) => _run('observation_deleted', () async {
    for (final o in r.rows) {
      await widget.api.delete(o.id);
    }
    return null;
  });

  Future<void> _run(String event, Future<String?> Function() change) async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final warning = await change();
      unawaited(
        AppAnalytics.track(event, {'code': _lab.code ?? _lab.questionId ?? ''}),
      );
      widget.onChanged();
      if (warning != null) {
        messenger?.showSnackBar(SnackBar(content: Text(warning)));
      }
      if (!mounted) return;
      await _load();
      if (mounted) {
        setState(() {
          _busy = false;
          _editing = null;
        });
      }
    } catch (e) {
      if (!mounted) return;
      final api = e is PatientApiException ? e : null;
      final gone = api?.failure == PatientApiFailure.notFound;
      setState(() {
        _busy = false;
        _error = api?.message ?? centersErrorText(context, e);
        if (gone) {
          _editing = null;
        }
      });
      // Gone, or saved in one of its episodes only: show what is stored.
      widget.onChanged();
      await _load();
    }
  }

  String _shownValue(BuildContext context, Observation o) {
    final value = o.value != null
        ? LabTable.number(o.value!)
        : o.valueText ?? '—';
    if (o.isUnitUnknown) return '$value · ${context.tr('unit unknown')}';
    final unit = o.typedName != null
        ? o.typedUnit ?? o.unit
        : o.value == null
        ? null
        : o.unit ?? _lab.unit;
    final typed = o.originalValue != null && o.originalUnit != null
        ? ' (${LabTable.number(o.originalValue!)} ${o.originalUnit})'
        : '';
    return '${unit == null ? value : '$value $unit'}$typed';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final readings = _readings;
    return SingleChildScrollView(
      key: const ValueKey('readings-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLOwnText(
            _lab.nameWithoutUnit,
            style: type.label.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 8),
          if (_error != null) ...[
            NLNotice(
              key: const ValueKey('readings-error'),
              text: _error!,
              kind: NLNoticeKind.danger,
              icon: Icons.error_outline_rounded,
            ),
            const SizedBox(height: 8),
          ],
          if (_failed) ...[
            NLNotice(
              text: context.tr("Couldn't load. Try again."),
              kind: NLNoticeKind.warning,
              icon: Icons.warning_amber_rounded,
            ),
            const SizedBox(height: 8),
            NLSecondaryButton(
              key: const ValueKey('readings-retry'),
              icon: Icons.refresh_rounded,
              label: context.tr('Retry'),
              onPressed: _load,
            ),
          ] else if (readings == null)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (readings.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                context.tr(
                  widget.where == null
                      ? 'No readings yet'
                      : 'No reading on this day',
                ),
                style: type.small.copyWith(color: c.muted),
              ),
            )
          else ...[
            for (final (i, r) in readings.indexed) ...[
              if (i > 0) Divider(height: 1, color: c.hairline),
              _row(context, r),
            ],
            if (readings.any((r) => !r.canEdit)) ...[
              const SizedBox(height: 8),
              Text(
                context.tr(
                  'A reading can be corrected or deleted by the doctor who entered it or the owner of the file.',
                ),
                key: const ValueKey('readings-who'),
                style: type.small.copyWith(fontSize: 12, color: c.muted),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _row(BuildContext context, _Reading r) {
    final c = context.nl;
    final type = context.nlType;
    final o = r.shown;
    final at = o.observedAt?.toLocal();
    // Findings picked from a list are deleted and added again.
    final canCorrect = r.canEdit && !(_lab.isChoice && !_lab.extra);
    return Padding(
      key: ValueKey('reading-${o.id}'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NLOwnText(
                      _shownValue(context, o),
                      style: type.label.copyWith(color: c.text),
                    ),
                    Text(
                      [
                        at == null
                            ? context.tr('No date')
                            : context.nlDates().format(at),
                        ?o.enteredBy,
                      ].join(' · '),
                      style: type.small.copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
              if (canCorrect)
                IconButton(
                  key: ValueKey('reading-edit-${o.id}'),
                  tooltip: context.tr('Edit'),
                  onPressed: _busy ? null : () => _edit(r),
                  icon: Icon(Icons.edit_outlined, size: 20, color: c.accent),
                ),
              if (r.canEdit)
                IconButton(
                  key: ValueKey('reading-delete-${o.id}'),
                  tooltip: context.tr('Delete'),
                  onPressed: _busy ? null : () => _askDelete(context, r),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: c.danger,
                  ),
                ),
            ],
          ),
          if (_editing == o.id) ...[
            const SizedBox(height: 8),
            _editor(context, r),
          ],
        ],
      ),
    );
  }

  Widget _editor(BuildContext context, _Reading r) {
    final o = r.shown;
    final number = _lab.isNumber && !_lab.extra;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (number)
          SmartNumberField(
            questionId: 'reading-${o.id}',
            label: context.tr('Value'),
            required: true,
            range: _lab.range,
            units: _lab.units,
            initialValue: _typedValue(o),
            unit: _typedUnit(o),
            unitUnknown: o.isUnitUnknown,
            onChanged: (t) => setState(() => _value = t),
            onEntry: (t, unit) => setState(() {
              _value = t;
              _unit = unit;
            }),
          )
        else
          NLTextField(
            key: const ValueKey('reading-text'),
            label: context.tr('Value'),
            required: true,
            initialValue: _typedValue(o),
            onChanged: (t) => setState(() => _value = t),
          ),
        const SizedBox(height: 10),
        NLTextField(
          key: ValueKey('reading-new-date-${_date?.toIso8601String()}'),
          label: context.tr('Date'),
          initialValue: _date == null ? '' : LabTable.dayKey(_date),
          readOnly: true,
          ltr: true,
          onTap: _pickDate,
        ),
        const SizedBox(height: 12),
        _buttons(
          context,
          confirmKey: 'reading-save',
          label: context.tr('Save'),
          missing: [if (_value.trim().isEmpty) context.tr('Value')],
          onConfirm: _valueIsValid ? () => _save(r) : null,
          onCancel: () => setState(() {
            _editing = null;
            _error = null;
          }),
        ),
      ],
    );
  }

  Widget _buttons(
    BuildContext context, {
    required String confirmKey,
    required String label,
    required VoidCallback? onConfirm,
    required VoidCallback onCancel,
    List<String> missing = const [],
  }) => Row(
    // The buttons stay level under a "still needed" line.
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Expanded(
        child: NLSecondaryButton(
          key: const ValueKey('reading-cancel'),
          icon: Icons.close_rounded,
          label: context.tr('Cancel'),
          onPressed: _busy ? null : onCancel,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: NLPrimaryButton(
          key: ValueKey(confirmKey),
          icon: Icons.check_rounded,
          label: label,
          arrow: false,
          loading: _busy,
          missing: missing,
          onPressed: _busy ? null : onConfirm,
        ),
      ),
    ],
  );
}
