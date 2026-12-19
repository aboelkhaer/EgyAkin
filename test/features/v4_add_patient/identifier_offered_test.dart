import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only national ID and phone are offered for now', () {
    const all = [
      IdentifierType(key: 'eg_national_id', name: 'Egyptian national ID'),
      IdentifierType(key: 'sa_national_id', name: 'Saudi national ID / Iqama'),
      IdentifierType(key: 'passport', name: 'Passport'),
      IdentifierType(key: 'phone', name: 'Phone'),
    ];
    expect([for (final t in IdentifierType.offered(all)) t.key], [
      'eg_national_id',
      'phone',
    ]);
    expect(IdentifierType.offered([all.last]).length, 1);
    final other = [all[1], all[2]];
    expect(IdentifierType.offered(other), other);
    expect([for (final t in IdentifierType.fallback) t.key], [
      'eg_national_id',
      'phone',
    ]);
  });
}
