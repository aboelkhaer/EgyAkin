import 'dart:io';

import 'package:dartz/dartz.dart' hide State;
import 'package:dio/dio.dart' hide ProgressCallback;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/community_media_files.dart';
import 'package:egy_akin/features/community/data/models/community_media.dart';
import 'package:egy_akin/features/community/presentation/voice/voice_note_player.dart';
import 'package:egy_akin/features/show_single_feed/domain/usecases/get_post_by_id_usecase.dart';
import 'package:egy_akin/features/v4_ai_entry/data/ai_inputs.dart';
import 'package:flutter_test/flutter_test.dart';

/// The media block of the server's answers, as `CommunityMedia` writes it.
Map<String, dynamic> voiceJson({int id = 31, num seconds = 75}) => {
  'id': id,
  'url': 'https://test.egyakin.com/api/v4/feed/media/$id',
  'mime_type': 'audio/mp4',
  'duration_seconds': seconds,
  'size_bytes': 600000,
};

Map<String, dynamic> pictureJson(int id) => {
  'id': id,
  'url': 'https://test.egyakin.com/api/v4/feed/media/$id',
  'mime_type': 'image/jpeg',
};

const voiceNote = VoiceNote(
  id: 31,
  url: 'https://test.egyakin.com/api/v4/feed/media/31',
  mimeType: 'audio/mp4',
  seconds: 75,
);

CommentPicture picture(int id) => CommentPicture(
  id: id,
  url: 'https://test.egyakin.com/api/v4/feed/media/$id',
  mimeType: 'image/jpeg',
);

/// Real files in a folder that goes away after the test.
class TempFiles {
  TempFiles() {
    addTearDown(() {
      if (folder.existsSync()) folder.deleteSync(recursive: true);
    });
  }

  final Directory folder = Directory.systemTemp.createTempSync('voice_test');

  File file(String name, {int bytes = 12}) =>
      File('${folder.path}/$name')..writeAsBytesSync(List.filled(bytes, 1));

  VoiceNoteDraft draft([String name = 'voice.m4a']) =>
      VoiceNoteDraft(file(name), const Duration(seconds: 9));
}

/// Lets real file work end inside a widget test, then draws the outcome. A
/// busy computer takes longer over it: with [until], waits for that as well.
Future<void> settleFiles(WidgetTester tester, {bool Function()? until}) async {
  for (var i = 0; i < 6 || (i < 250 && until != null && !until()); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
}

class FakeRecorder implements AiRecorder {
  FakeRecorder({this.allowed = true, this.broken = false, this.file});

  bool allowed;
  bool broken;
  File? file;
  final calls = <String>[];
  final levelsOut = StreamController<double>.broadcast();
  final pausedOut = StreamController<bool>.broadcast();

  @override
  Future<bool> start() async {
    calls.add('start');
    if (broken) throw Exception('the microphone is taken');
    return allowed;
  }

  @override
  Future<void> pause() async => calls.add('pause');

  @override
  Future<void> resume() async => calls.add('resume');

  @override
  Future<File?> stop() async {
    calls.add('stop');
    return file ?? File('voice.m4a');
  }

  @override
  Stream<double> get levels => levelsOut.stream;

  @override
  Stream<bool> get paused => pausedOut.stream;

  @override
  Future<void> dispose() async {
    calls.add('dispose');
    unawaited(levelsOut.close());
    unawaited(pausedOut.close());
  }
}

class FakePlayback implements VoicePlayback {
  final calls = <String>[];
  Object? openError;
  final positionOut = StreamController<Duration>.broadcast();
  final playingOut = StreamController<bool>.broadcast();

  @override
  Future<Duration?> open(File file) async {
    calls.add('open ${file.path}');
    if (openError case final error?) throw error;
    return null;
  }

  @override
  Future<void> play() async {
    calls.add('play');
    playingOut.add(true);
  }

  @override
  Future<void> pause() async {
    calls.add('pause');
    playingOut.add(false);
  }

  @override
  Future<void> seek(Duration to) async => calls.add('seek ${to.inSeconds}');

  @override
  Stream<Duration> get position => positionOut.stream;

  @override
  Stream<bool> get playing => playingOut.stream;

  @override
  Future<void> dispose() async => calls.add('dispose');
}

class FakePicker implements AiFilePicker {
  FakePicker(this.pictures);

  List<File> pictures;
  Object? error;

  @override
  Future<List<File>> photos({bool camera = false}) async {
    if (error case final error?) throw error;
    return pictures;
  }

  @override
  Future<List<File>> files() async => const [];
}

/// Answers every call with [body] and keeps the request.
class FakeDioFactory implements DioFactory {
  FakeDioFactory(this.body);

  final Object body;
  RequestOptions? request;

  @override
  Future<Dio> getDio() async => Dio()
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          request = options;
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: 200,
              data: body,
            ),
          );
        },
      ),
    );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, String> fieldsOf(CommunityUpload upload) {
  final form = FormData();
  upload.addTo(form);
  return {
    for (final MapEntry(:key, :value) in form.fields) key: value,
    for (final MapEntry(:key, :value) in form.files) key: value.filename ?? '',
  };
}

class CommentsStub extends Fake implements GetCommentsInCommunityUsecase {
  @override
  Future<Either<Failure, GetCommentsInCommunityModelResponse>> execute(
    GetCommentsInCommunityUsecaseInput input,
  ) async => const Right(
    GetCommentsInCommunityModelResponse(
      data: PostCommentsData(currentPage: 1, lastPage: 1, data: []),
    ),
  );
}

/// Takes or refuses what it is sent, and keeps it.
class CommentStub extends Fake
    implements CreateCommentOnPostInCommunityUsecase {
  final sent = <CreateCommentOnPostInCommunityUsecaseInput>[];
  Failure? failure;
  Completer<void>? hold;

  @override
  Future<Either<Failure, CreateCommentOnPostInCommunityModelResponse>> execute(
    CreateCommentOnPostInCommunityUsecaseInput input,
  ) async {
    sent.add(input);
    await hold?.future;
    if (failure case final failure?) return Left(failure);
    return const Right(
      CreateCommentOnPostInCommunityModelResponse(
        data: CreateCommentOnPostInCommunityDataModelResponse(
          id: 900,
          voiceNote: voiceNote,
        ),
      ),
    );
  }
}

class ReplyStub extends Fake implements CreateReplyOnCommentInCommunityUsecase {
  final sent = <CreateReplyOnCommentInCommunityUsecaseInput>[];

  @override
  Future<Either<Failure, CreateReplyOnCommentInCommunityModelResponse>> execute(
    CreateReplyOnCommentInCommunityUsecaseInput input,
  ) async {
    sent.add(input);
    return Left(Failure(422, 'No'));
  }
}

class LikeStub extends Fake
    implements AddLikeOrUnlikeOnCommentInCommunityUsecase {}

class DeleteStub extends Fake
    implements DeleteCommentOnPostInCommunityUsecase {}

class PostStub extends Fake implements GetPostByIdUsecase {}
