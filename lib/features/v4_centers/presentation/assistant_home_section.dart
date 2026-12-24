import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_patient_api/patient_api_models.dart' as v4;
import '../../v4_patients_list/presentation/patients_list_page.dart';
import '../data/centers_api.dart';
import 'assistant_banner.dart';

/// Home of a data assistant: whose cases they enter, New patient, and the
/// latest of those cases. A doctor's own numbers would all be zero here.
class AssistantHomeSection extends StatefulWidget {
  const AssistantHomeSection({
    super.key,
    required this.api,
    required this.loadCases,
    required this.onOpen,
    required this.onNewPatient,
    required this.onSeeAll,
    this.reloadOn,
  });

  final CentersApi api;
  final Future<List<v4.PatientListItem>> Function() loadCases;
  final ValueChanged<v4.PatientListItem> onOpen;
  final VoidCallback onNewPatient;
  final VoidCallback onSeeAll;

  /// What Home was drawn from: a new answer (pull to refresh, a patient
  /// added) reads the cases again.
  final Object? reloadOn;

  static const _shown = 8;

  @override
  State<AssistantHomeSection> createState() => _AssistantHomeSectionState();
}

class _AssistantHomeSectionState extends State<AssistantHomeSection> {
  List<v4.PatientListItem>? _cases;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(AssistantHomeSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.reloadOn, widget.reloadOn)) unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final cases = await widget.loadCases();
      if (!mounted) return;
      setState(() {
        _cases = cases;
        _failed = false;
      });
    } catch (_) {
      // The cases already on the screen stay.
      if (mounted && _cases == null) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) => NewLookTheme(
    child: Builder(
      builder: (context) => Column(
        key: const ValueKey('assistant-home'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AssistantBanner(api: widget.api),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: NLPrimaryButton(
                key: const ValueKey('assistant-new-patient'),
                label: context.tr(AppStrings.newPatient),
                icon: Icons.person_add_alt_1_outlined,
                arrow: false,
                onPressed: widget.onNewPatient,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _list(context),
        ],
      ),
    ),
  );

  Widget _list(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final cases = _cases;
    return Column(
      key: const ValueKey('assistant-cases'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.folder_shared_outlined, size: 22, color: c.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.tr('Cases you enter'),
                style: type.label.copyWith(color: c.text),
              ),
            ),
            if (cases != null && cases.isNotEmpty)
              TextButton.icon(
                key: const ValueKey('assistant-see-all'),
                onPressed: widget.onSeeAll,
                icon: const Icon(Icons.list_alt_rounded, size: 18),
                label: Text(context.tr(AppStrings.seeAll)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (_failed)
          NLSecondaryButton(
            key: const ValueKey('assistant-cases-retry'),
            label: context.tr("Couldn't load. Try again."),
            leading: const Icon(Icons.refresh_rounded),
            onPressed: () {
              setState(() => _failed = false);
              unawaited(_load());
            },
          )
        else if (cases == null)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
        else if (cases.isEmpty)
          Text(
            context.tr(
              'No cases yet. The patients you add for your doctor show here.',
            ),
            key: const ValueKey('assistant-cases-none'),
            style: type.small.copyWith(color: c.muted),
          )
        else
          for (final item in cases.take(AssistantHomeSection._shown))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: PatientListRow(
                item: item,
                onTap: () => widget.onOpen(item),
              ),
            ),
      ],
    );
  }
}
