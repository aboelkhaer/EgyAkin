import 'package:egy_akin/app/network/plain_server_message.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the words for the e-mailed code never say OTP', () {
    expect(
      plainServerMessage('Failed to send OTP. Please try again later.'),
      'The code could not be sent. Please try again later.',
    );
    expect(
      plainServerMessage('OTP does not exist'),
      'The code is wrong or no longer works.',
    );
    expect(plainServerMessage('Your OTP is new'), 'Your code is new');
    expect(plainServerMessage('رمز التحقق غير صحيح'), 'رمز التحقق غير صحيح');
    expect(plainServerMessage('SQLSTATE[42S02]'), isNull);
  });
}
