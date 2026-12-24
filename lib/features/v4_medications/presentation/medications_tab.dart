import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_form/presentation/widgets/v4_question_field.dart'
    show LongOptionPicker;
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/medications_api.dart';
import '../data/templates_api.dart';
import '../domain/medication_models.dart';
import 'medicine_editor_sheet.dart';
import 'medications_cubit.dart';
import 'medications_labels.dart';
import 'templates_sheets.dart';

/// The Medications tab of the patient file (spec 4.4). Needs a
/// [MedicationsCubit] above it. The v3 dose screen is not touched.
class MedicationsTab extends StatelessWidget {
  const MedicationsTab({
    super.key,
    required this.api,
    required this.patientId,
    this.canEdit = true,
    this.wide = false,
    this.egfr,
    this.templatesApi,
  });

  /// Discharge templates (spec 4.8); null hides Apply / Save as template.
  final TemplatesApi? templatesApi;

  final MedicationsApi api;
  final String patientId;
  final bool canEdit;

  /// Desktop: a table per setting.
  final bool wide;
  final num? egfr;

  Future<void> _edit(
    BuildContext context,
    MedicationSetting setting, {
    Medication? initial,
  }) async {
    final cubit = context.read<MedicationsCubit>();
    await showMedicineEditor(
      context,
      api: api,
      options: cubit.state.options,
      setting: setting,
      initial: initial,
      patientId: patientId,
      egfr: egfr,
      save: (draft) =>
          initial == null ? cubit.add(draft) : cubit.edit(initial.id, draft),
    );
  }

  Future<void> _stop(BuildContext context, Medication m) async {
    final cubit = context.read<MedicationsCubit>();
    await showCentersSheet<bool>(
      context,
      builder: (_) => StopMedicineSheet(
        medication: m,
        reasons: cubit.state.options.stopReasons,
        stop: (date, reason) => cubit.stop(m.id, date, reason),
      ),
    );
  }

  Future<void> _applyTemplate(BuildContext context) async {
    final cubit = context.read<MedicationsCubit>();
    final applied = await showApplyTemplateSheet(
      context,
      api: templatesApi!,
      patientId: patientId,
    );
    if (applied == true) await cubit.load();
  }

  Future<void> _saveTemplate(
    BuildContext context,
    List<Medication> medicines,
  ) async {
    final saved = await showSaveTemplateSheet(
      context,
      api: templatesApi!,
      patientId: patientId,
      medicines: medicines,
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Template saved'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return BlocBuilder<MedicationsCubit, MedicationsState>(
      builder: (context, s) {
        final cubit = context.read<MedicationsCubit>();
        if (s.loading) {
          return Column(
            key: const ValueKey('meds-skeleton'),
            children: [
              for (final h in [36.0, 120.0, 120.0])
                Container(
                  height: h,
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
                key: const ValueKey('meds-retry'),
                icon: Icons.refresh_rounded,
                label: context.tr('Retry'),
                onPressed: cubit.load,
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final (f, label) in [
                          (MedicationsFilter.all, context.tr('All')),
                          (
                            MedicationsFilter.active,
                            context
                                .tr('Active ({n})')
                                .replaceAll('{n}', '${s.activeCount}'),
                          ),
                          (MedicationsFilter.stopped, context.tr('Stopped')),
                        ]) ...[
                          OptionPill(
                            key: ValueKey('meds-filter-${f.name}'),
                            label: label,
                            selected: s.filter == f,
                            onTap: () => cubit.setFilter(f),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                ),
                if (canEdit && wide)
                  IntrinsicWidth(
                    child: NLPrimaryButton(
                      key: const ValueKey('meds-add'),
                      icon: Icons.add_rounded,
                      label: context.tr('Add medicine'),
                      height: NewLookMetrics.denseButtonHeight,
                      fontSize: 14,
                      onPressed: () =>
                          _edit(context, MedicationSetting.current),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            for (final setting in MedicationSetting.values) ...[
              _SettingCard(
                setting: setting,
                items: s.inSetting(setting),
                options: s.options,
                wide: wide,
                canEdit: canEdit,
                onAdd: () => _edit(context, setting),
                onEdit: (m) => _edit(context, setting, initial: m),
                onStop: (m) => _stop(context, m),
                onApplyTemplate:
                    templatesApi != null &&
                        canEdit &&
                        setting == MedicationSetting.discharge
                    ? () => _applyTemplate(context)
                    : null,
                onSaveTemplate:
                    templatesApi != null &&
                        canEdit &&
                        setting == MedicationSetting.discharge &&
                        s.activeDischarge.isNotEmpty
                    ? () => _saveTemplate(context, s.activeDischarge)
                    : null,
              ),
              const SizedBox(height: 12),
            ],
            if (canEdit && !wide)
              NLPrimaryButton(
                key: const ValueKey('meds-add'),
                icon: Icons.add_rounded,
                label: context.tr('Add medicine'),
                onPressed: () => _edit(context, MedicationSetting.current),
              ),
            if (!canEdit)
              Text(
                context.tr('Only the care team can change medicines.'),
                style: type.small.copyWith(color: c.muted),
              ),
          ],
        );
      },
    );
  }
}

class _SettingCard extends StatelessWidget {
  const _SettingCard({
    required this.setting,
    required this.items,
    required this.options,
    required this.wide,
    required this.canEdit,
    required this.onAdd,
    required this.onEdit,
    required this.onStop,
    this.onApplyTemplate,
    this.onSaveTemplate,
  });

  final VoidCallback? onApplyTemplate;
  final VoidCallback? onSaveTemplate;
  final MedicationSetting setting;
  final List<Medication> items;
  final MedicationOptions options;
  final bool wide;
  final bool canEdit;
  final VoidCallback onAdd;
  final ValueChanged<Medication> onEdit;
  final ValueChanged<Medication> onStop;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return NLCard(
      key: ValueKey('meds-setting-${setting.value}'),
      padding: EdgeInsets.fromLTRB(16, canEdit ? 6 : 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: NLCardTitle(
                  items.isEmpty
                      ? settingLabel(context, setting)
                      : '${settingLabel(context, setting)} (${items.length})',
                  icon: settingIcon(setting),
                ),
              ),
              if (canEdit)
                TextButton.icon(
                  key: ValueKey('meds-add-${setting.value}'),
                  onPressed: onAdd,
                  style: TextButton.styleFrom(
                    foregroundColor: c.accent,
                    minimumSize: const Size(44, 44),
                    padding: const EdgeInsetsDirectional.only(start: 12),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(context.tr('Add')),
                ),
              if (onApplyTemplate != null || onSaveTemplate != null)
                NLMenuButton(
                  key: ValueKey('meds-templates-${setting.value}'),
                  tooltip: context.tr('Templates'),
                  items: [
                    if (onApplyTemplate case final apply?)
                      NLMenuItem(
                        key: const ValueKey('meds-apply-template'),
                        icon: Icons.playlist_add_rounded,
                        label: context.tr('Apply template'),
                        onTap: apply,
                      ),
                    if (onSaveTemplate case final save?)
                      NLMenuItem(
                        key: const ValueKey('meds-save-template'),
                        icon: Icons.bookmark_add_outlined,
                        label: context.tr('Save as template'),
                        onTap: save,
                      ),
                  ],
                ),
            ],
          ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                context.tr('No medicines.'),
                style: type.small.copyWith(color: c.muted),
              ),
            )
          else if (wide)
            _Table(
              items: items,
              options: options,
              canEdit: canEdit,
              onEdit: onEdit,
              onStop: onStop,
            )
          else
            for (final m in items)
              _Row(
                medication: m,
                options: options,
                canEdit: canEdit,
                onEdit: () => onEdit(m),
                onStop: () => onStop(m),
              ),
        ],
      ),
    );
  }
}

String _dates(BuildContext context, Medication m) {
  final f = context.nlDates();
  final start = m.startDate == null ? '' : f.format(m.startDate!);
  final end = m.ongoing && m.endDate == null
      ? context.tr('Ongoing')
      : m.endDate == null
      ? ''
      : f.format(m.endDate!);
  if (start.isEmpty && end.isEmpty) return '';
  return '$start → $end';
}

class _Row extends StatelessWidget {
  const _Row({
    required this.medication,
    required this.options,
    required this.canEdit,
    required this.onEdit,
    required this.onStop,
  });

  final Medication medication;
  final MedicationOptions options;
  final bool canEdit;
  final VoidCallback onEdit;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final m = medication;
    final detail = [
      if (m.dose != null) [m.dose, ?m.doseUnit].join(' '),
      if (m.route != null) options.label('routes', m.route, lang),
      if (m.frequency != null) options.label('frequencies', m.frequency, lang),
      ?m.indicationText,
    ].join(' · ');
    final dates = _dates(context, m);
    return InkWell(
      key: ValueKey('med-row-${m.id}'),
      onTap: canEdit ? onEdit : null,
      borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.medication_rounded,
              color: m.isActive ? c.accent : c.muted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NLOwnText(
                    m.title,
                    style: type.label.copyWith(
                      color: m.isActive ? c.text : c.muted,
                      decoration: m.isActive
                          ? null
                          : TextDecoration.lineThrough,
                    ),
                  ),
                  if (detail.isNotEmpty)
                    NLOwnText(
                      detail,
                      style: type.small.copyWith(fontSize: 13, color: c.muted),
                    ),
                  if (dates.isNotEmpty || m.stopReason != null)
                    Text(
                      [
                        if (dates.isNotEmpty) dates,
                        if (m.stopReason != null)
                          options.label('stop_reasons', m.stopReason, lang),
                      ].join(' · '),
                      style: type.small.copyWith(fontSize: 12, color: c.muted),
                    ),
                ],
              ),
            ),
            if (canEdit && m.isActive)
              TextButton.icon(
                key: ValueKey('med-stop-${m.id}'),
                onPressed: onStop,
                icon: const Icon(Icons.stop_circle_outlined, size: 18),
                style: TextButton.styleFrom(
                  foregroundColor: c.danger,
                  minimumSize: const Size(44, 36),
                ),
                label: Text(context.tr('Stop')),
              ),
          ],
        ),
      ),
    );
  }
}

class _Table extends StatelessWidget {
  const _Table({
    required this.items,
    required this.options,
    required this.canEdit,
    required this.onEdit,
    required this.onStop,
  });

  final List<Medication> items;
  final MedicationOptions options;
  final bool canEdit;
  final ValueChanged<Medication> onEdit;
  final ValueChanged<Medication> onStop;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final f = context.nlDates();
    TextStyle head = type.small.copyWith(fontSize: 12, color: c.muted);
    TextStyle cell = type.small.copyWith(color: c.text);
    Widget pad(Widget w) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: w,
    );
    return Table(
      columnWidths: const {0: FlexColumnWidth(2.2), 8: IntrinsicColumnWidth()},
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.hairline)),
          ),
          children: [
            for (final h in [
              'Medicine',
              'Dose',
              'Route',
              'Frequency',
              'Start',
              'End',
              'Indication',
              'Adherence',
            ])
              pad(Text(context.tr(h), style: head)),
            const SizedBox.shrink(),
          ],
        ),
        for (final m in items)
          TableRow(
            children: [
              KeyedSubtree(
                key: ValueKey('med-row-${m.id}'),
                child: pad(
                  InkWell(
                    onTap: canEdit ? () => onEdit(m) : null,
                    child: NLOwnText(
                      m.title,
                      style: cell.copyWith(
                        fontWeight: FontWeight.w600,
                        color: m.isActive ? c.text : c.muted,
                        decoration: m.isActive
                            ? null
                            : TextDecoration.lineThrough,
                      ),
                    ),
                  ),
                ),
              ),
              pad(Text([?m.dose, ?m.doseUnit].join(' '), style: cell)),
              pad(Text(options.label('routes', m.route, lang), style: cell)),
              pad(
                Text(
                  options.label('frequencies', m.frequency, lang),
                  style: cell,
                ),
              ),
              pad(
                Text(
                  m.startDate == null ? '' : f.format(m.startDate!),
                  style: cell,
                ),
              ),
              pad(
                Text(
                  m.endDate != null
                      ? f.format(m.endDate!)
                      : m.ongoing
                      ? context.tr('Ongoing')
                      : '',
                  style: cell,
                ),
              ),
              pad(
                Text(m.indicationText ?? m.indicationCode ?? '', style: cell),
              ),
              pad(
                Text(
                  options.label('adherence', m.adherence, lang),
                  style: cell,
                ),
              ),
              canEdit && m.isActive
                  ? TextButton.icon(
                      key: ValueKey('med-stop-${m.id}'),
                      onPressed: () => onStop(m),
                      icon: const Icon(Icons.stop_circle_outlined, size: 18),
                      style: TextButton.styleFrom(foregroundColor: c.danger),
                      label: Text(context.tr('Stop')),
                    )
                  : const SizedBox.shrink(),
            ],
          ),
      ],
    );
  }
}

/// Stop: date (default today) and a reason from the options.
class StopMedicineSheet extends StatefulWidget {
  const StopMedicineSheet({
    super.key,
    required this.medication,
    required this.reasons,
    required this.stop,
  });

  final Medication medication;
  final List<MedicationOption> reasons;
  final Future<void> Function(DateTime date, String? reason) stop;

  @override
  State<StopMedicineSheet> createState() => _StopMedicineSheetState();
}

class _StopMedicineSheetState extends State<StopMedicineSheet> {
  DateTime _date = DateTime.now();
  String? _reason;
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.stop(_date, _reason);
      if (mounted) Navigator.of(context).pop(true);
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

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    return SingleChildScrollView(
      key: const ValueKey('stop-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context
                .tr('Stop {name}')
                .replaceAll('{name}', widget.medication.title),
            style: type.label.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 14),
          NLSecondaryButton(
            key: const ValueKey('stop-date'),
            icon: Icons.event_rounded,
            label: context.nlDates().format(_date),
            onPressed: () async {
              final now = DateTime.now();
              final d = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(now.year - 30),
                lastDate: DateTime(now.year + 1),
              );
              if (d != null && mounted) setState(() => _date = d);
            },
          ),
          if (widget.reasons.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              context.tr('Reason'),
              style: type.small.copyWith(color: c.muted),
            ),
            const SizedBox(height: 6),
            if (widget.reasons.length > LongOptionPicker.threshold)
              LongOptionPicker(
                key: const ValueKey('stop-reason-picker'),
                pickerId: 'stop-reason',
                labels: [for (final r in widget.reasons) r.labelFor(lang)],
                selected: {
                  for (final r in widget.reasons)
                    if (r.value == _reason) r.labelFor(lang),
                },
                onPick: (label) => setState(() {
                  for (final r in widget.reasons) {
                    if (r.labelFor(lang) == label) _reason = r.value;
                  }
                }),
              )
            else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in widget.reasons)
                  OptionPill(
                    key: ValueKey('stop-reason-${r.value}'),
                    label: r.labelFor(lang),
                    selected: _reason == r.value,
                    onTap: () => setState(() => _reason = r.value),
                  ),
              ],
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            NLNotice(
              text: _error!,
              kind: NLNoticeKind.danger,
              icon: Icons.error_outline_rounded,
            ),
          ],
          const SizedBox(height: 16),
          NLPrimaryButton(
            key: const ValueKey('stop-save'),
            icon: Icons.stop_circle_outlined,
            label: context.tr('Stop medicine'),
            loading: _saving,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
