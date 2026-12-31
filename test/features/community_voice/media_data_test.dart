import 'dart:io';

import 'package:dio/dio.dart' hide ProgressCallback;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/community_api.dart';
import 'package:egy_akin/features/community/data/community_media_files.dart';
import 'package:egy_akin/features/community/data/models/community_media.dart';
import 'package:flutter_test/flutter_test.dart';

import 'voice_harness.dart';

void main() {
  group('answers', () {
    test('a post keeps its voice note through JSON', () {
      final post = PostCommunityModel.fromJson({
        'id': 1,
        'content': 'Listen',
        'voice_note': voiceJson(),
      });
      expect(post.voiceNote, voiceNote);
      expect(post.voiceNote!.mimeType, 'audio/mp4');
      expect(post.voiceNote!.bytes, 600000);
      expect(PostCommunityModel.fromJson(post.toJson()).voiceNote, voiceNote);
    });

    test('comments and replies carry pictures and a voice note', () {
      final comment = CommentModelInCommunity.fromJson({
        'id': 9,
        'comment': null,
        'voice_note': voiceJson(),
        'images': [pictureJson(41), pictureJson(42)],
        'replies': [
          {
            'id': 10,
            'comment': 'Yes',
            'voice_note': null,
            'images': [pictureJson(43)],
          },
        ],
      });
      expect(comment.voiceNote, voiceNote);
      expect(comment.images, [picture(41), picture(42)]);
      expect(comment.replies!.single.voiceNote, isNull);
      expect(comment.replies!.single.images, [picture(43)]);
    });

    test('an older server sends none of it', () {
      final post = PostCommunityModel.fromJson({'id': 1, 'content': 'Old'});
      final comment = CommentModelInCommunity.fromJson({
        'id': 9,
        'comment': 'Old',
      });
      expect(post.voiceNote, isNull);
      expect(comment.voiceNote, isNull);
      expect(comment.images, isNull);
    });

    test('a block that cannot be read is no voice note', () {
      for (final broken in <Object?>[
        'x',
        7,
        const <String, dynamic>{},
        {...voiceJson(), 'url': ''},
        {...voiceJson(), 'id': 'x'},
      ]) {
        expect(VoiceNote.fromJson(broken), isNull, reason: '$broken');
      }
      expect(CommentPicture.listFromJson([1, pictureJson(4), {}]), [
        picture(4),
      ]);
    });
  });

  group('upload', () {
    test('uses the field names of the server', () async {
      final files = TempFiles();
      final upload = await CommunityUpload.of(
        pictures: [files.file('a.jpg'), files.file('b.jpg')],
        voice: files.draft(),
        removeImages: [4, 5],
      );
      final form = FormData();
      upload.addTo(form);
      expect(form.files.map((f) => f.key), ['images[]', 'images[]', 'voice']);
      expect(form.files.last.value.filename, endsWith('.m4a'));
      expect(form.files.last.value.contentType?.mimeType, startsWith('audio/'));
      expect(
        [for (final f in form.fields) '${f.key}=${f.value}'],
        ['voice_duration=9', 'remove_images[]=4', 'remove_images[]=5'],
      );
    });

    test('a new voice note is not removed in the same request', () async {
      final files = TempFiles();
      final both = await CommunityUpload.of(
        voice: files.draft(),
        removeVoice: true,
      );
      expect(fieldsOf(both).keys, ['voice_duration', 'voice']);
      expect(fieldsOf(const CommunityUpload(removeVoice: true)), {
        'remove_voice': '1',
      });
    });

    test('a file that is gone is an error, not an empty upload', () async {
      await expectLater(
        CommunityUpload.of(
          voice: VoiceNoteDraft(File('/no/such.m4a'), Duration.zero),
        ),
        throwsA(isA<FileSystemException>()),
      );
    });
  });

  group('editing a comment', () {
    final saved = {
      'value': true,
      'data': {'id': 9, 'comment': 'New', 'voice_note': voiceJson()},
    };

    test('words alone go out as before, and the files stay', () async {
      final factory = FakeDioFactory(saved);
      final comment = await DioCommunityApi(factory).editComment(9, 'New');
      expect(factory.request!.method, 'PUT');
      expect(factory.request!.uri.path, '/api/v4/feed/comments/9');
      expect(factory.request!.data, {'comment': 'New'});
      expect(comment.voiceNote, voiceNote);
    });

    test('files go out in a form', () async {
      final factory = FakeDioFactory(saved);
      await DioCommunityApi(factory).editComment(
        9,
        'New',
        upload: const CommunityUpload(removeVoice: true, removeImages: [4]),
      );
      expect(factory.request!.method, 'POST');
      final form = factory.request!.data as FormData;
      expect(
        [for (final f in form.fields) '${f.key}=${f.value}'],
        ['comment=New', 'remove_voice=1', 'remove_images[]=4'],
      );
    });

    test('no words left goes to the address that knows voice notes', () async {
      final factory = FakeDioFactory(saved);
      await DioCommunityApi(factory).editComment(9, '');
      expect(factory.request!.method, 'POST');
    });
  });
}
