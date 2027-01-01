import 'dart:io';

import 'package:egy_akin/features/chat_room/presentation/widgets/chat_attachment_image.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_link_preview.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('a downloaded chat file', () {
    late Directory folder;
    setUp(() => folder = Directory.systemTemp.createTempSync('chat_files'));
    tearDown(() => folder.deleteSync(recursive: true));

    void saved(String name) => File(
      '${folder.path}/$name',
    ).writeAsBytesSync(List.filled(100, 1));

    Future<String?> find(String id, {String? name}) async =>
        (await findCachedChatFile(
          dirPath: folder.path,
          filePrefix: 'chat_file',
          cacheId: id,
          originalName: name,
        ))?.uri.pathSegments.last;

    test('is found by its whole id, not by a part of another', () async {
      saved('chat_file_report_112.pdf');
      saved('chat_file_scan_2026_12_01_7.pdf');
      expect(await find('12', name: 'report.pdf'), isNull);
      expect(await find('12'), isNull);
      expect(await find('112', name: 'report.pdf'), 'chat_file_report_112.pdf');
    });

    test('a cut-off download is not used', () async {
      File(
        '${folder.path}/chat_file_report_9.pdf',
      ).writeAsBytesSync(List.filled(10, 1));
      expect(await find('9', name: 'report.pdf'), isNull);
    });
  });

  group('a link is read by itself', () {
    for (final address in [
      'https://egyakin.com/a',
      'https://www.nejm.org/doi/1?x=2',
      'https://8.8.8.8/',
      'https://sub.example.co.uk',
    ]) {
      test('from $address', () {
        expect(isPublicWebAddress(Uri.parse(address)), isTrue);
      });
    }

    for (final address in [
      'http://egyakin.com',
      'https://localhost/x',
      'https://printer',
      'https://nas.local',
      'https://his.hospital.lan./x',
      'https://10.0.0.1',
      'https://127.0.0.1:8080',
      'https://172.16.4.4',
      'https://192.168.1.1/admin',
      'https://169.254.169.254/latest',
      'https://100.64.0.1',
      'https://0x7f.1',
      'https://2130706433',
      'https://[::1]/',
      'https://[fd00::1]/',
      'ftp://egyakin.com',
      '/only/a/path',
    ]) {
      test('never from $address', () {
        expect(isPublicWebAddress(Uri.tryParse(address)), isFalse);
      });
    }
  });
}
