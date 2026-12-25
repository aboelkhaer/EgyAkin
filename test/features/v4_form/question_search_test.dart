import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/domain/question_search.dart';
import 'package:flutter_test/flutter_test.dart';

FormQuestion _q(int id, String name, [List<String> terms = const []]) =>
    FormQuestion.fromJson({
      'id': id,
      'question': name,
      'type': 'string',
      'search_terms': terms,
    })!;

void main() {
  final questions = [
    _q(1, 'History of chronic kidney disease (CKD)'),
    _q(107, 'Potassium (K)', ['potassium', 'kalium', 'k', 'بوتاسيوم']),
    _q(98, 'Hemoglobin (Hb)', ['hemoglobin', 'haemoglobin', 'hb', 'أنيميا']),
    _q(50, 'Systolic blood pressure (SBP)', ['blood pressure', 'ضغط الدم']),
    _q(16, 'Diabetes mellitus (DM)', ['diabetes', 'سكر', 'السكري']),
  ];
  List<String> find(String text) {
    final search = QuestionSearch(text);
    return [for (final q in search.pick(questions, search.match)) q.id];
  }

  test('full, short and Arabic names; the exact one first', () {
    expect(find('potassium'), ['107']);
    expect(find('K').first, '107');
    expect(find('haemoglobin'), ['98']);
    expect(find('HB'), ['98']);
    expect(find('blood pres'), ['50']);
    expect(find('pressure blood'), ['50']);
    expect(find('بوتاسيوم'), ['107']);
    expect(find('انيميا'), ['98'], reason: 'أ and ا are one');
    expect(find('الضغط'), ['50'], reason: 'with or without "ال"');
    expect(find('سكرى'), ['16'], reason: 'ى and ي are one');
  });

  test('a misspelt name is close, only when nothing else is found', () {
    expect(find('potasium'), ['107']);
    expect(QuestionSearch('potasium').match(questions[1]), SearchMatch.close);
    expect(find('hemoglobine'), ['98']);
    expect(find('zinc'), isEmpty);
    expect(find('xyz'), isEmpty);
  });

  test('nothing typed holds everything back in order', () {
    expect(find('  '), ['1', '107', '98', '50', '16']);
  });
}
