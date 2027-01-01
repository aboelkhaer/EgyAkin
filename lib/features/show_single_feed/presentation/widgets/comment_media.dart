import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/community_media_files.dart';
import 'package:egy_akin/features/community/data/models/community_media.dart';
import 'package:egy_akin/features/community/presentation/voice/voice_note_player.dart';

/// What one comment takes.
abstract final class CommentLimits {
  static const int pictures = 4;

  static String tooManyPictures(BuildContext context) => context
      .tr('A comment takes up to {count} pictures')
      .replaceAll('{count}', '$pictures');
}

/// The pictures and the voice note of a sent comment or reply; nothing when it
/// has neither.
class CommentMedia extends StatelessWidget {
  const CommentMedia({
    super.key,
    required this.pictures,
    required this.voice,
    this.open = openCommunityFile,
  });

  final List<CommentPicture>? pictures;
  final VoiceNote? voice;
  final CommunityFileOpener open;

  Future<void> _show(BuildContext context, int index) async {
    final pictures = this.pictures!;
    final navigator = Navigator.of(context);
    try {
      final files = await Future.wait([
        for (final p in pictures)
          open(id: p.id, url: p.url, mimeType: p.mimeType),
      ]);
      if (!navigator.mounted) return;
      await navigator.push(
        FullScreenImage.route(
          imageUrls: [for (final file in files) file.path],
          initialIndex: index,
          isLocal: true,
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      customSnackBar(
        context: context,
        message: context.tr('The picture could not be opened. Try again.'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pictures = this.pictures ?? const <CommentPicture>[];
    if (pictures.isEmpty && voice == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          if (pictures.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (index, picture) in pictures.indexed)
                  PrivatePicture(
                    key: ValueKey('comment-picture-${picture.id}'),
                    picture: picture,
                    open: open,
                    onTap: () => _show(context, index),
                  ),
              ],
            ),
          if (voice case final voice?)
            VoiceNotePlayer(
              key: ValueKey('comment-voice-${voice.id}'),
              note: voice,
              open: open,
            ),
        ],
      ),
    );
  }
}

typedef CommunityFileOpener =
    Future<File> Function({
      required int id,
      required String url,
      String? mimeType,
    });

/// A picture only a signed-in doctor may open, small. Press to see it whole,
/// or to try again when it did not come.
class PrivatePicture extends StatefulWidget {
  const PrivatePicture({
    super.key,
    required this.picture,
    this.onTap,
    this.onRemove,
    this.size = 96,
    this.open = openCommunityFile,
  });

  final CommentPicture picture;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;
  final double size;
  final CommunityFileOpener open;

  @override
  State<PrivatePicture> createState() => _PrivatePictureState();
}

class _PrivatePictureState extends State<PrivatePicture> {
  late Future<File> _file = _load();

  Future<File> _load() {
    final file = widget.open(
      id: widget.picture.id,
      url: widget.picture.url,
      mimeType: widget.picture.mimeType,
    );
    // It may fail before the next frame looks at it; the tile shows that.
    file.ignore();
    return file;
  }

  @override
  void didUpdateWidget(PrivatePicture old) {
    super.didUpdateWidget(old);
    if (old.picture.id != widget.picture.id) _file = _load();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<File>(
    future: _file,
    builder: (context, snapshot) {
      final c = context.nl;
      // An answer to an earlier try stays in the snapshot while it asks again.
      final waiting = snapshot.connectionState == ConnectionState.waiting;
      final failed = !waiting && snapshot.hasError;
      final file = waiting ? null : snapshot.data;
      return PictureTile(
        size: widget.size,
        onRemove: widget.onRemove,
        label: context.tr(failed ? 'Try again' : 'Open photo'),
        onTap: failed
            ? () => setState(() {
                _file = _load();
              })
            : file == null
            ? null
            : widget.onTap,
        child: switch ((file, failed)) {
          (final file?, _) => LocalFiles.image(
            file,
            fit: BoxFit.cover,
            cacheWidth: (widget.size * MediaQuery.devicePixelRatioOf(context))
                .round(),
            errorBuilder: (_, _, _) =>
                Icon(Icons.broken_image_outlined, color: c.muted),
          ),
          (_, true) => Icon(
            Icons.refresh_rounded,
            key: const ValueKey('picture-retry'),
            color: c.muted,
          ),
          _ => Center(
            child: SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: c.accent),
            ),
          ),
        },
      );
    },
  );
}

/// One small picture, with a button to take it away before it is sent.
class PictureTile extends StatelessWidget {
  const PictureTile({
    super.key,
    required this.child,
    this.size = 72,
    this.label,
    this.onTap,
    this.onRemove,
  });

  final Widget child;
  final double size;
  final String? label;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Semantics(
            button: onTap != null,
            label: label,
            child: GestureDetector(
              onTap: onTap,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ColoredBox(color: c.segmentTrack, child: child),
              ),
            ),
          ),
          if (onRemove case final remove?)
            PositionedDirectional(
              top: 0,
              end: 0,
              child: Tooltip(
                message: context.tr('Remove the picture'),
                child: InkResponse(
                  key: const ValueKey('remove-picture'),
                  onTap: remove,
                  radius: 18,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: c.hairline),
                      ),
                      child: SizedBox.square(
                        dimension: 24,
                        child: Icon(
                          Icons.close_rounded,
                          size: 15,
                          color: c.text,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The pictures and the voice note picked for a comment that is not sent yet.
class CommentDraftFiles extends StatelessWidget {
  const CommentDraftFiles({
    super.key,
    required this.pictures,
    required this.voice,
    required this.onRemovePicture,
    required this.onRemoveVoice,
  });

  final List<File> pictures;
  final VoiceNoteDraft? voice;

  /// Null while they are sent: nothing can be taken away then.
  final ValueChanged<int>? onRemovePicture;
  final VoidCallback? onRemoveVoice;

  @override
  Widget build(BuildContext context) => Column(
    key: const ValueKey('comment-draft-files'),
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      if (pictures.isNotEmpty)
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (index, file) in pictures.indexed)
              PictureTile(
                size: 64,
                onRemove: switch (onRemovePicture) {
                  final remove? => () => remove(index),
                  null => null,
                },
                child: LocalFiles.image(
                  file,
                  fit: BoxFit.cover,
                  cacheWidth: 200,
                  errorBuilder: (context, _, _) => Icon(
                    Icons.broken_image_outlined,
                    color: context.nl.muted,
                  ),
                ),
              ),
          ],
        ),
      if (voice case final voice?)
        VoiceNotePlayer(
          key: const ValueKey('comment-voice-preview'),
          draft: voice,
          framed: false,
          onRemove: onRemoveVoice,
        ),
    ],
  );
}
