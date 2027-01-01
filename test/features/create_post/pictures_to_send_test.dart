import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  setUp(() {
    folder = Directory.systemTemp.createTempSync('pictures');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => folder.path,
        );
  });
  tearDown(() => folder.deleteSync(recursive: true));

  File file(String name, List<int> bytes) =>
      File('${folder.path}/$name')..writeAsBytesSync(bytes);

  test('a picture that cannot be read here goes as it is', () {
    final heic = file('a.heic', List.filled(40, 7));
    final sent = CreatePostInCommunityCubit.processImageForTest(
      heic,
      '${folder.path}/out.jpg',
    );
    expect(sent.path, heic.path);
  });

  test('a comment sends small copies, and deletes only the copies', () async {
    final large = file(
      'large.jpg',
      img.encodeJpg(img.Image(width: 2400, height: 1200)),
    );
    final moving = file('moving.gif', List.filled(40, 7));
    final sent = await CreatePostInCommunityCubit.smallerForUpload([
      large,
      moving,
    ]);
    final copy = img.decodeJpg(sent.first.readAsBytesSync())!;
    expect((copy.width, copy.height), (1600, 800));
    expect(sent.last.path, moving.path);

    await CreatePostInCommunityCubit.deletePrepared(sent, [large, moving]);
    expect(sent.first.existsSync(), isFalse);
    expect(large.existsSync(), isTrue);
    expect(moving.existsSync(), isTrue);
  });
}
