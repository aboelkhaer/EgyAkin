import 'package:egy_akin/app/utilities/release_log.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DebugPrintCallback original;
  late List<String?> printed;

  setUp(() {
    original = debugPrint;
    printed = [];
    debugPrint = (message, {wrapWidth}) => printed.add(message);
  });
  tearDown(() => debugPrint = original);

  test('a release build prints nothing', () {
    silenceReleaseLogs(release: true);
    debugPrint('patient name');
    expect(printed, isEmpty);
  });

  test('other builds keep printing', () {
    silenceReleaseLogs(release: false);
    debugPrint('hello');
    expect(printed, ['hello']);
  });
}
