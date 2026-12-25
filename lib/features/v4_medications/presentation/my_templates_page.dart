import 'package:egy_akin/app/shared/widgets/no_access_view.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/medications_api.dart';
import '../data/templates_api.dart';
import '../domain/medication_models.dart';
import '../domain/treatment_template.dart';
import 'medications_labels.dart';
import 'medicine_editor_sheet.dart';
import 'templates_sheets.dart';

/// The doctor's own templates, at their own address.
Future<void> openMyTemplates(
  BuildContext context, {
  required TemplatesApi api,
  required MedicationsApi medicationsApi,
}) async {
  await Navigator.of(context).push(
    WebAddress.tag(
      MaterialPageRoute<void>(
        builder: (_) => NewLookTheme(
          child: MyTemplatesPage(api: api, medicationsApi: medicationsApi),
        ),
      ),
      WebAddress.myTemplates,
    ),
  );
}

/// "My templates" on the profile (spec 4.8): the entry shows only once the
/// template list loads, so a server without templates hides it.
class ProfileTemplatesCard extends StatefulWidget {
  const ProfileTemplatesCard({
    super.key,
    required this.api,
    required this.medicationsApi,
  });

  final TemplatesApi api;
  final MedicationsApi medicationsApi;

  @override
  State<ProfileTemplatesCard> createState() => _ProfileTemplatesCardState();
}

class _ProfileTemplatesCardState extends State<ProfileTemplatesCard> {
  int? _mine;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await widget.api.templates();
      if (mounted) setState(() => _mine = list.where((t) => !t.shared).length);
    } catch (_) {
      // Hidden when the list cannot load.
    }
  }

  Future<void> _open() async {
    await openMyTemplates(
      context,
      api: widget.api,
      medicationsApi: widget.medicationsApi,
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final mine = _mine;
    if (mine == null) return const SizedBox.shrink();
    final c = context.nl;
    final type = context.nlType;
    return NLCard(
      key: const ValueKey('profile-templates-card'),
      child: InkWell(
        key: const ValueKey('profile-templates'),
        onTap: _open,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('My templates'),
                    style: type.label.copyWith(color: c.text),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    templatesCount(context, mine),
                    style: type.small.copyWith(color: c.muted),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.muted, size: 20),
          ],
        ),
      ),
    );
  }
}

/// The doctor's own discharge templates: rename, edit the medicines, delete
/// with Undo. Shared templates are not listed here.
class MyTemplatesPage extends StatefulWidget {
  const MyTemplatesPage({
    super.key,
    required this.api,
    required this.medicationsApi,
    this.undoFor = const Duration(seconds: 4),
  });

  final TemplatesApi api;
  final MedicationsApi medicationsApi;
  final Duration undoFor;

  @override
  State<MyTemplatesPage> createState() => _MyTemplatesPageState();
}

class _MyTemplatesPageState extends State<MyTemplatesPage> {
  List<TreatmentTemplate>? _templates;
  MedicationOptions _options = MedicationOptions.empty;
  bool _failed = false;
  String? _busyId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    widget.medicationsApi.options().then(
      (o) => mounted ? setState(() => _options = o) : null,
      onError: (_) {},
    );
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final list = await widget.api.templates();
      if (!mounted) return;
      setState(() => _templates = list.where((t) => !t.shared).toList());
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _replace(TreatmentTemplate t) => setState(() {
    _templates = [
      for (final o in _templates ?? <TreatmentTemplate>[]) o.id == t.id ? t : o,
    ];
  });

  Future<bool> _save(
    TreatmentTemplate t, {
    String? name,
    List<Map<String, dynamic>>? items,
  }) async {
    setState(() {
      _busyId = t.id;
      _error = null;
    });
    final next = t.copyWith(name: name, items: items);
    try {
      final saved = await widget.api.update(
        t.id,
        name: next.name,
        items: next.items,
      );
      if (!mounted) return true;
      _replace(saved ?? next);
      setState(() => _busyId = null);
      return true;
    } catch (e) {
      if (mounted) {
        setState(() {
          _busyId = null;
          // 422, e.g. a medicine the doctor may not pick.
          _error =
              (e is PatientApiException &&
                      e.failure == PatientApiFailure.invalid
                  ? e.errors.values.firstOrNull?.firstOrNull ?? e.message
                  : null) ??
              context.tr("Couldn't save. Try again.");
        });
      }
      return false;
    }
  }

  Future<void> _rename(TreatmentTemplate t) async {
    final name = await showCentersSheet<String>(
      context,
      builder: (_) => _NameSheet(title: context.tr('Rename'), initial: t.name),
    );
    if (name == null || name == t.name) return;
    await _save(t, name: name);
  }

  /// A name, then its first medicine: a template is never empty.
  Future<void> _create() async {
    final name = await showCentersSheet<String>(
      context,
      builder: (_) => _NameSheet(
        title: context.tr('New template'),
        hint: context.tr('Then add its first medicine.'),
        yes: context.tr('Next'),
      ),
    );
    if (name == null || !mounted) return;
    await showMedicineEditor(
      context,
      api: widget.medicationsApi,
      options: _options,
      setting: MedicationSetting.discharge,
      forTemplate: true,
      save: (draft) async {
        final made = await widget.api.create(
          name: name,
          items: [_asItem(draft)],
        );
        if (!mounted) return;
        if (made == null) return _load();
        setState(() => _templates = [made, ...?_templates]);
      },
    );
  }

  /// [old] may hold what the app does not show, such as a duration.
  Map<String, dynamic> _asItem(
    MedicationDraft d, [
    Map<String, dynamic>? old,
  ]) => {
    'duration_text': ?old?['duration_text'],
    ...d.toJson(),
    'start_date': null,
    'end_date': null,
    'patient_classification_id': null,
  };

  Future<void> _editItem(TreatmentTemplate t, int? index) async {
    final initial = index == null ? null : t.medicines[index];
    await showMedicineEditor(
      context,
      api: widget.medicationsApi,
      options: _options,
      setting: MedicationSetting.discharge,
      initial: initial,
      forTemplate: true,
      save: (draft) async {
        final items = [...t.items];
        if (index == null) {
          items.add(_asItem(draft));
        } else {
          items[index] = _asItem(draft, items[index]);
        }
        if (!await _save(t, items: items)) {
          throw Exception('template not saved');
        }
      },
    );
  }

  Future<void> _removeItem(TreatmentTemplate t, int index) async {
    if (t.items.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          key: const ValueKey('template-last-medicine'),
          content: Text(
            context.tr(
              'A template needs one medicine at least. Add another first, or delete the template.',
            ),
          ),
        ),
      );
      return;
    }
    final name = t.medicines[index].title;
    final sure = await askToDelete(
      context,
      title: context.tr('Remove {name}?').replaceAll('{name}', name),
      message: context
          .tr('It leaves the template {name}.')
          .replaceAll('{name}', t.name),
      yes: context.tr('Remove'),
    );
    if (!sure || !mounted) return;
    final items = [...t.items]..removeAt(index);
    await _save(t, items: items);
  }

  Future<void> _askDelete(TreatmentTemplate t) async {
    final sure = await askToDelete(
      context,
      title: context
          .tr('Delete the template {name}?')
          .replaceAll('{name}', t.name),
      message: context
          .tr(
            'Its medicines ({count}) go with it. Files where you used it stay as they are.',
          )
          .replaceAll('{count}', '${t.items.length}'),
    );
    if (sure && mounted) _delete(t);
  }

  void _delete(TreatmentTemplate t) {
    final list = _templates ?? <TreatmentTemplate>[];
    final at = list.indexWhere((o) => o.id == t.id);
    if (at < 0) return;
    setState(() => _templates = [...list]..removeAt(at));
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    final bar = messenger.showSnackBar(
      SnackBar(
        key: const ValueKey('template-deleted'),
        duration: widget.undoFor,
        // With an action a SnackBar stays by default; the delete waits for it.
        persist: false,
        content: Text(context.tr('Template deleted')),
        action: SnackBarAction(
          key: const ValueKey('template-undo'),
          label: context.tr('Undo'),
          onPressed: () {
            if (!mounted) return;
            final now = [...?_templates];
            now.insert(at.clamp(0, now.length), t);
            setState(() => _templates = now);
          },
        ),
      ),
    );
    bar.closed.then((reason) async {
      if (reason == SnackBarClosedReason.action) return;
      try {
        await widget.api.delete(t.id);
      } catch (_) {
        if (!mounted) return;
        final now = [...?_templates];
        now.insert(at.clamp(0, now.length), t);
        setState(() {
          _templates = now;
          _error = context.tr("Couldn't delete. Try again.");
        });
      }
    });
  }

  Widget _card(TreatmentTemplate t) => _TemplateCard(
    template: t,
    options: _options,
    busy: _busyId == t.id,
    onRename: () => _rename(t),
    onDelete: () => _askDelete(t),
    onEditItem: (i) => _editItem(t, i),
    onRemoveItem: (i) => _removeItem(t, i),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final list = _templates;
    final newTemplate = IntrinsicWidth(
      child: NLSecondaryButton(
        key: const ValueKey('my-templates-new'),
        icon: Icons.add_rounded,
        label: context.tr('New template'),
        onPressed: () => unawaited(_create()),
      ),
    );
    Widget body;
    final closed = _failed ? NoAccessView.ofAccount(context) : null;
    if (closed != null) {
      body = closed;
    } else if (_failed) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLNotice(
            kind: NLNoticeKind.danger,
            text: context.tr("Couldn't load. Try again."),
          ),
          const SizedBox(height: 12),
          NLSecondaryButton(
            key: const ValueKey('my-templates-retry'),
            icon: Icons.refresh_rounded,
            label: context.tr('Try again'),
            onPressed: _load,
          ),
        ],
      );
    } else if (list == null) {
      body = const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    } else if (list.isEmpty) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('Save a discharge list as a template to reuse it.'),
            key: const ValueKey('my-templates-empty'),
            style: type.body.copyWith(color: c.muted),
          ),
          const SizedBox(height: 12),
          newTemplate,
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[
            NLNotice(
              key: const ValueKey('my-templates-error'),
              kind: NLNoticeKind.danger,
              text: _error!,
            ),
            const SizedBox(height: 12),
          ],
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: newTemplate,
          ),
          const SizedBox(height: 12),
          if (context.isDesktopLayout)
            NLCardGrid(
              key: const ValueKey('my-templates-grid'),
              minItemWidth: 380,
              children: [for (final t in list) _card(t)],
            )
          else
            for (final t in list) ...[_card(t), const SizedBox(height: 12)],
        ],
      );
    }
    return NLPageScaffold(
      title: context.tr('My templates'),
      desktopMaxWidth: ContentWidth.dashboard,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: body,
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.template,
    required this.options,
    required this.busy,
    required this.onRename,
    required this.onDelete,
    required this.onEditItem,
    required this.onRemoveItem,
  });

  final TreatmentTemplate template;
  final MedicationOptions options;
  final bool busy;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  /// Null index adds a medicine.
  final void Function(int? index) onEditItem;
  final void Function(int index) onRemoveItem;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final t = template;
    final medicines = t.medicines;
    return NLCard(
      key: ValueKey('my-template-${t.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TemplateRow(
            template: t,
            onTap: busy ? null : onRename,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (busy)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                IconButton(
                  key: ValueKey('my-template-rename-${t.id}'),
                  tooltip: context.tr('Rename'),
                  icon: Icon(Icons.edit_outlined, color: c.muted, size: 20),
                  onPressed: busy ? null : onRename,
                ),
                IconButton(
                  key: ValueKey('my-template-delete-${t.id}'),
                  tooltip: context.tr('Delete'),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: c.danger,
                    size: 20,
                  ),
                  onPressed: busy ? null : onDelete,
                ),
              ],
            ),
          ),
          Divider(color: c.hairline, height: 1),
          for (final (i, medicine) in medicines.indexed)
            InkWell(
              key: ValueKey('my-template-item-${t.id}-$i'),
              onTap: busy ? null : () => onEditItem(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: TemplateMedicine(
                        medicine: medicine,
                        options: options,
                      ),
                    ),
                    IconButton(
                      key: ValueKey('my-template-remove-${t.id}-$i'),
                      tooltip: context.tr('Remove'),
                      icon: Icon(Icons.close_rounded, color: c.muted, size: 18),
                      onPressed: busy ? null : () => onRemoveItem(i),
                    ),
                  ],
                ),
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: ValueKey('my-template-add-${t.id}'),
              onPressed: busy ? null : () => onEditItem(null),
              icon: Icon(Icons.add_rounded, color: c.accent, size: 18),
              label: Text(
                context.tr('Add medicine'),
                style: type.body.copyWith(color: c.accent),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NameSheet extends StatefulWidget {
  const _NameSheet({
    required this.title,
    this.initial = '',
    this.hint,
    this.yes,
  });

  final String title;
  final String initial;
  final String? hint;

  /// The button's words, "Save" when null.
  final String? yes;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late final _name = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = context.tr('Enter a name.'));
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.title,
            style: type.heading2.copyWith(fontSize: 18, color: c.text),
          ),
          if (widget.hint case final hint?) ...[
            const SizedBox(height: 4),
            Text(hint, style: type.small.copyWith(color: c.muted)),
          ],
          const SizedBox(height: 12),
          NLTextField(
            key: const ValueKey('template-rename-name'),
            label: context.tr('Template name'),
            required: true,
            controller: _name,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _done(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            NLNotice(kind: NLNoticeKind.danger, text: _error!),
          ],
          const SizedBox(height: 16),
          ListenableBuilder(
            listenable: _name,
            builder: (context, _) => NLPrimaryButton(
              key: const ValueKey('template-rename-save'),
              icon: widget.yes == null
                  ? Icons.check_rounded
                  : Icons.arrow_forward_rounded,
              label: widget.yes ?? context.tr('Save'),
              missing: [
                if (_name.text.trim().isEmpty) context.tr('Template name'),
              ],
              onPressed: _done,
            ),
          ),
        ],
      ),
    );
  }
}
