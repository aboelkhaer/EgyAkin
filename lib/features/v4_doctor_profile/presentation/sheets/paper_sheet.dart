import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/doctor_papers_api.dart';
import '../../data/doctor_papers_models.dart';
import '../../data/doctor_profile_models.dart';
import '../widgets/paper_parts.dart';
import '../widgets/profile_parts.dart';
import 'profile_entry_sheets.dart';
import 'profile_sheet_frame.dart';

/// "10.1000/xyz" from a DOI typed or pasted in any of its usual forms.
String plainDoi(String text) => text.trim().replaceFirst(
  RegExp(r'^(https?://(dx\.)?doi\.org/|doi:\s*)', caseSensitive: false),
  '',
);

/// Adds or edits a paper typed by hand: a thesis, a poster, or a paper that
/// is not on PubMed. Closes with my whole list.
class PaperSheet extends StatefulWidget {
  const PaperSheet({
    super.key,
    required this.api,
    required this.types,
    this.paper,
    this.now,
  });

  final DoctorPapersApi api;

  /// The kinds to choose from, from the server.
  final List<ProfileLabel> types;

  /// Null adds a new one.
  final ProfilePaper? paper;
  final DateTime? now;

  @override
  State<PaperSheet> createState() => _PaperSheetState();
}

class _PaperSheetState extends State<PaperSheet> {
  /// Keeps an address in its own order on an Arabic page.
  static String _ltr(String text) => '\u2066$text\u2069';

  static final _doiShape = RegExp(r'^10\.\d{4,9}/\S+$');

  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.paper?.title);
  late final _journal = TextEditingController(text: widget.paper?.journal);
  late final _year = TextEditingController(
    text: widget.paper?.year?.toString(),
  );
  late final _authors = TextEditingController(text: widget.paper?.authors);
  late final _doi = TextEditingController(text: widget.paper?.doi);
  late final _url = TextEditingController(text: widget.paper?.ownUrl);
  late String _type =
      widget.paper?.type ?? widget.types.firstOrNull?.key ?? 'paper';
  late final List<Object?> _before;

  List<Object?> get _now => [
    _type,
    for (final field in [_title, _journal, _year, _authors, _doi, _url])
      field.text.trim(),
  ];

  @override
  void initState() {
    super.initState();
    _before = _now;
  }

  @override
  void dispose() {
    for (final field in [_title, _journal, _year, _authors, _doi, _url]) {
      field.dispose();
    }
    super.dispose();
  }

  String? _doiProblem(String? value) {
    final doi = plainDoi(value ?? '');
    return doi.isEmpty || _doiShape.hasMatch(doi)
        ? null
        : context.tr('A DOI looks like 10.1000/xyz123');
  }

  String? _urlProblem(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    final uri = Uri.tryParse(text);
    final opens =
        uri != null &&
        (uri.isScheme('https') || uri.isScheme('http')) &&
        uri.host.contains('.');
    return opens
        ? null
        : context.tr('Write the whole link, starting with https://');
  }

  Future<MyPapers>? _save() {
    if (!_form.currentState!.validate()) return null;
    return widget.api.save(
      PaperDraft(
        title: _title.text,
        type: _type,
        journal: _journal.text,
        year: int.tryParse(_year.text),
        authors: _authors.text,
        doi: plainDoi(_doi.text),
        url: _url.text,
      ),
      id: widget.paper?.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.paper?.id;
    return ProfileSheetFrame<MyPapers>(
      icon: Icons.article_outlined,
      title: context.tr(id == null ? 'Add a paper by hand' : 'Edit paper'),
      subtitle: id == null
          ? context.tr('For work that is not on PubMed')
          : null,
      isDirty: () => !sameValues(_before, _now),
      onSave: _save,
      fields: _title,
      missing: () => [if (_title.text.trim().isEmpty) context.tr('Title')],
      onDelete: id == null ? null : () => widget.api.delete(id),
      deleteQuestion: context.tr('Delete this paper?'),
      child: Form(
        key: _form,
        // A red line goes as soon as the value is right.
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.types.isNotEmpty) ...[
              _types(context),
              const SizedBox(height: 14),
            ],
            _Group(
              icon: Icons.menu_book_outlined,
              title: context.tr('Publication details'),
              children: [
                NLTextField(
                  key: const ValueKey('paper-title'),
                  label: context.tr('Title'),
                  icon: Icons.title_rounded,
                  soft: true,
                  required: true,
                  controller: _title,
                  inputFormatters: [LengthLimitingTextInputFormatter(500)],
                  validator: (v) => filledProblem(context, v),
                ),
                NLTextField(
                  key: const ValueKey('paper-journal'),
                  label: context.tr('Journal, conference or university'),
                  icon: Icons.account_balance_outlined,
                  soft: true,
                  controller: _journal,
                  inputFormatters: [LengthLimitingTextInputFormatter(200)],
                ),
                ProfileYearField(
                  key: const ValueKey('paper-year'),
                  label: context.tr('Year'),
                  soft: true,
                  controller: _year,
                  // A paper can carry next year's date.
                  validator: (v) => yearProblem(
                    context,
                    v,
                    last: (widget.now ?? DateTime.now()).year + 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _Group(
              icon: Icons.link_rounded,
              title: context.tr('Authors and links'),
              children: [
                NLTextField(
                  key: const ValueKey('paper-authors'),
                  label: context.tr('Authors'),
                  icon: Icons.group_outlined,
                  soft: true,
                  hint: context.tr('For example: Ali M, Fathy MA'),
                  controller: _authors,
                  inputFormatters: [LengthLimitingTextInputFormatter(500)],
                ),
                NLTextField(
                  key: const ValueKey('paper-doi'),
                  label: 'DOI',
                  icon: Icons.tag_rounded,
                  soft: true,
                  hint: _ltr('10.1000/xyz123'),
                  controller: _doi,
                  ltr: true,
                  inputFormatters: [LengthLimitingTextInputFormatter(255)],
                  validator: _doiProblem,
                ),
                NLTextField(
                  key: const ValueKey('paper-url'),
                  label: context.tr('Link'),
                  icon: Icons.public_rounded,
                  soft: true,
                  hint: _ltr('https://'),
                  controller: _url,
                  ltr: true,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [LengthLimitingTextInputFormatter(500)],
                  validator: _urlProblem,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The kinds side by side, as many in a row as fit with their names whole.
  Widget _types(BuildContext context) {
    final lang = profileLanguage(context);
    final kinds = widget.types;
    return Semantics(
      label: context.tr('Type'),
      container: true,
      explicitChildNodes: true,
      child: LayoutBuilder(
        builder: (context, box) {
          const gap = 8.0;
          final scale = MediaQuery.textScalerOf(context).scale(1);
          final fit = ((box.maxWidth + gap) / (78 * scale + gap)).floor();
          final columns = kinds.length <= fit
              ? kinds.length
              : fit.clamp(1, kinds.length == 4 ? 2 : 3);
          final width = (box.maxWidth - gap * (columns - 1)) / columns;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final kind in kinds)
                SizedBox(
                  // Rounding must not push the last one to the next row.
                  width: width - .01,
                  child: _TypeTile(
                    key: ValueKey('paper-type-${kind.key}'),
                    icon: paperIcon(kind.key),
                    label: kind.labelFor(lang),
                    selected: kind.key == _type,
                    onTap: () => setState(() => _type = kind.key),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// One kind of paper to choose.
class _TypeTile extends StatelessWidget {
  const _TypeTile({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final shape = BorderRadius.circular(16);
    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: NewLookMetrics.reduceMotion(context)
            ? Duration.zero
            : NewLookMetrics.tap,
        decoration: BoxDecoration(
          color: selected ? null : c.field,
          gradient: selected ? c.primaryGradient : null,
          borderRadius: shape,
          border: Border.all(color: selected ? Colors.transparent : c.hairline),
          boxShadow: selected ? homeShadow(c, tint: c.primary) : null,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
              child: Column(
                children: [
                  Icon(
                    icon,
                    size: 22,
                    color: selected ? c.onPrimary : c.accent,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.nlType.label.copyWith(
                      fontSize: 13,
                      color: selected ? c.onPrimary : c.text,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A card of fields that belong together.
class _Group extends StatelessWidget {
  const _Group({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return HomeSurface(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              NLIconTile(icon, size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: context.nlType.label.copyWith(
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                ),
              ),
            ],
          ),
          for (final child in children) ...[const SizedBox(height: 14), child],
        ],
      ),
    );
  }
}
