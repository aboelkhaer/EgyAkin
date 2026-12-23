import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/features/v4_form/data/section_save_feedback.dart';
import 'package:egy_akin/features/v4_form/domain/number_normalizer.dart';
import 'package:egy_akin/features/v4_form/domain/number_range.dart';
import 'package:flutter_test/flutter_test.dart';

dynamic _fixture(String name) =>
    jsonDecode(File('test/fixtures/api/v4/$name').readAsStringSync());

void main() {
  group('NumberNormalizer (same rules as the server)', () {
    const cases = {
      '1.5': '1.5',
      '1,5': '1.5',
      '١٫٥': '1.5',
      '١,٥': '1.5',
      '۱٫۵': '1.5',
      '۱.۵': '1.5',
      ' 1.5 ': '1.5',
      '1 200': '1200',
      '١٢٠': '120',
      '۱۲۰': '120',
      '0,9': '0.9',
      '٠٫٩': '0.9',
      '-2,5': '-2.5',
      '12': '12',
      '': '',
      'abc': 'abc',
      '7.4\u00a0': '7.4',
      '1٫25': '1.25',
      '٣٫٥': '3.5',
      '1,50': '1.50',
      'mg 1,5': 'mg1.5',
    };
    cases.forEach((input, expected) {
      test('"$input" → "$expected"', () {
        expect(NumberNormalizer.normalize(input), expected);
      });
    });

    test('parse gives the number or null', () {
      expect(NumberNormalizer.parse('١٫٥'), 1.5);
      expect(NumberNormalizer.parse('1,5'), 1.5);
      expect(NumberNormalizer.parse('.5'), 0.5);
      expect(NumberNormalizer.parse('abc'), isNull);
      expect(NumberNormalizer.parse(''), isNull);
      expect(NumberNormalizer.parse('1.2.3'), isNull);
    });
  });

  test('latinDigits changes digits only', () {
    expect(NumberNormalizer.latinDigits('A١٢٣,4 ۵'), 'A123,4 5');
  });

  test('isReading takes a number or a detection limit', () {
    for (final ok in ['1.5', '<0.1', '>1000', '-2']) {
      expect(NumberNormalizer.isReading(ok), isTrue, reason: ok);
    }
    for (final bad in ['', 'abc', '2.1mg', '1.2.3', '<']) {
      expect(NumberNormalizer.isReading(bad), isFalse, reason: bad);
    }
  });

  test('isUnfinished: no error while the number is being typed', () {
    for (final start in ['', '-', '<', '<-', '.']) {
      expect(NumberNormalizer.isUnfinished(start), isTrue, reason: start);
    }
    expect(NumberNormalizer.isUnfinished('a'), isFalse);
  });

  group('NumberRange', () {
    final creatinine = NumberRange.fromJson({
      'unit': 'mg/dL',
      'ref_min': 0.7,
      'ref_max': 1.3,
      'warn_min': 0.2,
      'warn_max': 12,
      'hard_min': 0,
      'hard_max': 40,
    });

    test('reads flat keys; empty unit is none', () {
      expect(creatinine.unit, 'mg/dL');
      expect(creatinine.normalHint, '0.7–1.3');
      expect(NumberRange.fromJson({'unit': ''}).unit, isNull);
      expect(NumberRange.fromJson({}).normalHint, isNull);
      expect(NumberRange.fromJson({'ref_min': '60'}).normalHint, '≥ 60');
    });

    test('checks hard before soft before normal', () {
      expect(creatinine.check(1.0), RangeCheck.ok);
      expect(creatinine.check(2.0), RangeCheck.outsideNormal);
      expect(creatinine.check(15), RangeCheck.soft);
      expect(creatinine.check(900), RangeCheck.hard);
      expect(creatinine.check(-1), RangeCheck.hard);
    });
  });

  test('server question fixture: number keys, null on text', () {
    final q = _fixture('question-number-fields.json') as Map;
    final k = NumberRange.fromJson(
      Map<String, dynamic>.from(q['potassium'] as Map),
    );
    expect(k.unit, 'mEq/L');
    expect(k.check(4), RangeCheck.ok);
    expect(k.check(6), RangeCheck.outsideNormal);
    expect(k.check(7.2), RangeCheck.soft);
    expect(k.check(40), RangeCheck.hard);
    final text = NumberRange.fromJson(
      Map<String, dynamic>.from(q['text_question'] as Map),
    );
    expect(text.unit, isNull);
    expect(text.normalHint, isNull);
    expect(text.check(999), RangeCheck.ok);
  });

  group('save feedback', () {
    test('200 warnings', () {
      final f = SectionSaveFeedback.fromResponse(
        _fixture('section-save-ok.json'),
      );
      expect(f.isRefused, isFalse);
      expect(f.warnings, hasLength(2));
      expect(f.warnings.first.readingIndex, isNull);
      expect(f.warnings.last.readingIndex, 0);
      expect(f.messageFor('95'), contains('unusual'));
      expect(f.isRefusedFor('95'), isFalse);
    });

    test('422 refusal names the field', () {
      final f = SectionSaveFeedback.fromResponse(
        _fixture('section-save-422.json'),
      );
      expect(f.isRefused, isTrue);
      expect(f.isRefusedFor('72'), isTrue);
      expect(f.isRefusedFor('71'), isTrue);
      expect(f.refused.map((m) => m.questionId), ['72', '71']);
      expect(f.refused.last.readingIndex, 1);
      expect(f.messageFor('72'), contains('not possible'));
      expect(f.messageFor('1'), isNull);
    });

    test('a 422 without out_of_range is the v3 identity error', () {
      final f = SectionSaveFeedback.fromResponse({
        'value': false,
        'message': 'National ID is not valid',
        'errors': {
          '7': ['bad'],
        },
      });
      expect(f.isRefused, isFalse);
      expect(f.messageFor('7'), isNull);
    });
  });
}
