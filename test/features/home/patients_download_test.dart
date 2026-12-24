import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the server sends an administrator\'s role in small letters', () {
    for (final role in ['admin', 'Admin', 'super-admin']) {
      expect(isAdmin(role), isTrue, reason: role);
    }
    for (final role in ['doctor', 'user', 'editor', '', null]) {
      expect(isAdmin(role), isFalse, reason: '$role');
    }
  });

  bool shows(
    String? role, {
    bool my = false,
    bool filtered = false,
    bool can = true,
  }) => showsPatientsDownload(
    canExport: can,
    myPatients: my,
    filtered: filtered,
    role: role,
  );

  test('All patients offers its download to administrators only', () {
    for (final filtered in [false, true]) {
      expect(shows('admin', filtered: filtered), isTrue);
      expect(shows('doctor', filtered: filtered), isFalse);
      expect(shows(null, filtered: filtered), isFalse);
    }
    expect(shows('admin', can: false), isFalse);
  });

  test('a doctor still downloads their own filtered list', () {
    expect(shows('doctor', my: true, filtered: true), isTrue);
    expect(shows('doctor', my: true), isFalse);
    expect(shows('doctor', my: true, filtered: true, can: false), isFalse);
  });
}
