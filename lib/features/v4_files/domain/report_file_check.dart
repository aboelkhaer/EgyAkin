import 'dart:io';

import '../../../app/utilities/local_files.dart';

/// The largest report the server takes, in megabytes.
const int kReportFileMaxMb = 20;

/// What the server keeps and the AI reads.
const kReportFileTypes = ['pdf', 'jpg', 'jpeg', 'png', 'webp'];

/// Why a picked file is not sent. [message] is an English key for
/// `context.tr`.
enum ReportFileProblem {
  type("This file type can't be used. Choose a photo or a PDF."),
  tooLarge('The file is larger than 20 MB. Choose a smaller one.'),
  empty('The file is empty.');

  const ReportFileProblem(this.message);

  final String message;
}

/// Looks at a report before it is sent, so the doctor is told at once and
/// in words, not by a refusal after the upload.
Future<ReportFileProblem?> checkReportFile(File file) async {
  if (!kReportFileTypes.contains(LocalFiles.extension(file))) {
    return ReportFileProblem.type;
  }
  final size = await reportFileSize(file);
  if (size == null) return null;
  if (size == 0) return ReportFileProblem.empty;
  return size > kReportFileMaxMb * 1024 * 1024
      ? ReportFileProblem.tooLarge
      : null;
}

/// In bytes; null when it can't be read (the upload then says so).
Future<int?> reportFileSize(File file) async {
  try {
    return LocalFiles.lengthSync(file) ?? await LocalFiles.length(file);
  } catch (_) {
    return null;
  }
}

/// "340 KB", "2.4 MB".
String fileSizeText(int bytes) {
  const mb = 1024 * 1024;
  if (bytes < mb) return '${(bytes / 1024).ceil()} KB';
  return '${(bytes / mb).toStringAsFixed(1)} MB';
}
