import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_account/presentation/doctor_tool_parts.dart';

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
  bool _failed = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    widget.api.researchProfile().then(
      (p) {
        if (!mounted) return;
        _name.text = p.publicationName ?? '';
        _orcid.text = p.orcid ?? '';
        setState(() => _loaded = true);
      },
      onError: (Object _) {
        if (mounted) setState(() => _failed = true);
      },
    );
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
    if (!_loaded) {
      return _failed
          ? const SizedBox.shrink()
          : const DoctorToolSkeleton(DoctorToolShape.research);
    }
    final c = context.nl;
    final type = context.nlType;
    return Form(
      key: _form,
      child: DoctorToolCard(
        key: const ValueKey('research-profile-card'),
        icon: Icons.menu_book_outlined,
        title: context.tr('Research'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: c.segmentTrack,
            borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
          ),
          child: Text(
            context.tr('Optional'),
            style: type.small.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.muted,
            ),
          ),
        ),
        children: [
          NLTextField(
            key: const ValueKey('publication-name'),
            label: context.tr('Name as it should appear on papers'),
            controller: _name,
            validator: _checkName,
            ltr: true,
          ),
          const SizedBox(height: 6),
          Text(
            context.tr('Latin letters, e.g. Mohamed A. Ali'),
            style: type.small.copyWith(fontSize: 12, color: c.muted),
          ),
          const SizedBox(height: 14),
          NLTextField(
            key: const ValueKey('orcid'),
            label: 'ORCID',
            controller: _orcid,
            validator: _checkOrcid,
            hint: '0000-0000-0000-0000',
            ltr: true,
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            enableSuggestions: false,
          ),
          const SizedBox(height: 18),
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
              height: 48,
              fontSize: 15,
              loading: _saving,
              onPressed: _saving ? null : _save,
            ),
        ],
      ),
    );
  }
}
