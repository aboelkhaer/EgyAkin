import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/templates_api.dart';
import '../domain/medication_models.dart';
import '../domain/treatment_template.dart';
import 'medications_labels.dart';
import 'medicine_editor_sheet.dart' show MedicineQuestion;

typedef TrackEvent = void Function(String event, Map<String, Object> props);

void _defaultTrack(String event, Map<String, Object> props) =>
    unawaited(AppAnalytics.track(event, props));

/// "Apply template" (spec 4.8): Shared and My templates, a preview, then
/// "Add N medicines". Returns true when rows were added to Discharge.
Future<bool?> showApplyTemplateSheet(
  BuildContext context, {
  required TemplatesApi api,
  required String patientId,
  MedicationOptions options = MedicationOptions.empty,
  VoidCallback? onManage,
  TrackEvent track = _defaultTrack,
}) => showCentersSheet<bool>(
  context,
  builder: (_) => ApplyTemplateSheet(
    api: api,
    patientId: patientId,
    options: options,
    onManage: onManage,
    track: track,
  ),
);

/// "Save as template" from the Discharge card. Returns true when saved.
Future<bool?> showSaveTemplateSheet(
  BuildContext context, {
  required TemplatesApi api,
  required String patientId,
  required List<Medication> medicines,
  MedicationOptions options = MedicationOptions.empty,
  TrackEvent track = _defaultTrack,
}) => showCentersSheet<bool>(
  context,
  builder: (_) => SaveTemplateSheet(
    api: api,
    patientId: patientId,
    medicines: medicines,
    options: options,
    track: track,
  ),
);

class ApplyTemplateSheet extends StatefulWidget {
  const ApplyTemplateSheet({
    super.key,
    required this.api,
    required this.patientId,
    this.options = MedicationOptions.empty,
    this.onManage,
    this.track = _defaultTrack,
  });

  final TemplatesApi api;
  final String patientId;
  final MedicationOptions options;

  /// Opens "My templates" in place of this sheet; null hides the line.
  final VoidCallback? onManage;
  final TrackEvent track;

  @override
  State<ApplyTemplateSheet> createState() => _ApplyTemplateSheetState();
}

class _ApplyTemplateSheetState extends State<ApplyTemplateSheet> {
  List<TreatmentTemplate>? _templates;
  bool _failed = false;
  bool _applying = false;
  TreatmentTemplate? _picked;

  /// The server's words when some are in the discharge list already.
  String? _alreadyListed;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final list = await widget.api.templates();
      if (mounted) setState(() => _templates = list);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _apply(TreatmentTemplate t, [AlreadyListed? answer]) async {
    setState(() {
      _applying = true;
      _alreadyListed = null;
    });
    try {
      await widget.api.apply(widget.patientId, t.id, alreadyListed: answer);
      widget.track('template_applied', {'shared': t.shared});
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      final listed =
          e is PatientApiException && e.code == medicineAlreadyListed;
      setState(() {
        _applying = false;
        if (listed) {
          _alreadyListed = e.message ?? context.tr('Already in the list');
        }
      });
      if (listed) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            (e is PatientApiException ? e.message : null) ??
                context.tr("Couldn't add. Try again."),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final picked = _picked;
    final list = _templates;
    Widget title(String text) =>
        Text(text, style: type.heading2.copyWith(fontSize: 18, color: c.text));
    if (picked != null) {
      return SingleChildScrollView(
        key: const ValueKey('template-preview'),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  key: const ValueKey('template-back'),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => setState(() {
                    _picked = null;
                    _alreadyListed = null;
                  }),
                  icon: Icon(Icons.arrow_back_rounded, color: c.text),
                ),
                Expanded(child: title(picked.name)),
              ],
            ),
            for (final (i, medicine) in picked.medicines.indexed)
              Padding(
                key: ValueKey('template-item-$i'),
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: TemplateMedicine(
                  medicine: medicine,
                  options: widget.options,
                ),
              ),
            if (picked.noteText != null) ...[
              const SizedBox(height: 8),
              Text(
                picked.noteText!,
                style: type.small.copyWith(color: c.muted),
              ),
            ],
            if (picked.sourceNote case final note?) ...[
              const SizedBox(height: 12),
              TemplateSourceNote(text: note),
            ],
            const SizedBox(height: 16),
            if (_alreadyListed case final text?)
              MedicineQuestion(
                key: const ValueKey('template-already-listed'),
                text: text,
                confirmLabel: context.tr('Add the rest only'),
                cancelLabel: context.tr('Add anyway'),
                confirmIcon: Icons.playlist_add_rounded,
                cancelIcon: Icons.add_rounded,
                onConfirm: () => _apply(picked, AlreadyListed.skip),
                onCancel: () => _apply(picked, AlreadyListed.add),
              )
            else
              NLPrimaryButton(
                key: const ValueKey('template-add'),
                icon: Icons.add_rounded,
                label: addMedicinesCount(context, picked.items.length),
                loading: _applying,
                onPressed: picked.items.isEmpty || _applying
                    ? null
                    : () => _apply(picked),
              ),
            const SizedBox(height: 6),
            Text(
              context.tr('They are added to Discharge. Edit them after.'),
              style: type.small.copyWith(color: c.muted),
            ),
          ],
        ),
      );
    }
    final shared = [
      for (final t in list ?? const <TreatmentTemplate>[])
        if (t.shared) t,
    ];
    final mine = [
      for (final t in list ?? const <TreatmentTemplate>[])
        if (!t.shared) t,
    ];
    return SingleChildScrollView(
      key: const ValueKey('templates-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title(context.tr('Apply template')),
          const SizedBox(height: 8),
          if (_failed) ...[
            NLNotice(
              text: context.tr("Couldn't load. Try again."),
              kind: NLNoticeKind.warning,
              icon: Icons.warning_amber_rounded,
            ),
            const SizedBox(height: 8),
            NLSecondaryButton(
              key: const ValueKey('templates-retry'),
              icon: Icons.refresh_rounded,
              label: context.tr('Retry'),
              onPressed: _load,
            ),
          ] else if (list == null)
            const NLSkeleton(
              kind: NLSkeletonKind.rows,
              count: 3,
              padding: EdgeInsets.zero,
              framed: false,
            )
          else if (list.isEmpty)
            Text(
              context.tr('Save a discharge list as a template to reuse it.'),
              key: const ValueKey('templates-empty'),
              style: type.body.copyWith(color: c.muted),
            )
          else ...[
            if (shared.isNotEmpty) ...[
              _GroupLabel(text: context.tr('Shared')),
              for (final t in shared)
                TemplateRow(
                  template: t,
                  onTap: () => setState(() => _picked = t),
                ),
            ],
            if (mine.isNotEmpty) ...[
              _GroupLabel(text: context.tr('My templates')),
              for (final t in mine)
                TemplateRow(
                  template: t,
                  onTap: () => setState(() => _picked = t),
                ),
            ],
          ],
          if (widget.onManage case final manage? when list != null) ...[
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: NLLink(
                key: const ValueKey('templates-manage'),
                icon: Icons.tune_rounded,
                label: context.tr('Manage my templates'),
                onTap: () {
                  Navigator.of(context).pop();
                  manage();
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 4),
    child: Text(
      text,
      style: context.nlType.small.copyWith(
        fontWeight: FontWeight.w700,
        color: context.nl.muted,
      ),
    ),
  );
}

/// What a shared template says of itself, just above Add: the first line
/// (nobody reviewed it yet) stands out, the limits and the source follow.
class TemplateSourceNote extends StatelessWidget {
  const TemplateSourceNote({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final lines = text.split('\n').where((l) => l.trim().isNotEmpty).toList();
    return Column(
      key: const ValueKey('template-source-note'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NLNotice(text: lines.first, icon: Icons.warning_amber_rounded),
        for (final line in lines.skip(1))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: NLOwnText(
              line,
              style: context.nlType.small.copyWith(color: context.nl.text),
            ),
          ),
      ],
    );
  }
}

/// One medicine of a template: its name, and how it is taken under it.
class TemplateMedicine extends StatelessWidget {
  const TemplateMedicine({
    super.key,
    required this.medicine,
    required this.options,
  });

  final Medication medicine;
  final MedicationOptions options;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final how = howTaken(context, medicine, options);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(Icons.medication_outlined, size: 18, color: c.muted),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(medicine.title, style: type.body.copyWith(color: c.text)),
              if (how.isEmpty)
                Text(
                  context.tr('No dose in the template'),
                  style: type.small.copyWith(fontSize: 13, color: c.muted),
                )
              else
                NLOwnText(
                  how,
                  style: type.small.copyWith(fontSize: 13, color: c.muted),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Name, number of medicines and the registry tag.
class TemplateRow extends StatelessWidget {
  const TemplateRow({
    super.key,
    required this.template,
    this.onTap,
    this.trailing,
  });

  final TreatmentTemplate template;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final t = template;
    return InkWell(
      key: ValueKey('template-${t.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.name,
                    style: type.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: c.text,
                    ),
                  ),
                  Text(
                    [
                      medicinesCount(context, t.items.length),
                      ?t.registryName,
                    ].join(' · '),
                    style: type.small.copyWith(color: c.muted),
                  ),
                ],
              ),
            ),
            trailing ??
                Icon(Icons.chevron_right_rounded, color: c.muted, size: 20),
          ],
        ),
      ),
    );
  }
}

class SaveTemplateSheet extends StatefulWidget {
  const SaveTemplateSheet({
    super.key,
    required this.api,
    required this.patientId,
    required this.medicines,
    this.options = MedicationOptions.empty,
    this.track = _defaultTrack,
  });

  final TemplatesApi api;
  final String patientId;
  final List<Medication> medicines;
  final MedicationOptions options;
  final TrackEvent track;

  @override
  State<SaveTemplateSheet> createState() => _SaveTemplateSheetState();
}

class _SaveTemplateSheetState extends State<SaveTemplateSheet> {
  final _name = TextEditingController();
  bool _includeNote = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = context.tr('Enter a name.'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.api.create(
        name: name,
        items: TreatmentTemplate.itemsOf(widget.medicines),
        includeNote: _includeNote,
        patientId: widget.patientId,
      );
      widget.track('template_saved', const {});
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = context.tr("Couldn't save. Try again.");
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return SingleChildScrollView(
      key: const ValueKey('template-save-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Save as template'),
            style: type.heading2.copyWith(fontSize: 18, color: c.text),
          ),
          const SizedBox(height: 4),
          Text(
            medicinesCount(context, widget.medicines.length),
            style: type.small.copyWith(color: c.muted),
          ),
          for (final m in widget.medicines)
            Padding(
              key: ValueKey('template-saves-${m.id}'),
              padding: const EdgeInsets.only(top: 8),
              child: TemplateMedicine(medicine: m, options: widget.options),
            ),
          const SizedBox(height: 8),
          Text(
            context.tr('Dates are not kept.'),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 12),
          NLTextField(
            key: const ValueKey('template-name'),
            label: context.tr('Template name'),
            required: true,
            controller: _name,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 8),
          SwitchListTile.adaptive(
            key: const ValueKey('template-include-note'),
            contentPadding: EdgeInsets.zero,
            value: _includeNote,
            onChanged: (v) => setState(() => _includeNote = v),
            title: Text(
              context.tr('Include the report note'),
              style: type.body.copyWith(color: c.text),
            ),
            subtitle: Text(
              context.tr(
                'The note you wrote for this patient\'s report. You see it again each time you use the template, so it should not name the patient.',
              ),
              style: type.small.copyWith(color: c.muted),
            ),
          ),
          if (_error != null)
            Text(
              _error!,
              key: const ValueKey('template-error'),
              style: type.small.copyWith(color: c.danger),
            ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: _name,
            builder: (context, _) => NLPrimaryButton(
              key: const ValueKey('template-save'),
              icon: Icons.check_rounded,
              label: context.tr('Save'),
              loading: _saving,
              missing: [
                if (_name.text.trim().isEmpty) context.tr('Template name'),
              ],
              onPressed: _save,
            ),
          ),
        ],
      ),
    );
  }
}
