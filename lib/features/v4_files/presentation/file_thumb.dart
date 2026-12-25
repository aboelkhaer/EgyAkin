import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';

IconData reportFileIcon(String name) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.pdf')) return Icons.picture_as_pdf_outlined;
  if (RegExp(r'\.(jpe?g|png|webp|gif|heic|heif)$').hasMatch(lower)) {
    return Icons.image_outlined;
  }
  return Icons.insert_drive_file_outlined;
}

/// A picked file as a small picture (photos) or its icon.
class FileThumb extends StatelessWidget {
  const FileThumb(this.file, {super.key});

  final File file;

  static const size = 44.0;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final icon = Icon(
      reportFileIcon('.${LocalFiles.extension(file)}'),
      color: c.accent,
      size: 22,
    );
    final photo = const {
      'jpg',
      'jpeg',
      'png',
      'webp',
    }.contains(LocalFiles.extension(file));
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.field,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.hairline),
      ),
      child: photo
          ? ExcludeSemantics(
              child: LocalFiles.image(
                file,
                fit: BoxFit.cover,
                width: size,
                height: size,
                cacheWidth: 132,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => icon,
              ),
            )
          : icon,
    );
  }
}
