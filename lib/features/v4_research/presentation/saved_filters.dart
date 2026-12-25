import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../all_doctors_patients/domain/patient_filter_text.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../data/research_api.dart';

/// Asks for a saved filter's name (spec 5.5). Null when cancelled.
Future<String?> askFilterName(BuildContext context, {String? initial}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _FilterNameDialog(initial: initial),
    );

class _FilterNameDialog extends StatefulWidget {
  const _FilterNameDialog({this.initial});

  final String? initial;

  @override
  State<_FilterNameDialog> createState() => _FilterNameDialogState();
}

class _FilterNameDialogState extends State<_FilterNameDialog> {
  late final _name = TextEditingController(text: widget.initial ?? '');

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() {
    final name = _name.text.trim();
    if (name.isNotEmpty) Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _name,
    builder: (context, _) => _dialog(context),
  );

  Widget _dialog(BuildContext context) => NLDialog(
    title: context.tr(
      widget.initial == null ? 'Save this filter' : 'Rename filter',
    ),
    icon: Icons.bookmark_add_outlined,
    primaryLabel: context.tr('Save'),
    primaryLeading: Icons.check_rounded,
    primaryKey: const ValueKey('filter-name-save'),
    onPrimary: _done,
    missing: [if (_name.text.trim().isEmpty) context.tr('Name')],
    secondaryLabel: context.tr('Cancel'),
    secondaryLeading: Icons.close_rounded,
    onSecondary: () => Navigator.of(context).pop(),
    child: TextField(
      key: const ValueKey('filter-name'),
      controller: _name,
      autofocus: true,
      maxLength: 60,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _done(),
      decoration: InputDecoration(hintText: '${context.tr('Name')} *'),
    ),
  );
}

enum SavedFilterAction { rename, delete }

/// What a saved filter holds, in a line: "CKD · G3b · Below minimum".
String savedFilterContents(BuildContext context, SavedFilter f) {
  final d = f.definition;
  final sheet = d['sheet'];
  Iterable<String> list(String key) => '${d[key] ?? ''}'
      .split(',')
      .map((v) => v.trim())
      .where((v) => v.isNotEmpty);
  String ends(Object? range) => filterValueText(
    null,
    range is Map
        ? FilterRange(
            from: range['from']?.toString(),
            to: range['to']?.toString(),
          ).raw
        : '${range ?? ''}',
    tr: context.tr,
    date: context.nlDates().format,
  );
  final more = sheet is Map
      ? sheet.keys.where((k) => !const {'7', '8', '9906'}.contains('$k'))
      : const <Object>[];
  return [
    for (final key in list('classification')) key.toUpperCase(),
    for (final key in list('stage'))
      key == 'none'
          ? context.tr('No stage')
          : key.split('_').last.toUpperCase(),
    if (sheet is Map) ...[
      if (sheet['9906'] != null)
        '${context.tr('Last eGFR')} ${ends(sheet['9906'])}',
      if (sheet['8'] != null) context.tr('${sheet['8']}'),
      if (sheet['7'] != null) '${context.tr('Age')} ${ends(sheet['7'])}',
    ],
    ...list('icd10'),
    ...list('country'),
    for (final code in list('nationality'))
      '${context.tr('Nationality')}: $code',
    for (final key in list('region')) context.tr(savedRegionName(key)),
    if (d['center_id'] != null) context.tr('Center'),
    if (d['study_id'] != null) context.tr('Study'),
    if (d['minimum_complete'] != null) context.tr('Below minimum'),
    if (d['follow_up_due'] != null) context.tr('Follow-up due'),
    if (more.isNotEmpty) context.tr('More'),
  ].join(' · ');
}

/// "north_america" → "North America", as the filter sheet names it.
String savedRegionName(String key) {
  if (key == 'arab') return 'Arab countries';
  return key
      .split('_')
      .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
      .join(' ');
}

/// The "Saved" chips above a patients list. Tap applies (tap again
/// clears); ⋮ beside each (or a long press) shows what it holds, and
/// renames or deletes it.
class SavedFiltersRow extends StatelessWidget {
  const SavedFiltersRow({
    super.key,
    required this.filters,
    required this.activeId,
    required this.onTap,
    required this.onAction,
    this.activeCount,
  });

  final List<SavedFilter> filters;
  final String? activeId;

  /// The open list's total, shown on the active chip.
  final int? activeCount;
  final ValueChanged<SavedFilter> onTap;
  final void Function(SavedFilter, SavedFilterAction) onAction;

  Future<void> _menu(BuildContext context, SavedFilter f) async {
    final contents = savedFilterContents(context, f);
    final action = await showCentersSheet<SavedFilterAction>(
      context,
      builder: (sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(
              f.name,
              style: sheet.nlType.label.copyWith(fontWeight: FontWeight.w700),
            ),
            subtitle: contents.isEmpty
                ? null
                : Text(contents, key: const ValueKey('saved-filter-contents')),
          ),
          ListTile(
            key: const ValueKey('saved-filter-rename'),
            leading: const Icon(Icons.edit_outlined),
            title: Text(sheet.tr('Rename')),
            onTap: () => Navigator.of(sheet).pop(SavedFilterAction.rename),
          ),
          ListTile(
            key: const ValueKey('saved-filter-delete'),
            leading: Icon(Icons.delete_outline, color: sheet.nl.danger),
            title: Text(
              sheet.tr('Delete'),
              style: TextStyle(color: sheet.nl.danger),
            ),
            onTap: () => Navigator.of(sheet).pop(SavedFilterAction.delete),
          ),
        ],
      ),
    );
    if (action != null) onAction(f, action);
  }

  @override
  Widget build(BuildContext context) {
    if (filters.isEmpty) return const SizedBox.shrink();
    final c = context.nl;
    final type = context.nlType;
    return SingleChildScrollView(
      key: const ValueKey('saved-filters'),
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Text(context.tr('Saved'), style: type.small.copyWith(color: c.muted)),
          for (final f in filters) ...[
            const SizedBox(width: 6),
            GestureDetector(
              onLongPress: () => _menu(context, f),
              // For the mouse only: a long press opens the menu.
              child: Tooltip(
                message: savedFilterContents(context, f),
                triggerMode: TooltipTriggerMode.manual,
                child: ChoiceChip(
                  key: ValueKey('saved-filter-${f.id}'),
                  selected: f.id == activeId,
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  backgroundColor: c.segmentTrack,
                  onSelected: (_) => onTap(f),
                  label: Text(
                    _label(f),
                    style: type.small.copyWith(fontSize: 12),
                  ),
                ),
              ),
            ),
            IconButton(
              key: ValueKey('saved-filter-menu-${f.id}'),
              tooltip: '${context.tr('Options')}: ${f.name}',
              visualDensity: VisualDensity.compact,
              onPressed: () => _menu(context, f),
              icon: Icon(Icons.more_vert_rounded, size: 18, color: c.muted),
            ),
          ],
        ],
      ),
    );
  }

  String _label(SavedFilter f) {
    final n = f.id == activeId ? activeCount ?? f.lastCount : f.lastCount;
    return n == null ? f.name : '${f.name} · $n';
  }
}
