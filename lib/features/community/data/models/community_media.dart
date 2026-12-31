/// The files of posts, comments and replies that only a signed-in doctor may
/// open (v4 only). An answer without them, or one that cannot be read, simply
/// has none.
library;

int? _whole(Object? value) => switch (value) {
  final num n => n.toInt(),
  final String s => int.tryParse(s),
  _ => null,
};

/// The voice note of a post, a comment or a reply.
class VoiceNote {
  const VoiceNote({
    required this.id,
    required this.url,
    this.mimeType,
    this.seconds = 0,
    this.bytes,
  });

  final int id;

  /// Needs the doctor's session, see `openCommunityFile`.
  final String url;
  final String? mimeType;

  /// As the server measured it.
  final int seconds;
  final int? bytes;

  static VoiceNote? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = _whole(json['id']);
    final url = json['url'];
    if (id == null || url is! String || url.isEmpty) return null;
    return VoiceNote(
      id: id,
      url: url,
      mimeType: json['mime_type']?.toString(),
      seconds: _whole(json['duration_seconds']) ?? 0,
      bytes: _whole(json['size_bytes']),
    );
  }

  static Map<String, dynamic>? toJson(VoiceNote? note) => note == null
      ? null
      : {
          'id': note.id,
          'url': note.url,
          'mime_type': note.mimeType,
          'duration_seconds': note.seconds,
          'size_bytes': note.bytes,
        };

  @override
  bool operator ==(Object other) =>
      other is VoiceNote &&
      other.id == id &&
      other.url == url &&
      other.seconds == seconds;

  @override
  int get hashCode => Object.hash(id, url, seconds);
}

/// A picture of a comment or a reply. A post's own pictures are plain
/// addresses, as before.
class CommentPicture {
  const CommentPicture({required this.id, required this.url, this.mimeType});

  final int id;

  /// Needs the doctor's session, see `openCommunityFile`.
  final String url;
  final String? mimeType;

  static List<CommentPicture>? listFromJson(Object? json) => json is! List
      ? null
      : [
          for (final row in json)
            if (row is Map)
              if ((_whole(row['id']), row['url']) case (
                final int id,
                final String url,
              ) when url.isNotEmpty)
                CommentPicture(
                  id: id,
                  url: url,
                  mimeType: row['mime_type']?.toString(),
                ),
        ];

  static List<Map<String, dynamic>>? listToJson(List<CommentPicture>? list) =>
      list == null
      ? null
      : [
          for (final picture in list)
            {
              'id': picture.id,
              'url': picture.url,
              'mime_type': picture.mimeType,
            },
        ];

  @override
  bool operator ==(Object other) =>
      other is CommentPicture && other.id == id && other.url == url;

  @override
  int get hashCode => Object.hash(id, url);
}
