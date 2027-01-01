import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_completeness/domain/completeness.dart' show ReviewWarning;
import '../../v4_form/presentation/widgets/v4_question_field.dart'
    show LongOptionPicker;
import '../../v4_insights/presentation/insights_widgets.dart'
    show InsightTile, alertLook;
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/medications_api.dart';
import '../data/templates_api.dart';
import '../domain/medication_models.dart';
import 'medicine_editor_look.dart' show showMedicineDatePicker;
import 'medicine_editor_sheet.dart';
import 'medications_cubit.dart';
import 'medications_labels.dart';
import 'my_templates_page.dart';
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
    this.registries = const {},
    this.episodes = const [],
    this.templatesApi,
  });

  /// The keys of the open registries.
  final Set<String> registries;

  /// The open episodes, for a new medicine of an admission.
  final List<({String id, String name})> episodes;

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
      registries: registries,
      episodes: episodes,
      save: (draft) =>
          initial == null ? cubit.add(draft) : cubit.edit(initial.id, draft),
      remove: initial == null || !cubit.state.canRemove
          ? null
          : () => _remove(context, initial),
      dischargeClosed: cubit.state.dischargeClosed,
    );
  }

  /// Asks first; true once it is off the list.
  Future<bool> _remove(BuildContext context, Medication m) async {
    final cubit = context.read<MedicationsCubit>();
    final sure = await askToDelete(
      context,
      title: context.tr('Remove {name}?').replaceAll('{name}', m.title),
      message: context.tr(
        'Only for a medicine added by mistake: it leaves the list and the report. If the patient took it and it was stopped, press Stop instead.',
      ),
      yes: context.tr('Remove'),
    );
    if (!sure) return false;
    try {
      await cubit.delete(m.id);
      return true;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(_errorText(context, e))));
      }
      return false;
    }
  }

  Future<void> _copy(
    BuildContext context,
    List<Medication> medicines,
    MedicationSetting to,
  ) async {
    final cubit = context.read<MedicationsCubit>();
    String text;
    try {
      final copied = await cubit.copy(medicines, to);
      if (!context.mounted) return;
      text = [
        if (copied.added.isNotEmpty)
          context
              .tr('Added to {list}: {names}')
              .replaceAll('{list}', settingLabel(context, to))
              .replaceAll(
                '{names}',
                copied.added.map((m) => m.title).join(', '),
              ),
        if (copied.skipped.isNotEmpty)
          context
              .tr('Already there: {names}')
              .replaceAll('{names}', copied.skipped.join(', ')),
      ].join('\n');
    } catch (e) {
      if (!context.mounted) return;
      text = _errorText(context, e);
    }
    if (text.isEmpty) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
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
      options: cubit.state.options,
      onManage: () => unawaited(
        openMyTemplates(context, api: templatesApi!, medicationsApi: api),
      ),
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
      options: context.read<MedicationsCubit>().state.options,
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr('Template saved'))));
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
          return const NLSkeletonBlocks([
            36,
            120,
            120,
          ], key: ValueKey('meds-skeleton'));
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
                          (
                            MedicationsFilter.stopped,
                            context
                                .tr('Stopped ({n})')
                                .replaceAll('{n}', '${s.stoppedCount}'),
                          ),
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
            for (final alert in s.alerts)
              if (alert.isCritical || alert.severity == 'warning')
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InsightTile(
                    key: ValueKey('meds-alert-${alert.rule}'),
                    insight: alert,
                  ),
                ),
            for (final setting in MedicationSetting.values) ...[
              _SettingCard(
                setting: setting,
                canAdd:
                    canEdit &&
                    !(setting == MedicationSetting.discharge &&
                        s.dischargeClosed),
                items: s.inSetting(setting),
                options: s.options,
                wide: wide,
                canEdit: canEdit,
                onAdd: () => _edit(context, setting),
                actions: _LineActions(
                  onEdit: (m) => _edit(context, setting, initial: m),
                  onStop: (m) => _stop(context, m),
                  onCopy: (m, to) => _copy(context, [m], to),
                  onRemove: s.canRemove ? (m) => _remove(context, m) : null,
                  toDischarge: !s.dischargeClosed,
                ),
                alertsOf: s.alertsOf,
                copyFrom:
                    canEdit &&
                        !s.dischargeClosed &&
                        setting == MedicationSetting.discharge
                    ? s.activeIn(MedicationSetting.current)
                    : const [],
                onCopyAll: (all) => _copy(context, all, setting),
                onApplyTemplate:
                    templatesApi != null &&
                        canEdit &&
                        !s.dischargeClosed &&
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
            if (s.removed.isNotEmpty) ...[
              _RemovedCard(removed: s.removed),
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
    required this.canAdd,
    required this.onAdd,
    required this.actions,
    required this.onCopyAll,
    required this.alertsOf,
    this.copyFrom = const [],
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

  /// The list takes another medicine.
  final bool canAdd;
  final VoidCallback onAdd;
  final _LineActions actions;
  final List<ReviewWarning> Function(Medication medicine) alertsOf;

  /// The home medicines that can be copied here in one press.
  final List<Medication> copyFrom;
  final ValueChanged<List<Medication>> onCopyAll;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final active = [
      for (final m in items)
        if (m.isActive) m,
    ];
    final stopped = [
      for (final m in items)
        if (!m.isActive) m,
    ];
    final copyAll = context
        .tr('Copy all current ({n})')
        .replaceAll('{n}', '${copyFrom.length}');
    List<Widget> lines(List<Medication> medicines, {bool stopped = false}) =>
        wide
        ? [
            _Table(
              items: medicines,
              together: items,
              options: options,
              canEdit: canEdit,
              actions: actions,
              alertsOf: alertsOf,
              stopped: stopped,
            ),
          ]
        : [
            for (final m in medicines)
              _Row(
                medication: m,
                options: options,
                canEdit: canEdit && !m.locked,
                actions: actions,
                alerts: alertsOf(m),
              ),
          ];
    return NLCard(
      key: ValueKey('meds-setting-${setting.value}'),
      padding: EdgeInsets.fromLTRB(16, canAdd ? 6 : 16, 16, 16),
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
              if (canAdd)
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
              if (onApplyTemplate != null ||
                  onSaveTemplate != null ||
                  (copyFrom.isNotEmpty && items.isNotEmpty))
                NLMenuButton(
                  key: ValueKey('meds-templates-${setting.value}'),
                  tooltip: context.tr('More'),
                  items: [
                    if (copyFrom.isNotEmpty && items.isNotEmpty)
                      NLMenuItem(
                        key: const ValueKey('meds-copy-all-menu'),
                        icon: Icons.copy_all_rounded,
                        label: copyAll,
                        onTap: () => onCopyAll(copyFrom),
                      ),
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
          if (items.isEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                context.tr('No medicines.'),
                style: type.small.copyWith(color: c.muted),
              ),
            ),
            if (copyFrom.isNotEmpty) ...[
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IntrinsicWidth(
                  child: NLSecondaryButton(
                    key: const ValueKey('meds-copy-all'),
                    icon: Icons.copy_all_rounded,
                    label: copyAll,
                    height: NewLookMetrics.denseButtonHeight,
                    fontSize: 14,
                    onPressed: () => onCopyAll(copyFrom),
                  ),
                ),
              ),
            ],
          ],
          if (active.isNotEmpty) ...lines(active),
          if (stopped.isNotEmpty) ...[
            Padding(
              key: ValueKey('meds-stopped-${setting.value}'),
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: Row(
                children: [
                  Icon(Icons.stop_circle_outlined, size: 16, color: c.muted),
                  const SizedBox(width: 6),
                  Text(
                    context
                        .tr('Stopped ({n})')
                        .replaceAll('{n}', '${stopped.length}'),
                    style: type.small.copyWith(
                      fontWeight: FontWeight.w700,
                      color: c.muted,
                    ),
                  ),
                ],
              ),
            ),
            ...lines(stopped, stopped: true),
          ],
        ],
      ),
    );
  }
}

/// "Stopped 24 Dec 2026 · Not effective"; the day and the reason alone under
/// a "Stopped" heading.
String _stoppedText(
  BuildContext context,
  Medication m,
  MedicationOptions o, {
  bool underHeading = false,
}) {
  final lang = context.currentLocale?.languageCode ?? 'en';
  final end = m.endDate == null ? null : context.nlDates().format(m.endDate!);
  final day = m.stoppedUndated
      ? context.tr(underHeading ? 'Date unknown' : 'Stopped, date unknown')
      : underHeading
      ? end
      : end == null
      ? context.tr('Stopped')
      : context.tr('Stopped {date}').replaceAll('{date}', end);
  return [
    ?day,
    if (m.stopReason != null) o.label('stop_reasons', m.stopReason, lang),
  ].join(' · ');
}

String _dates(BuildContext context, Medication m, MedicationOptions options) {
  final f = context.nlDates();
  final start = m.startDate == null ? '' : f.format(m.startDate!);
  if (!m.isActive) {
    return [
      if (start.isNotEmpty)
        context.tr('From {date}').replaceAll('{date}', start),
      _stoppedText(context, m, options),
    ].join(' · ');
  }
  final end = m.ongoing && m.endDate == null
      ? context.tr('Ongoing')
      : m.endDate == null
      ? ''
      : f.format(m.endDate!);
  if (start.isEmpty) return end;
  return end.isEmpty ? start : '$start → $end';
}

/// What can be done with one medicine besides Edit and Stop.
class _LineActions {
  const _LineActions({
    required this.onEdit,
    required this.onStop,
    required this.onCopy,
    this.onRemove,
    this.toDischarge = true,
  });

  final ValueChanged<Medication> onEdit;
  final ValueChanged<Medication> onStop;
  final void Function(Medication medicine, MedicationSetting to) onCopy;

  /// Null for a doctor who may not take one off.
  final ValueChanged<Medication>? onRemove;

  /// The discharge list takes another medicine.
  final bool toDischarge;
}

class _LineMenu extends StatelessWidget {
  const _LineMenu({required this.medication, required this.actions});

  final Medication medication;
  final _LineActions actions;

  @override
  Widget build(BuildContext context) {
    final m = medication;
    final setting = m.setting;
    return NLMenuButton(
      key: ValueKey('med-menu-${m.id}'),
      tooltip: context.tr('More'),
      items: [
        NLMenuItem(
          key: ValueKey('med-edit-${m.id}'),
          icon: Icons.edit_outlined,
          label: context.tr('Edit'),
          onTap: () => actions.onEdit(m),
        ),
        if (m.isActive &&
            (setting == MedicationSetting.current ||
                setting == MedicationSetting.icu))
          NLMenuItem(
            key: ValueKey('med-to-hospital-${m.id}'),
            icon: settingIcon(MedicationSetting.inHospital),
            label: context.tr('Continue in hospital'),
            onTap: () => actions.onCopy(m, MedicationSetting.inHospital),
          ),
        if (m.isActive &&
            actions.toDischarge &&
            setting != MedicationSetting.discharge)
          NLMenuItem(
            key: ValueKey('med-to-discharge-${m.id}'),
            icon: settingIcon(MedicationSetting.discharge),
            label: context.tr('Copy to discharge'),
            onTap: () => actions.onCopy(m, MedicationSetting.discharge),
          ),
        if (actions.onRemove case final remove?)
          NLMenuItem(
            key: ValueKey('med-remove-${m.id}'),
            icon: Icons.delete_outline_rounded,
            label: context.tr('Remove (added by mistake)'),
            destructive: true,
            onTap: () => remove(m),
          ),
      ],
    );
  }
}

/// The mark beside a medicine that an alert names; a press shows the alert.
class _MedicineMark extends StatelessWidget {
  const _MedicineMark({super.key, required this.alerts});

  /// Worst first, never empty.
  final List<ReviewWarning> alerts;

  @override
  Widget build(BuildContext context) {
    final look = alertLook(context, alerts.first);
    final text = alerts.length == 1
        ? alerts.first.message
        : '${alerts.first.message} (+${alerts.length - 1})';
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Material(
        color: look.fill,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => showCentersSheet<void>(
            context,
            builder: (_) => SingleChildScrollView(
              key: const ValueKey('med-alerts-sheet'),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final a in alerts)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InsightTile(insight: a, open: true),
                    ),
                ],
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(look.icon, size: 16, color: look.color),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.nlType.small.copyWith(
                      fontSize: 12,
                      color: context.nl.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.medication,
    required this.options,
    required this.canEdit,
    required this.actions,
    this.alerts = const [],
  });

  final List<ReviewWarning> alerts;

  final Medication medication;
  final MedicationOptions options;
  final bool canEdit;
  final _LineActions actions;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final m = medication;
    final detail = [
      if (howTaken(context, m, options) case final how when how.isNotEmpty)
        how,
      ?m.indication,
    ].join(' · ');
    final dates = _dates(context, m, options);
    return InkWell(
      key: ValueKey('med-row-${m.id}'),
      onTap: canEdit ? () => actions.onEdit(m) : null,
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
                  if (dates.isNotEmpty)
                    Text(
                      dates,
                      style: type.small.copyWith(fontSize: 12, color: c.muted),
                    ),
                  if (alerts.isNotEmpty)
                    _MedicineMark(
                      key: ValueKey('med-mark-${m.id}'),
                      alerts: alerts,
                    ),
                ],
              ),
            ),
            if (canEdit && m.isActive)
              TextButton.icon(
                key: ValueKey('med-stop-${m.id}'),
                onPressed: () => actions.onStop(m),
                icon: const Icon(Icons.stop_circle_outlined, size: 18),
                style: TextButton.styleFrom(
                  foregroundColor: c.danger,
                  minimumSize: const Size(44, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                label: Text(context.tr('Stop')),
              ),
            if (canEdit) _LineMenu(medication: m, actions: actions),
          ],
        ),
      ),
    );
  }
}

/// The medicines of one setting on a wide screen: a column shows only when a
/// medicine has something in it.
class _Table extends StatelessWidget {
  const _Table({
    required this.items,
    required this.together,
    required this.options,
    required this.canEdit,
    required this.actions,
    required this.alertsOf,
    this.stopped = false,
  });

  final List<ReviewWarning> Function(Medication medicine) alertsOf;

  final List<Medication> items;

  /// All of the card, stopped ones too: its tables have the same columns.
  final List<Medication> together;
  final MedicationOptions options;
  final bool canEdit;
  final _LineActions actions;

  /// These are over: when and why, in place of the end.
  final bool stopped;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final f = context.nlDates();
    final head = type.small.copyWith(fontSize: 12, color: c.muted);
    final cell = type.small.copyWith(color: c.text);
    Widget pad(Widget w) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: w,
    );
    final columns = <(String, String? Function(Medication))>[
      ('Dose', (m) => doseWithUnit(m, options, lang)),
      ('Route', (m) => options.label('routes', m.route, lang)),
      ('Frequency', (m) => options.label('frequencies', m.frequency, lang)),
      ('Start', (m) => m.startDate == null ? null : f.format(m.startDate!)),
      stopped
          ? (
              'Stopped',
              (m) => _stoppedText(context, m, options, underHeading: true),
            )
          : (
              'End',
              (m) => m.endDate != null
                  ? f.format(m.endDate!)
                  : m.ongoing
                  ? context.tr('Ongoing')
                  : null,
            ),
      ('Indication', (m) => m.indication),
      ('Adherence', (m) => options.label('adherence', m.adherence, lang)),
    ].where((c) => together.any((m) => (c.$2(m) ?? '').isNotEmpty)).toList();
    return Table(
      columnWidths: {
        0: const FlexColumnWidth(2.2),
        if (canEdit) columns.length + 1: const IntrinsicColumnWidth(),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.hairline)),
          ),
          children: [
            pad(Text(context.tr('Medicine'), style: head)),
            for (final (name, _) in columns)
              pad(Text(context.tr(name), style: head)),
            if (canEdit) const SizedBox.shrink(),
          ],
        ),
        for (final m in items)
          TableRow(
            children: [
              KeyedSubtree(
                key: ValueKey('med-row-${m.id}'),
                child: pad(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: canEdit && !m.locked
                            ? () => actions.onEdit(m)
                            : null,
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
                      if (alertsOf(m) case final alerts
                          when alerts.isNotEmpty)
                        _MedicineMark(
                          key: ValueKey('med-mark-${m.id}'),
                          alerts: alerts,
                        ),
                    ],
                  ),
                ),
              ),
              for (final (_, text) in columns)
                pad(
                  NLOwnText(
                    text(m) ?? '',
                    style: stopped ? cell.copyWith(color: c.muted) : cell,
                  ),
                ),
              if (canEdit && m.locked)
                const SizedBox.shrink()
              else if (canEdit)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      key: ValueKey('med-pencil-${m.id}'),
                      tooltip: context.tr('Edit'),
                      onPressed: () => actions.onEdit(m),
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 20,
                        color: c.accent,
                      ),
                    ),
                    // A stopped row keeps the room, so the columns of the two
                    // tables stay in line.
                    Visibility(
                      visible: m.isActive,
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: TextButton.icon(
                        key: m.isActive ? ValueKey('med-stop-${m.id}') : null,
                        onPressed: () => actions.onStop(m),
                        icon: const Icon(Icons.stop_circle_outlined, size: 18),
                        style: TextButton.styleFrom(foregroundColor: c.danger),
                        label: Text(context.tr('Stop')),
                      ),
                    ),
                    _LineMenu(medication: m, actions: actions),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

/// The trace of the medicines taken off as added by mistake.
class _RemovedCard extends StatelessWidget {
  const _RemovedCard({required this.removed});

  final List<RemovedMedicine> removed;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final dates = context.nlDates();
    return NLCard(
      key: const ValueKey('meds-removed'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLCardTitle(
            '${context.tr('Removed, added by mistake')} (${removed.length})',
            icon: Icons.history_rounded,
          ),
          for (final m in removed)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NLOwnText(
                    m.title,
                    style: type.small.copyWith(
                      fontWeight: FontWeight.w600,
                      color: c.text,
                    ),
                  ),
                  Text(
                    [
                      if (m.setting != null) settingLabel(context, m.setting!),
                      ?m.by,
                      if (m.at != null) dates.format(m.at!),
                    ].join(' · '),
                    style: type.small.copyWith(fontSize: 12, color: c.muted),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

String _errorText(BuildContext context, Object e) =>
    e is PatientApiException && e.message != null
    ? e.message!
    : centersErrorText(context, e);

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

  /// A null date is one that nobody knows.
  final Future<void> Function(DateTime? date, String? reason) stop;

  @override
  State<StopMedicineSheet> createState() => _StopMedicineSheetState();
}

class _StopMedicineSheetState extends State<StopMedicineSheet> {
  DateTime _date = DateTime.now();
  bool _unknown = false;
  String? _reason;
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.stop(_unknown ? null : _date, _reason);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = _errorText(context, e);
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
            label: _unknown
                ? context.tr('Choose the date')
                : context.nlDates().format(_date),
            onPressed: () async {
              final d = await showMedicineDatePicker(
                context,
                initial: _date,
                from: widget.medication.startDate,
              );
              if (d == null || !mounted) return;
              setState(() {
                _date = d;
                _unknown = false;
              });
            },
          ),
          SwitchListTile.adaptive(
            key: const ValueKey('stop-date-unknown'),
            contentPadding: EdgeInsets.zero,
            dense: true,
            secondary: Icon(Icons.event_busy_outlined, color: c.muted),
            value: _unknown,
            onChanged: (v) => setState(() => _unknown = v),
            title: Text(
              context.tr('Date unknown'),
              style: type.body.copyWith(color: c.text),
            ),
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
