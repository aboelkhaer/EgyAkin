import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Names of the files this app leaves in the temporary folder: push pictures,
/// pictures made smaller before an upload, and chat downloads. A chat file is
/// downloaded again when it is opened.
const _ownPrefixes = [
  'notif_',
  'optimized_image_',
  'full_q_',
  'egyakin_media_',
  'chat_file_',
  'chat_doc_',
  'chat_gallery_doc_',
  'chat_voice_',
];

/// Deletes the app's own temporary files older than [olderThan]. A week is
/// far past any upload still using one: unsent chat messages keep their own
/// copy outside this folder.
Future<int> cleanOldTempFiles({
  Directory? directory,
  Duration olderThan = const Duration(days: 7),
  DateTime? now,
}) async {
  if (kIsWeb) return 0;
  var deleted = 0;
  try {
    final dir = directory ?? await getTemporaryDirectory();
    final limit = (now ?? DateTime.now()).subtract(olderThan);
    await for (final entry in dir.list(followLinks: false)) {
      if (entry is! File) continue;
      final name = entry.path.split(Platform.pathSeparator).last;
      if (!_ownPrefixes.any(name.startsWith)) continue;
      try {
        if ((await entry.lastModified()).isAfter(limit)) continue;
        await entry.delete();
        deleted++;
      } catch (_) {
        // In use or already gone.
      }
    }
  } catch (e) {
    debugPrint('Temp clean-up failed: $e');
  }
  return deleted;
}
