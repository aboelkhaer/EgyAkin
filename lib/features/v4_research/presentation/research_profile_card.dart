import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../data/research_api.dart';

/// Profile → Research (spec 5.8): the name to print on papers and the
/// ORCID iD, both optional. Hidden until (or unless) the server answers.
class ResearchProfileCard extends StatefulWidget {
  const ResearchProfileCard({super.key, required this.api});

  final ResearchApi api;

  @override
  State<ResearchProfileCard> createState() => _ResearchProfileCardState();
}

class _ResearchProfileCardState extends State<ResearchProfileCard> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _orcid = TextEditingController();
  bool _loaded = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    widget.api.researchProfile().then((p) {
      if (!mounted) return;
      _name.text = p.publicationName ?? '';
      _orcid.text = p.orcid ?? '';
      setState(() => _loaded = true);
    }, onError: (Object _) {});
  }

  @override
  void dispose() {
    _name.dispose();
    _orcid.dispose();
    super.dispose();
  }

  String? _checkName(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return null;
    return RegExp(r"^[A-Za-z][A-Za-z .,'-]*$").hasMatch(t)
        ? null
        : context.tr('Use Latin letters.');
  }

  String? _checkOrcid(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return null;
    return isValidOrcid(t)
        ? null
        : context.tr('Check the ORCID iD (0000-0000-0000-0000).');
  }

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _save() async {
    if (_saving) return;
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final saved = context.tr('Saved');
    final failed = context.tr("Couldn't save. Try again.");
    String? orNull(String s) => s.trim().isEmpty ? null : s.trim();
    try {
      await widget.api.saveResearchProfile(
        ResearchProfile(
          publicationName: orNull(_name.text),
          orcid: orNull(_orcid.text)?.toUpperCase(),
        ),
      );
      if (mounted) _snack(saved);
    } catch (_) {
      if (mounted) _snack(failed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const SizedBox.shrink();
    final c = context.nl;
    final type = context.nlType;
    return NLCard(
      key: const ValueKey('research-profile-card'),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.menu_book_outlined, color: c.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr('Research'),
                    style: type.label.copyWith(color: c.text),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('publication-name'),
              controller: _name,
              validator: _checkName,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: context.tr('Name as it should appear on papers'),
                helperText: context.tr('Latin letters, e.g. Mohamed A. Ali'),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('orcid'),
              controller: _orcid,
              validator: _checkOrcid,
              textDirection: TextDirection.ltr,
              keyboardType: TextInputType.visiblePassword,
              decoration: const InputDecoration(
                labelText: 'ORCID',
                hintText: '0000-0000-0000-0000',
              ),
            ),
            const SizedBox(height: 16),
            // The desktop page has its own Save: this one says what it saves
            // and stays small beside it.
            if (context.isDesktopLayout)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IntrinsicWidth(
                  child: NLSecondaryButton(
                    key: const ValueKey('research-profile-save'),
                    label: context.tr('Save research details'),
                    icon: Icons.check_rounded,
                    height: NewLookMetrics.denseButtonHeight,
                    fontSize: 14,
                    onPressed: _saving ? null : _save,
                  ),
                ),
              )
            else
              NLPrimaryButton(
                key: const ValueKey('research-profile-save'),
                label: context.tr('Save'),
                icon: Icons.check_rounded,
                arrow: false,
                loading: _saving,
                onPressed: _saving ? null : _save,
              ),
          ],
        ),
      ),
    );
  }
}
