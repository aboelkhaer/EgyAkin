import 'package:egy_akin/app/shared/functions/whole_number.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('points and counts come as text, and sometimes not as a number', () {
    expect(wholeNumber('12'), 12);
    expect(wholeNumber(' 7 '), 7);
    expect(wholeNumber(5), 5);
    expect(wholeNumber('5.0'), 5);
    expect(wholeNumber('-3'), -3);
    expect(wholeNumber(null), 0);
    expect(wholeNumber(''), 0);
    expect(wholeNumber('null'), 0);
  });
}
