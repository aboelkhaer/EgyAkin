import 'dart:io';

import 'package:egy_akin/app/utilities/local_files.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Names of the files this app leaves in the temporary folder: push pictures,
/// pictures made smaller before an upload, recordings, patient reports and
/// chat downloads. A chat file is downloaded again when it is opened.
const _ownPrefixes = [
  'notif_',
  'optimized_image_',
  'full_q_',
  'egyakin_media_',
  'chat_file_',
  'chat_doc_',
  'chat_gallery_doc_',
  'chat_voice_',
  'community_',
  'record_',
  'ai_case_',
  'ai_read_',
  'report_',
  // image_picker on iOS.
  'image_picker_',
];

/// Folders the picker plugins make for their copies: `file_picker`, or one
/// named by a random id for each pick.
final _pickerFolder = RegExp(
  r'^(file_picker|[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12})$',
  caseSensitive: false,
);

/// The two folders temporary files are written to. They differ on iOS.
Future<Set<String>> _temporaryRoots() async => {
  (await getTemporaryDirectory()).path,
  Directory.systemTemp.path,
};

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
    final roots = directory == null
        ? await _temporaryRoots()
        : {directory.path};
    final limit = (now ?? DateTime.now()).subtract(olderThan);
    for (final root in roots) {
      deleted += await _clean(Directory(root), limit);
    }
  } catch (e) {
    debugPrint('Temp clean-up failed: $e');
  }
  return deleted;
}

/// On sign-out nothing the doctor recorded, picked or opened stays behind.
/// On web that is what the tab holds in memory.
Future<int> clearTempFilesOnSignOut({Directory? directory}) {
  LocalFiles.freeAll();
  return cleanOldTempFiles(directory: directory, olderThan: Duration.zero);
}

Future<int> _clean(Directory root, DateTime limit) async {
  if (!await root.exists()) return 0;
  var deleted = 0;
  await for (final entry in root.list(followLinks: false)) {
    final name = entry.path.split(Platform.pathSeparator).last;
    final own = entry is File
        ? _ownPrefixes.any(name.startsWith)
        : entry is Directory && _pickerFolder.hasMatch(name);
    if (!own) continue;
    try {
      if ((await entry.stat()).modified.isAfter(limit)) continue;
      await entry.delete(recursive: true);
      deleted++;
    } catch (_) {
      // In use or already gone.
    }
  }
  return deleted;
}

/// Deletes recordings and picked copies once they were sent or given up. Only
/// inside the temporary folders: the doctor's own photo or document, wherever
/// a picker handed it over from, is never touched. On web they leave the
/// tab's memory.
Future<void> deleteTempCopies(
  Iterable<File?> files, {
  Directory? directory,
}) async {
  LocalFiles.free(files);
  if (kIsWeb) return;
  final copies = files.nonNulls.toSet();
  if (copies.isEmpty) return;
  try {
    final roots = <String>{
      for (final root
          in directory == null ? await _temporaryRoots() : {directory.path})
        await Directory(root).resolveSymbolicLinks(),
    };
    for (final file in copies) {
      try {
        final path = await file.resolveSymbolicLinks();
        if (roots.any((r) => path.startsWith('$r${Platform.pathSeparator}'))) {
          await file.delete();
        }
      } catch (_) {
        // Already gone.
      }
    }
  } catch (e) {
    debugPrint('Temp copies stay for the weekly clean-up: $e');
  }
}
