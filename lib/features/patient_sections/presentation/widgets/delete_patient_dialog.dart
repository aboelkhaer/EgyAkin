import 'package:egy_akin/app/shared/widgets/ask_first.dart';

import '../../../../exports.dart';

/// Asks before a patient's file is deleted: whose file, the registries it is
/// in, and what really happens (the server hides it, it erases nothing but
/// the consultations).
Future<void> showDeletePatientDialog({
  required BuildContext context,
  required VoidCallback onConfirmDelete,
  String? name,
  List<String> registries = const [],
}) async {
  final who = name?.trim() ?? '';
  final sure = await askToDelete(
    context,
    title: who.isEmpty
        ? context.tr('Delete this patient’s file?')
        : context.tr('Delete the file of {name}?').replaceAll('{name}', who),
    message: [
      if (registries.isNotEmpty)
        context
            .tr('Registries: {names}.')
            .replaceAll('{names}', registries.join(context.isRTL ? '، ' : ', ')),
      context.tr(
        'The file is hidden from every doctor, not erased. Its consultations and their answers are deleted, and the points it gave are taken back.',
      ),
    ].join('\n\n'),
  );
  if (sure) onConfirmDelete();
}
