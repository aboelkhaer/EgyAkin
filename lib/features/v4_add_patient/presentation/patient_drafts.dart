import 'package:egy_akin/app/services/kept_drafts.dart';
import 'package:egy_akin/app/services/kept_form.dart';
import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import 'add_patient_v4_cubit.dart';

const _scope = 'new-patient:';

/// The place of one new patient's draft on this device.
String patientDraftScope(String clientId) => '$_scope$clientId';

Future<void> keepPatientDraft(AddPatientV4Cubit cubit) {
  final form = KeptForm(patientDraftScope(cubit.clientId))
    ..write(cubit.toDraft());
  return form.flush();
}

/// The new patients the doctor kept as drafts, offered until something is
/// typed for another one.
class PatientDraftsNotice extends StatefulWidget {
  const PatientDraftsNotice({super.key});

  @override
  State<PatientDraftsNotice> createState() => _PatientDraftsNoticeState();
}

class _PatientDraftsNoticeState extends State<PatientDraftsNotice> {
  List<({String scope, Map<String, dynamic> draft})> _drafts = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_read());
  }

  Future<void> _read() async {
    if (!sl.isRegistered<KeptDrafts>()) return;
    final kept = await sl<KeptDrafts>().readAll();
    if (!mounted) return;
    setState(
      () => _drafts = [
        for (final e in kept.entries)
          if (e.key.startsWith(_scope)) (scope: e.key, draft: e.value),
      ],
    );
  }

  Future<void> _delete(String scope) async {
    final yes = await askToDelete(
      context,
      title: context.tr('Delete this draft?'),
      message: context.tr('What was typed for this patient is lost.'),
    );
    if (!yes || !mounted) return;
    await KeptForm(scope).remove();
    if (mounted) {
      setState(() => _drafts = [..._drafts.where((d) => d.scope != scope)]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final typed = context.select<AddPatientV4Cubit, bool>(
      (c) => c.state.hasTyped,
    );
    if (typed || _drafts.isEmpty) return const SizedBox.shrink();
    final c = context.nl;
    final type = context.nlType;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        key: const ValueKey('add-drafts'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Patients kept as drafts'),
            style: type.label.copyWith(color: c.text),
          ),
          for (final (:scope, :draft) in _drafts)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Expanded(
                    child: switch ('${draft['name'] ?? ''}'.trim()) {
                      '' => Text(
                        context.tr('No name yet'),
                        style: type.body.copyWith(color: c.muted),
                      ),
                      final name => NLOwnText(
                        name,
                        maxLines: 2,
                        style: type.body.copyWith(color: c.text),
                      ),
                    },
                  ),
                  const SizedBox(width: 8),
                  IntrinsicWidth(
                    child: NLSecondaryButton(
                      key: ValueKey('draft-continue-$scope'),
                      icon: Icons.edit_outlined,
                      label: context.tr('Continue'),
                      height: NewLookMetrics.denseButtonHeight,
                      fontSize: 14,
                      onPressed: () =>
                          context.read<AddPatientV4Cubit>().bringBack(draft),
                    ),
                  ),
                  IconButton(
                    key: ValueKey('draft-delete-$scope'),
                    tooltip: context.tr('Delete'),
                    onPressed: () => unawaited(_delete(scope)),
                    icon: Icon(Icons.delete_outline_rounded, color: c.danger),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
