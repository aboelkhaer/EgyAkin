import 'package:egy_akin/exports.dart';
import 'package:share_plus/share_plus.dart';

/// A browser on a computer: it has no share sheet, so a "Share" there would
/// do nothing.
bool get sharesByCopying =>
    kIsWeb &&
    switch (defaultTargetPlatform) {
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux => true,
      _ => false,
    };

/// Shares [text] through the phone's share sheet. Where there is none, or it
/// fails to open, copies it and says so.
Future<void> shareTextOrCopy(
  BuildContext? context,
  String text, {
  Rect? origin,
  bool? byCopying,
}) async {
  final messenger = context == null
      ? null
      : ScaffoldMessenger.maybeOf(context);
  final copied = context?.tr('Link copied');
  if (!(byCopying ?? sharesByCopying)) {
    try {
      await SharePlus.instance.share(
        ShareParams(text: text, sharePositionOrigin: origin),
      );
      return;
    } catch (_) {
      // No share sheet after all: the copy below still gives the link.
    }
  }
  await Clipboard.setData(ClipboardData(text: text));
  if (copied != null) {
    messenger?.showSnackBar(SnackBar(content: Text(copied)));
  }
}
