import 'package:egy_akin/features/v4_form/domain/national_id.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('national ID fill', () {
    final parsed = NationalIdResult.fromResponse({
      'value': true,
      'data': {
        'valid': true,
        'birth_date': '1990-01-01',
        'age': 36,
        'gender': 'Male',
        'governorate_code': '01',
        'governorate': 'Cairo',
      },
    });

    test('fills empty age, gender and governorate', () {
      expect(NationalIdFill.fillsFor(parsed, {}), {
        '7': '36',
        '8': 'Male',
        '11': 'Cairo',
      });
    });

    test('never overwrites a typed value', () {
      final fills = NationalIdFill.fillsFor(parsed, {
        '7': '35',
        '8': {'answers': 'Female', 'other_field': ''},
        '11': '  ',
      });
      expect(fills, {'11': 'Cairo'});
    });

    test('invalid ID fills nothing and keeps the server message', () {
      final invalid = NationalIdResult.fromResponse({
        'value': false,
        'message': 'Invalid national ID',
      });
      expect(invalid.valid, isFalse);
      expect(invalid.message, 'Invalid national ID');
      expect(NationalIdFill.fillsFor(invalid, {}), isEmpty);
    });

    test('only 14 digits is complete', () {
      expect(NationalIdFill.isComplete('29001010123456'), isTrue);
      expect(NationalIdFill.isComplete('2900101012345'), isFalse);
      expect(NationalIdFill.isComplete('2900101012345a'), isFalse);
    });

    test('born outside Egypt (code 88): governorate stays empty', () {
      final abroad = NationalIdResult.fromResponse({
        'value': true,
        'data': {
          'valid': true,
          'birth_date': '1990-01-01',
          'age': 36,
          'gender': 'Female',
          'governorate_code': '88',
          'governorate': null,
        },
      });
      expect(abroad.governorate, isNull);
      expect(NationalIdFill.fillsFor(abroad, {}), {'7': '36', '8': 'Female'});
    });

    test('Arabic digits count as a complete ID', () {
      expect(NationalIdFill.isComplete('٢٩٠٠١٠١٠١٢٣٤٥٦'), isTrue);
      expect(NationalIdFill.isComplete('٢٩٠٠١٠١٠١٢٣٤٥'), isFalse);
    });
  });
}
