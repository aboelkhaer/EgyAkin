import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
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
    primaryKey: const ValueKey('filter-name-save'),
    onPrimary: _done,
    missing: [if (_name.text.trim().isEmpty) context.tr('Name')],
    secondaryLabel: context.tr('Cancel'),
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

/// The "Saved" chips above a patients list. Tap applies (tap again
/// clears), long-press offers rename / delete.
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
    final action = await showCentersSheet<SavedFilterAction>(
      context,
      builder: (sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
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
              child: ChoiceChip(
                key: ValueKey('saved-filter-${f.id}'),
                selected: f.id == activeId,
                onSelected: (_) => onTap(f),
                label: Text(
                  _label(f),
                  style: type.small.copyWith(fontSize: 12),
                ),
              ),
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
