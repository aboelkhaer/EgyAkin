import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/shared/widgets/sheet_scroll_controller.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart'
    show HomeSurface;

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_form/presentation/widgets/section_form_look.dart';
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
  /// Pulling either page down at its top pulls the sheet with it.
  final _listScroll = SheetScrollController();
  final _previewScroll = SheetScrollController();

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

  @override
  void dispose() {
    _listScroll.dispose();
    _previewScroll.dispose();
    super.dispose();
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
    final picked = _picked;
    return picked == null ? _listPage(context) : _previewPage(context, picked);
  }

  /// The head stays while the rest scrolls under it.
  Widget _page({
    required Key key,
    required Widget head,
    required ScrollController controller,
    required List<Widget> children,
  }) => Column(
    key: key,
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 0), child: head),
      Flexible(
        child: SingleChildScrollView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    ],
  );

  /// First the template.
  Widget _listPage(BuildContext context) {
    final list = _templates;
    final groups = [
      (
        context.tr('Shared'),
        Icons.groups_outlined,
        [...?list?.where((t) => t.shared)],
      ),
      (
        context.tr('My templates'),
        Icons.bookmark_border_rounded,
        [...?list?.where((t) => !t.shared)],
      ),
    ];
    return _page(
      key: const ValueKey('templates-sheet'),
      controller: _listScroll,
      head: NLSheetHead(
        icon: Icons.description_outlined,
        title: context.tr('Apply template'),
        subtitle: context.tr('Choose one to add its medicines to Discharge.'),
      ),
      children: [
        if (_failed) ...[
          NLNotice(
            text: context.tr("Couldn't load. Try again."),
            kind: NLNoticeKind.warning,
            icon: Icons.warning_amber_rounded,
          ),
          const SizedBox(height: 10),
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
          const _NoTemplatesYet()
        else
          for (final (title, icon, templates) in groups)
            if (templates.isNotEmpty) ...[
              _GroupLabel(text: title, icon: icon),
              for (final t in templates)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TemplateRow(
                    template: t,
                    onTap: () => setState(() => _picked = t),
                  ),
                ),
              const SizedBox(height: 6),
            ],
        if (widget.onManage case final manage? when list != null) ...[
          if (list.isEmpty) const SizedBox(height: 12),
          _ManageRow(
            key: const ValueKey('templates-manage'),
            onTap: () {
              Navigator.of(context).pop();
              manage();
            },
          ),
        ],
      ],
    );
  }

  /// Then what is in it. Add comes after the limits, not pinned over them.
  Widget _previewPage(BuildContext context, TreatmentTemplate picked) {
    final c = context.nl;
    final small = context.nlType.small;
    return _page(
      key: const ValueKey('template-preview'),
      controller: _previewScroll,
      head: NLSheetHead(
        icon: Icons.description_outlined,
        title: picked.name,
        subtitle: [
          medicinesCount(context, picked.items.length),
          ?picked.registryName,
        ].join(' · '),
        backKey: const ValueKey('template-back'),
        onBack: () => setState(() {
          _picked = null;
          _alreadyListed = null;
        }),
      ),
      children: [
        if (picked.items.isNotEmpty)
          HomeSurface(
            radius: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, medicine) in picked.medicines.indexed) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: 14,
                      endIndent: 14,
                      color: c.hairline,
                    ),
                  Padding(
                    key: ValueKey('template-item-$i'),
                    padding: const EdgeInsets.all(14),
                    child: TemplateMedicine(
                      medicine: medicine,
                      options: widget.options,
                      tile: true,
                    ),
                  ),
                ],
              ],
            ),
          ),
        if (picked.noteText case final note?) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: SectionFormLook.inset(c),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(Icons.notes_rounded, size: 18, color: c.muted),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: NLOwnText(note, style: small.copyWith(color: c.text)),
                ),
              ],
            ),
          ),
        ],
        if (picked.sourceNote case final note?) ...[
          const SizedBox(height: 10),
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
            height: 52,
            fontSize: 16,
            radius: 16,
            loading: _applying,
            onPressed: picked.items.isEmpty || _applying
                ? null
                : () => _apply(picked),
          ),
        const SizedBox(height: 8),
        Text(
          context.tr('They are added to Discharge. Edit them after.'),
          textAlign: TextAlign.center,
          style: small.copyWith(fontSize: 13, color: c.muted),
        ),
      ],
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel({required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        NLIconTile(icon, size: 28),
        const SizedBox(width: 9),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              text,
              style: context.nlType.label.copyWith(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: context.nl.text,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Before the first template: what one is for.
class _NoTemplatesYet extends StatelessWidget {
  const _NoTemplatesYet();

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return HomeSurface(
      radius: 18,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        children: [
          const NLIconTile(Icons.bookmark_border_rounded, size: 52),
          const SizedBox(height: 14),
          Text(
            context.tr('No templates yet'),
            textAlign: TextAlign.center,
            style: type.label.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr('Save a discharge list as a template to reuse it.'),
            key: const ValueKey('templates-empty'),
            textAlign: TextAlign.center,
            style: type.small.copyWith(color: c.muted),
          ),
        ],
      ),
    );
  }
}

/// The way to the doctor's own templates.
class _ManageRow extends StatelessWidget {
  const _ManageRow({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      button: true,
      child: Material(
        color: SectionFormLook.inset(c),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                const NLIconTile(Icons.tune_rounded, size: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.tr('Manage my templates'),
                    style: context.nlType.label.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: c.text,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, size: 20, color: c.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
    this.tile = false,
  });

  final Medication medicine;
  final MedicationOptions options;

  /// Its icon on a tile and its name bold, on a card of its own.
  final bool tile;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final how = howTaken(context, medicine, options);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (tile)
          const NLIconTile(Icons.medication_outlined, size: 36)
        else
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(Icons.medication_outlined, size: 18, color: c.muted),
          ),
        SizedBox(width: tile ? 12 : 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                medicine.title,
                style: tile
                    ? type.label.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: c.text,
                      )
                    : type.body.copyWith(color: c.text),
              ),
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

/// A card to pick: the name, number of medicines and the registry tag.
class TemplateRow extends StatelessWidget {
  const TemplateRow({super.key, required this.template, required this.onTap});

  final TreatmentTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final t = template;
    return Semantics(
      button: true,
      child: HomeSurface(
        radius: 18,
        child: InkWell(
          key: ValueKey('template-${t.id}'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 13, 10, 13),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      NLOwnText(
                        t.name,
                        style: context.nlType.label.copyWith(
                          fontSize: 15,
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                          color: c.text,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _Tag(
                            icon: Icons.medication_outlined,
                            text: medicinesCount(context, t.items.length),
                            accent: true,
                          ),
                          if (t.registryName case final name?) _Tag(text: name),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded, color: c.muted, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, this.icon, this.accent = false});

  final String text;
  final IconData? icon;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final color = accent ? c.accent : c.muted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: accent
            ? c.accent.withValues(alpha: c.isDark ? .16 : .08)
            : SectionFormLook.inset(c),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              style: context.nlType.small.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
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
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          // 422, e.g. a medicine the doctor may not pick.
          _error =
              (e is PatientApiException &&
                      e.failure == PatientApiFailure.invalid
                  ? e.errors.values.firstOrNull?.firstOrNull ?? e.message
                  : null) ??
              context.tr("Couldn't save. Try again.");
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
