import 'package:egy_akin/app/shared/functions/account_rules.dart';
import 'package:egy_akin/app/shared/functions/registration_field_validation.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/features/send_consultation/presentation/widgets/invite_external_doctor_dialog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every page takes or refuses the same e-mails', () {
    const field = RegistrationFieldModel(key: 'email', type: 'string');
    for (final (email, ok) in const [
      ('doc@example.com', true),
      ('doc+kidney@example.com', true),
      ('doc@hospital.education', true),
      ("o'neil@example.co.uk", true),
      (' doc@example.com ', true),
      ('doc', false),
      ('doc@example', false),
      ('doc one@example.com', false),
    ]) {
      expect(AccountRules.isEmail(email), ok, reason: email);
      expect(
        AppValidators.emailValidator(email),
        ok ? isNull : isNotNull,
        reason: email,
      );
      expect(
        validateRegistrationField(field, email),
        ok ? isNull : isNotNull,
        reason: email,
      );
      expect(isValidDoctorEmail(email), ok, reason: email);
    }
  });

  test('a new password needs all four, one that exists only has to be there',
      () {
    for (final (password, ok) in const [
      ('Abcdef1!', true),
      ('Abcde1!', false),
      ('abcdef1!', false),
      ('Abcdefg!', false),
      ('Abcdefg1', false),
    ]) {
      expect(AccountRules.acceptsNewPassword(password), ok, reason: password);
      expect(AppValidators.passwordValidator(password), isNull);
    }
    expect(AppValidators.passwordValidator('abc'), isNull);
    expect(AppValidators.passwordValidator(''), isNotNull);
  });
}
