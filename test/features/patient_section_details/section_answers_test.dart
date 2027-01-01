import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/patient_section_details/presentation/models/repeatable_reading_entry.dart';
import 'package:egy_akin/features/patient_section_details/presentation/utils/decimal_boxes.dart';
import 'package:egy_akin/features/patient_section_details/presentation/utils/section_answers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('the two boxes of a decimal question', () {
    test('give back the number that was stored', () {
      for (final (stored, whole, decimal) in [
        (12.5, '12', '50'),
        ('1.05', '1', '05'),
        ('1.256', '1', '256'),
        (120, '120', '00'),
      ]) {
        final boxes = DecimalBoxes.of(stored);
        expect((boxes.whole, boxes.decimal), (whole, decimal));
        expect(boxes.value, double.parse('$stored'));
      }
    });

    test('left empty are no answer, never 0', () {
      expect(const DecimalBoxes('', '').value, isNull);
      expect(const DecimalBoxes('', '00').value, isNull);
      expect(DecimalBoxes.of(null).whole, isEmpty);
      expect(const DecimalBoxes('0', '').value, 0);
      expect(const DecimalBoxes('', '5').value, 0.5);
    });

    test('read one decimal as tenths', () {
      expect(const DecimalBoxes('1', '5').value, 1.5);
      expect(const DecimalBoxes('1', '05').value, 1.05);
    });
  });

  test('a box filled and emptied before any save is not sent, a saved answer '
      'that was emptied is', () {
    final sent = withoutUnsavedBlanks({
      '1': '',
      '2': null,
      '3': '',
      '4': {AppStrings.answers: null, AppStrings.otherField: ''},
      '5': 0,
    }, {'3'});
    expect(sent, {'3': '', '5': 0});
  });

  group('the answers of an AI reading', () {
    const questions = [
      QuestionModel(id: 1, question: 'Date', type: 'string'),
      QuestionModel(id: 2, question: 'Date', type: 'string'),
      QuestionModel(id: 3, question: 'Note', type: 'string'),
    ];

    test('go by the question id', () {
      expect(aiAnswersById({'2': 'b', 'date': 'b'}, questions), {'2': 'b'});
    });

    test('go by the wording only without ids and for one question', () {
      expect(aiAnswersById({'date': 'a', 'note': 'n'}, questions), {'3': 'n'});
    });
  });

  test('a stored reading without a date is found, as it came', () {
    final undated = {'value': '1.1', 'timestamp': null};
    expect(
      RepeatableReadingEntry.undatedOf([
        undated,
        {'value': '1.2', 'timestamp': '2026-12-01T08:00:00'},
        {'value': '', 'timestamp': null},
      ]),
      [undated],
    );
  });
}
