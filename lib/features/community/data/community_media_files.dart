import 'dart:io';

import 'package:dio/dio.dart';
import 'package:egy_akin/app/shared/functions/clean_old_temp_files.dart';
import 'package:egy_akin/app/utilities/local_files.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_attachment_image.dart';

/// A voice note the doctor recorded and has not sent yet.
class VoiceNoteDraft {
  const VoiceNoteDraft(this.file, this.length);

  final File file;

  /// As the recorder's clock saw it. The server measures the file itself.
  final Duration length;

  Future<void> discard() => deleteTempCopies([file]);
}

/// The files sent beside the words of a post or a comment, ready for one
/// request. Nothing in it: the request goes out as it did before voice notes.
class CommunityUpload {
  const CommunityUpload({
    this.images = const [],
    this.voice,
    this.voiceLength,
    this.removeVoice = false,
    this.removeImages = const [],
    this.onProgress,
  });

  static const none = CommunityUpload();

  final List<MultipartFile> images;
  final MultipartFile? voice;
  final Duration? voiceLength;

  /// The saved voice note goes away, and no other takes its place.
  final bool removeVoice;

  /// The saved pictures that go away, by their ids.
  final List<int> removeImages;

  final ProgressCallback? onProgress;

  bool get isEmpty =>
      images.isEmpty && voice == null && !removeVoice && removeImages.isEmpty;

  /// Throws when a file is no longer on the phone.
  static Future<CommunityUpload> of({
    List<File> pictures = const [],
    VoiceNoteDraft? voice,
    bool removeVoice = false,
    List<int> removeImages = const [],
    ProgressCallback? onProgress,
  }) async => CommunityUpload(
    images: await LocalFiles.toMultipartList(pictures),
    voice: voice == null ? null : await LocalFiles.toVoiceMultipart(voice.file),
    voiceLength: voice?.length,
    removeVoice: removeVoice,
    removeImages: removeImages,
    onProgress: onProgress,
  );

  /// Writes the files in [form], pictures under [imagesField].
  void addTo(FormData form, {String imagesField = 'images[]'}) {
    form.files.addAll([
      for (final image in images) MapEntry(imagesField, image),
      if (voice case final voice?) MapEntry('voice', voice),
    ]);
    form.fields.addAll([
      if (voice != null && voiceLength != null)
        MapEntry('voice_duration', '${voiceLength!.inSeconds}'),
      if (voice == null && removeVoice) const MapEntry('remove_voice', '1'),
      for (final id in removeImages) MapEntry('remove_images[]', '$id'),
    ]);
  }
}

/// Opens a voice note or a comment's picture. The server asks at every
/// download whether this doctor may read the post; the copy on the phone goes
/// away on sign-out.
Future<File> openCommunityFile({
  required int id,
  required String url,
  String? mimeType,
}) => downloadChatProtectedFile(
  url: url,
  // The id is in the prefix, closed by a line: 1 never finds the file of 21.
  filePrefix: 'community_$id',
  cacheId: 'file',
  mimeType: mimeType,
);
