import 'dart:io';

import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../exports.dart';

/// Hands the PDF to the doctor: a browser downloads it, a phone opens it. A
/// phone with nothing to open a PDF shows where it can be saved or sent.
/// [origin] is where that sheet points on an iPad.
Future<void> saveReportFile(
  Uint8List bytes, {
  required String name,
  Rect? origin,
}) async {
  const mimeType = 'application/pdf';
  if (kIsWeb) {
    final file = LocalFiles.fromBytes(bytes, name: name, mimeType: mimeType);
    downloadInBrowser(file.path, fileName: name);
    LocalFiles.freeAfterDownload(file);
    return;
  }
  // Cleared with the app's other temporary files, on sign-out too.
  final file = File('${(await getTemporaryDirectory()).path}/$name');
  await file.writeAsBytes(bytes, flush: true);
  final opened = await OpenFile.open(file.path, type: mimeType);
  if (opened.type == ResultType.done) return;
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: mimeType)],
      sharePositionOrigin: origin,
    ),
  );
}
