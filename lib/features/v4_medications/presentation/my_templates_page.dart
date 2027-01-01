import 'package:egy_akin/app/network/page_reads.dart';
import 'package:egy_akin/app/shared/widgets/no_access_view.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart'
    show HomeSurface;
import 'package:egy_akin/features/v4_account/presentation/doctor_tool_parts.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../../v4_patient_file/presentation/widgets/patient_panel_parts.dart'
    show PatientPanel, panelGlass;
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

class _ProfileTemplatesCardState extends State<ProfileTemplatesCard>
    with StopsPageReads<ProfileTemplatesCard> {
  int? _mine;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await reading(widget.api.templates);
      if (mounted) setState(() => _mine = list.where((t) => !t.shared).length);
    } catch (_) {
      // Hidden when the list cannot load.
      if (mounted) setState(() => _failed = true);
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
    if (mine == null) {
      return _failed
          ? const SizedBox.shrink()
          : const DoctorToolSkeleton(DoctorToolShape.tile);
    }
    return DoctorToolTile(
      key: const ValueKey('profile-templates-card'),
      tapKey: const ValueKey('profile-templates'),
      icon: Icons.medication_outlined,
      title: context.tr('My templates'),
      detail: templatesCount(context, mine),
      onTap: _open,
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

class _MyTemplatesPageState extends State<MyTemplatesPage>
    with StopsPageReads<MyTemplatesPage> {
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
      final list = await reading(widget.api.templates);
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
    final list = _templates;
    void create() => unawaited(_create());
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
      body = const NLSkeleton(
        kind: NLSkeletonKind.cards,
        padding: EdgeInsets.zero,
      );
    } else if (list.isEmpty) {
      body = _NoTemplates(onCreate: create);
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
            const SizedBox(height: 14),
          ],
          _TemplatesBanner(count: list.length, onCreate: create),
          const SizedBox(height: 18),
          if (context.isDesktopLayout)
            NLCardGrid(
              key: const ValueKey('my-templates-grid'),
              minItemWidth: 380,
              children: [for (final t in list) _card(t)],
            )
          else
            for (final (i, t) in list.indexed) ...[
              if (i > 0) const SizedBox(height: 14),
              _card(t),
            ],
        ],
      );
    }
    return NLPageScaffold(
      title: context.tr('My templates'),
      maxWidth: 640,
      desktopMaxWidth: ContentWidth.dashboard,
      child: body,
    );
  }
}

/// The wine panel over the list: how many there are and a way to add one.
class _TemplatesBanner extends StatelessWidget {
  const _TemplatesBanner({required this.count, required this.onCreate});

  final int count;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final on = c.onPrimary;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: c.primaryGradient),
        child: Stack(
          children: [
            PositionedDirectional(
              end: -20,
              bottom: -30,
              child: ExcludeSemantics(
                child: Icon(
                  Icons.medication_rounded,
                  size: 130,
                  color: on.withValues(alpha: 0.06),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('Discharge medicines'),
                          style: type.small.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: on.withValues(alpha: 0.78),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          templatesCount(context, count),
                          style: type.heading2.copyWith(
                            fontSize: 19,
                            color: on,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 190),
                    child: Material(
                      color: c.paper,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        key: const ValueKey('my-templates-new'),
                        onTap: onCreate,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add_rounded,
                                size: 18,
                                color: NewLookColors.light.accent,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  context.tr('New template'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: type.label.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: c.paperText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Before the first template: what one is for and how to make it.
class _NoTemplates extends StatelessWidget {
  const _NoTemplates({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    Widget step(int n, String text) => Row(
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.accent.withValues(alpha: c.isDark ? 0.16 : 0.08),
            shape: BoxShape.circle,
          ),
          child: Text(
            '$n',
            style: type.label.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: c.accent,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: type.small.copyWith(
              fontWeight: FontWeight.w500,
              color: c.text,
            ),
          ),
        ),
      ],
    );
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: NLCard(
          padding: const EdgeInsets.fromLTRB(22, 30, 22, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ExcludeSemantics(
                  child: Container(
                    width: 112,
                    height: 112,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.accent.withValues(alpha: c.isDark ? 0.14 : 0.07),
                    ),
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        gradient: c.primaryGradient,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: c.primary.withValues(alpha: 0.25),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.medication_outlined,
                        size: 34,
                        color: c.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                context.tr('No templates yet'),
                textAlign: TextAlign.center,
                style: type.heading2.copyWith(fontSize: 20, color: c.text),
              ),
              const SizedBox(height: 6),
              Text(
                context.tr('Save a discharge list as a template to reuse it.'),
                key: const ValueKey('my-templates-empty'),
                textAlign: TextAlign.center,
                style: type.small.copyWith(color: c.muted),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.hairline),
                ),
                child: Column(
                  children: [
                    step(1, context.tr('Name your template')),
                    const SizedBox(height: 12),
                    step(2, context.tr('Then add its first medicine.')),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              NLPrimaryButton(
                key: const ValueKey('my-templates-new'),
                icon: Icons.add_rounded,
                arrow: false,
                height: 50,
                fontSize: 16,
                label: context.tr('New template'),
                onPressed: onCreate,
              ),
            ],
          ),
        ),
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
    Widget action(
      String key,
      String tip,
      IconData icon,
      Color color,
      VoidCallback onTap,
    ) => IconButton(
      key: ValueKey(key),
      tooltip: context.tr(tip),
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, color: color, size: 19),
      onPressed: busy ? null : onTap,
    );
    return NLCard(
      key: ValueKey('my-template-${t.id}'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: ValueKey('template-${t.id}'),
            onTap: busy ? null : onRename,
            borderRadius: BorderRadius.circular(NewLookMetrics.radius),
            child: Row(
              children: [
                const DoctorToolIcon(Icons.description_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.name,
                        style: type.label.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                      Text(
                        [
                          medicinesCount(context, t.items.length),
                          ?t.registryName,
                        ].join(' · '),
                        style: type.small.copyWith(
                          fontSize: 13,
                          color: c.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (busy)
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: c.accent,
                    ),
                  ),
                action(
                  'my-template-rename-${t.id}',
                  'Rename',
                  Icons.edit_outlined,
                  c.muted,
                  onRename,
                ),
                action(
                  'my-template-delete-${t.id}',
                  'Delete',
                  Icons.delete_outline_rounded,
                  c.danger,
                  onDelete,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Material(
            color: c.background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: c.hairline),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, medicine) in medicines.indexed) ...[
                  if (i > 0)
                    Divider(
                      color: c.hairline,
                      height: 1,
                      indent: 14,
                      endIndent: 14,
                    ),
                  InkWell(
                    key: ValueKey('my-template-item-${t.id}-$i'),
                    onTap: busy ? null : () => onEditItem(i),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        14,
                        10,
                        4,
                        10,
                      ),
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
                            icon: Icon(
                              Icons.close_rounded,
                              color: c.muted,
                              size: 18,
                            ),
                            onPressed: busy ? null : () => onRemoveItem(i),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          NLSecondaryButton(
            key: ValueKey('my-template-add-${t.id}'),
            icon: Icons.add_rounded,
            label: context.tr('Add medicine'),
            height: NewLookMetrics.denseButtonHeight,
            fontSize: 14,
            weight: FontWeight.w600,
            onPressed: busy ? null : () => onEditItem(null),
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
    final creating = widget.yes != null;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PatientPanel(
            borderRadius: BorderRadius.circular(22),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: panelGlass(radius: 15),
                      child: Icon(
                        creating ? Icons.post_add_rounded : Icons.edit_outlined,
                        size: 23,
                        color: c.panelText,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              widget.title,
                              style: type.heading2.copyWith(
                                fontSize: 19,
                                height: 1.25,
                                color: c.panelText,
                              ),
                            ),
                          ),
                          if (widget.hint case final hint?) ...[
                            const SizedBox(height: 3),
                            Text(
                              hint,
                              style: type.small.copyWith(
                                fontSize: 13,
                                color: c.panelMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                if (creating) ...[
                  const SizedBox(height: 14),
                  ListenableBuilder(
                    listenable: _name,
                    builder: (context, _) =>
                        _Steps(named: _name.text.trim().isNotEmpty),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          HomeSurface(
            padding: const EdgeInsets.all(14),
            child: NLTextField(
              key: const ValueKey('template-rename-name'),
              label: context.tr('Template name'),
              hint: creating
                  ? context.tr('e.g. Discharge after transplant')
                  : null,
              icon: Icons.bookmark_border_rounded,
              soft: true,
              required: true,
              controller: _name,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _done(),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            NLNotice(kind: NLNoticeKind.danger, text: _error!),
          ],
          const SizedBox(height: 18),
          ListenableBuilder(
            listenable: _name,
            builder: (context, _) => NLPrimaryButton(
              key: const ValueKey('template-rename-save'),
              icon: creating ? null : Icons.check_rounded,
              arrow: creating,
              height: 52,
              radius: 16,
              fontSize: 16,
              label: widget.yes ?? context.tr('Save'),
              showMissingLine: false,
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

/// The two steps of a new template, the first one under way. Once a name is
/// typed, the line to the second fills.
class _Steps extends StatelessWidget {
  const _Steps({required this.named});

  final bool named;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final duration = NewLookMetrics.reduceMotion(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    Widget step(int n, String label, double max, {required bool on}) =>
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: max),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: duration,
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? c.paper : Colors.white.withValues(alpha: .1),
                  shape: BoxShape.circle,
                ),
                child: on && named
                    ? Icon(
                        Icons.check_rounded,
                        size: 15,
                        color: NewLookColors.light.accent,
                      )
                    : Text(
                        '$n',
                        style: type.small.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: on ? NewLookColors.light.accent : c.panelMuted,
                        ),
                      ),
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.small.copyWith(
                    fontSize: 12.5,
                    fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                    color: on ? c.panelText : c.panelMuted,
                  ),
                ),
              ),
            ],
          ),
        );
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: panelGlass(radius: 14),
        child: LayoutBuilder(
          builder: (context, box) => Row(
            children: [
              step(1, context.tr('Template name'), box.maxWidth * .5, on: true),
              Expanded(
                child: Container(
                  height: 3,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: AnimatedFractionallySizedBox(
                    duration: duration,
                    curve: Curves.easeOut,
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: named ? 1 : .35,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.panelAccent,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                ),
              ),
              step(2, context.tr('Medicine'), box.maxWidth * .36, on: false),
            ],
          ),
        ),
      ),
    );
  }
}
