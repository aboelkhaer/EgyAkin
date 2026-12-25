import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart'
    show showCentersSheet;

enum PickFrom { camera, photos, files }

/// Phones: asks where the photo or file comes from. In a browser and on a
/// computer there is one window for all of them, so nothing is asked. Null
/// when the doctor closed it.
Future<PickFrom?> askPickFrom(
  BuildContext context, {
  required String title,
  bool withFiles = true,
}) async {
  if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
    return withFiles ? PickFrom.files : PickFrom.photos;
  }
  return showCentersSheet<PickFrom>(
    context,
    builder: (_) => PickFromSheet(title: title, withFiles: withFiles),
  );
}

class PickFromSheet extends StatelessWidget {
  const PickFromSheet({super.key, required this.title, this.withFiles = true});

  final String title;
  final bool withFiles;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    Widget row(PickFrom from, IconData icon, String label) => ListTile(
      key: ValueKey('pick-from-${from.name}'),
      minTileHeight: 52,
      leading: Icon(icon, color: c.accent),
      title: Text(context.tr(label), style: type.label.copyWith(color: c.text)),
      onTap: () => Navigator.of(context).pop(from),
    );
    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          key: const ValueKey('pick-from-sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                context.tr(title),
                style: type.heading2.copyWith(fontSize: 20, color: c.text),
              ),
            ),
            row(PickFrom.camera, Icons.photo_camera_outlined, 'Take a photo'),
            row(
              PickFrom.photos,
              Icons.photo_library_outlined,
              'Choose from your photos',
            ),
            if (withFiles)
              row(
                PickFrom.files,
                Icons.attach_file_rounded,
                'Choose a file (PDF)',
              ),
          ],
        ),
      ),
    );
  }
}
