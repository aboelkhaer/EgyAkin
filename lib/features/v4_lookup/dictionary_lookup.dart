import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../exports.dart';
import '../v4_centers/presentation/widgets/choice_row.dart';
import '../v4_patient_api/patient_api_models.dart' show DictionaryItem;
import '../v4_patient_api/patient_api_v4.dart';
import 'lookup_cubit.dart';

/// The app's dictionary search: `GET v4/dictionaries/{key}/items`.
DictionarySearch defaultDictionarySearch() =>
    (key, search) => sl<PatientApiV4>().dictionaryItems(key, search: search);

/// Items picked in this run, so a saved code shows its title again.
final Map<String, DictionaryItem> _picked = {};

/// The item for a saved [code]: the picked one when known, else the code.
DictionaryItem dictionaryItemFor(String code) =>
    _picked[code] ?? DictionaryItem(code: code, label: code);

/// Keeps the title of a code the server named, for the next time it shows.
void rememberDictionaryItem(DictionaryItem item) {
  if (item.label != item.code) _picked[item.code] = item;
}

/// Codes looked up once already, found or not, by dictionary.
final Set<String> _looked = {};

/// Finds the title of a saved [code] by searching the dictionary for it.
/// True when there is a new title to show.
Future<bool> loadDictionaryItem(
  String dictionaryKey,
  String code, {
  DictionarySearch? search,
}) async {
  if (_picked.containsKey(code) || code.length < 2) return false;
  if (search == null && !sl.isRegistered<PatientApiV4>()) return false;
  if (!_looked.add('$dictionaryKey|$code')) return false;
  try {
    final found = await (search ?? defaultDictionarySearch())(
      dictionaryKey,
      code,
    );
    for (final item in found) {
      if (item.code != code) continue;
      rememberDictionaryItem(item);
      return true;
    }
  } catch (_) {
    // The code itself stays on screen; the next opening tries again.
    _looked.remove('$dictionaryKey|$code');
  }
  return false;
}

/// "France", or "N18.4 · Chronic kidney disease, stage 4": a country's
/// letters say nothing to a doctor, an ICD-10 code does.
String dictionaryItemText(
  String dictionaryKey,
  DictionaryItem item,
  String lang,
) {
  if (item.label == item.code) return item.code;
  // The doctor's own words, with no code.
  if (item.code.isEmpty) return item.label;
  final label = dictionaryLabel(item, lang);
  return dictionaryKey == 'countries' ? label : '${item.code} · $label';
}

String dictionaryLabel(DictionaryItem item, String lang) =>
    lang == 'ar' && item.labelAr != null ? item.labelAr! : item.label;

/// Opens the search sheet; returns the picked item (single) or null. With
/// [freeText] the typed words can be used as they are: an item with no code.
Future<DictionaryItem?> showDictionaryLookup(
  BuildContext context, {
  required String dictionaryKey,
  DictionarySearch? search,
  Set<String> exclude = const {},
  bool freeText = false,
}) => showCentersSheet<DictionaryItem>(
  context,
  builder: (_) => BlocProvider(
    create: (_) => LookupCubit(
      search ?? defaultDictionarySearch(),
      dictionaryKey,
      track: (e, p) => unawaited(AppAnalytics.track(e, p)),
    ),
    child: DictionaryLookupSheet(exclude: exclude, freeText: freeText),
  ),
);

class DictionaryLookupSheet extends StatelessWidget {
  const DictionaryLookupSheet({
    super.key,
    this.exclude = const {},
    this.freeText = false,
  });

  /// Codes already chosen (multi-select).
  final Set<String> exclude;

  /// The typed words are an answer too.
  final bool freeText;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    return BlocBuilder<LookupCubit, LookupState>(
      builder: (context, s) {
        final cubit = context.read<LookupCubit>();
        final items = s.items.where((i) => !exclude.contains(i.code)).toList();
        final words = s.query.trim();
        return SingleChildScrollView(
          key: const ValueKey('lookup-sheet'),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NLTextField(
                key: const ValueKey('lookup-search'),
                label: context.tr('Search'),
                hint: context.tr('Name or code'),
                autofocus: true,
                onChanged: cubit.setQuery,
                suffixIcon: const Icon(Icons.search_rounded, size: 20),
              ),
              const SizedBox(height: 12),
              if (freeText && words.isNotEmpty)
                InkWell(
                  key: const ValueKey('lookup-free'),
                  onTap: () => Navigator.of(
                    context,
                  ).pop(DictionaryItem(code: '', label: words)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18, color: c.accent),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context
                                .tr('Write it as “{words}”')
                                .replaceAll('{words}', words),
                            style: type.small.copyWith(
                              fontWeight: FontWeight.w600,
                              color: c.text,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (s.status == LookupStatus.searching)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              else if (s.status == LookupStatus.failed) ...[
                NLNotice(
                  text: context.tr("Couldn't load. Try again."),
                  kind: NLNoticeKind.warning,
                  icon: Icons.warning_amber_rounded,
                ),
                const SizedBox(height: 8),
                NLSecondaryButton(
                  key: const ValueKey('lookup-retry'),
                  label: context.tr('Retry'),
                  icon: Icons.refresh_rounded,
                  onPressed: cubit.retry,
                ),
              ] else if (s.status == LookupStatus.done && items.isEmpty)
                Text(
                  context.tr('No match. Check spelling or try the code.'),
                  key: const ValueKey('lookup-none'),
                  style: type.small.copyWith(color: c.muted),
                )
              else
                for (final item in items)
                  InkWell(
                    key: ValueKey('lookup-item-${item.code}'),
                    onTap: () => Navigator.of(context).pop(item),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 64,
                            child: Text(
                              item.code,
                              textDirection: TextDirection.ltr,
                              style: type.small.copyWith(
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.w600,
                                color: c.accent,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              dictionaryLabel(item, lang),
                              style: type.small.copyWith(color: c.text),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}

/// A field that opens the dictionary search (spec 2.9, ICD-10 first).
/// Single: the chosen item is the field value. Multiple: chips with ×.
class DictionaryLookupField extends StatefulWidget {
  const DictionaryLookupField({
    super.key,
    required this.dictionaryKey,
    required this.label,
    required this.values,
    required this.onChanged,
    this.multiple = false,
    this.enabled = true,
    this.search,
    this.hint,
    this.automatic = const {},
    this.freeText = false,
  });

  final String dictionaryKey;

  /// The doctor may write words that are not in the dictionary: they come as
  /// an item with no code.
  final bool freeText;

  /// In place of "Search name or code".
  final String? hint;

  /// Codes that came from another answer → where from.
  final Map<String, String> automatic;
  final String label;

  /// Chosen items. An item known only by its code has its code as label.
  final List<DictionaryItem> values;
  final ValueChanged<List<DictionaryItem>> onChanged;
  final bool multiple;
  final bool enabled;
  final DictionarySearch? search;

  @override
  State<DictionaryLookupField> createState() => _DictionaryLookupFieldState();
}

class _DictionaryLookupFieldState extends State<DictionaryLookupField> {
  @override
  void initState() {
    super.initState();
    _loadTitles();
  }

  @override
  void didUpdateWidget(DictionaryLookupField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadTitles();
  }

  /// A saved code comes without its title.
  void _loadTitles() {
    for (final v in widget.values) {
      if (v.label != v.code || v.code.isEmpty) continue;
      unawaited(
        loadDictionaryItem(
          widget.dictionaryKey,
          v.code,
          search: widget.search,
        ).then((found) {
          if (found && mounted) setState(() {});
        }),
      );
    }
  }

  Future<void> _pick(BuildContext context) async {
    final item = await showDictionaryLookup(
      context,
      dictionaryKey: widget.dictionaryKey,
      search: widget.search,
      exclude: widget.multiple
          ? {for (final v in widget.values) v.code}
          : const {},
      freeText: widget.freeText,
    );
    if (item == null) return;
    if (item.code.isNotEmpty) _picked[item.code] = item;
    widget.onChanged(widget.multiple ? [...widget.values, item] : [item]);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final DictionaryLookupField(
      :dictionaryKey,
      :label,
      :multiple,
      :enabled,
      :onChanged,
      :automatic,
    ) = widget;
    // A title found since then wins over the bare code.
    final values = [
      for (final v in widget.values)
        v.label == v.code ? dictionaryItemFor(v.code) : v,
    ];
    final single = !multiple && values.isNotEmpty ? values.first : null;
    String text(DictionaryItem i) => dictionaryItemText(dictionaryKey, i, lang);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label.isNotEmpty) ...[
          Text(label, style: type.small.copyWith(color: c.muted)),
          const SizedBox(height: 6),
        ],
        InkWell(
          key: ValueKey('lookup-field-$dictionaryKey'),
          borderRadius: BorderRadius.circular(NewLookMetrics.radius),
          onTap: enabled ? () => _pick(context) : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: c.border),
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    single != null
                        ? text(single)
                        : widget.hint ?? context.tr('Search name or code'),
                    style: type.small.copyWith(
                      color: single != null ? c.text : c.muted,
                    ),
                  ),
                ),
                if (single != null && enabled)
                  Semantics(
                    button: true,
                    label: context.tr('Remove'),
                    child: InkWell(
                      key: const ValueKey('lookup-clear'),
                      onTap: () => onChanged(const []),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: c.muted,
                      ),
                    ),
                  )
                else
                  Icon(Icons.search_rounded, size: 18, color: c.muted),
              ],
            ),
          ),
        ),
        if (multiple && values.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final v in values)
                InputChip(
                  key: ValueKey('lookup-chip-${v.code}'),
                  avatar: automatic.containsKey(v.code)
                      ? Icon(
                          Icons.auto_awesome_rounded,
                          key: ValueKey('lookup-auto-${v.code}'),
                          size: 14,
                          color: c.info,
                        )
                      : null,
                  label: Text(
                    text(v),
                    style: type.small.copyWith(fontSize: 12),
                  ),
                  onDeleted: enabled
                      ? () => onChanged([
                          for (final o in values)
                            if (o.code != v.code) o,
                        ])
                      : null,
                ),
            ],
          ),
          for (final v in values)
            if (automatic[v.code] case final from?)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: NLOwnText(
                  '${v.code}: $from',
                  key: ValueKey('lookup-auto-from-${v.code}'),
                  style: type.small.copyWith(fontSize: 12, color: c.muted),
                ),
              ),
        ],
      ],
    );
  }
}
