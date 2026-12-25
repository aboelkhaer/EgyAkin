import 'package:egy_akin/features/v4_form/data/remembered_answers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('remembered answers', () {
    test('per doctor, only empty questions, only remembered ids', () async {
      SharedPreferences.setMockInitialValues({});
      final store = RememberedAnswers(await SharedPreferences.getInstance());
      await store.remember('5', {'center': '18', '168': 'ICU', '9': 'x'});

      expect(store.read('5'), {'center': '18', '168': 'ICU'});
      expect(store.read('6'), isEmpty);
      // The center is no question of the form.
      expect(store.prefillsFor('5', {}), {'168': 'ICU'});
      expect(store.prefillsFor('5', {'168': 'PICU'}), isEmpty);
    });

    test('an empty answer does not erase the remembered one', () async {
      SharedPreferences.setMockInitialValues({});
      final store = RememberedAnswers(await SharedPreferences.getInstance());
      await store.remember('5', {'168': 'ICU'});
      await store.remember('5', {'168': ''});
      expect(store.read('5'), {'168': 'ICU'});
    });
  });
}
