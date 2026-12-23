import 'package:egy_akin/app/shared/functions/device_info_helper.dart';
import 'package:egy_akin/app/utilities/text_fingerprint.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('each installation has its own id and keeps it', () async {
    SharedPreferences.setMockInitialValues({});
    final id = await DeviceIdService.installId();
    expect(id, hasLength(36));
    expect(await DeviceIdService.installId(), id);
    SharedPreferences.setMockInitialValues({});
    expect(await DeviceIdService.installId(), isNot(id));
  });

  test('the mark of an opened push does not hold its text', () {
    final mark = textFingerprint('7|{"title":"منى أحمد"}');
    expect(mark, textFingerprint('7|{"title":"منى أحمد"}'));
    expect(mark, isNot(textFingerprint('8|{"title":"منى أحمد"}')));
    expect(mark, hasLength(19));
  });
}
