import 'package:egy_akin/app/shared/functions/multiple_question_has_displayable_answer.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const options = ['Diabetes', 'Fever, chills', AppStrings.others];

  test('answers left as one text by voice become a list', () {
    expect(multipleAnswersOf('Diabetes, Others', options), [
      'Diabetes',
      'Others',
    ]);
    expect(multipleAnswersOf(['Diabetes'], options), ['Diabetes']);
  });

  test('an option that holds a comma stays whole', () {
    expect(multipleAnswersOf('Fever, chills', options), ['Fever, chills']);
  });

  test('"Others" is found in a text and in a list', () {
    expect(hasOthersAnswer('Diabetes, Others'), isTrue);
    expect(hasOthersAnswer(['Others']), isTrue);
    expect(hasOthersAnswer('Diabetes'), isFalse);
    expect(hasOthersAnswer(null), isFalse);
  });
}
