/// The app's one rule for an e-mail address and the one for a new password.
/// The server checks a new password with the same four (App\Rules\NewPassword,
/// Laravel): change both together.
///
/// A password that already exists (sign-in, current password) is only asked
/// to be there: accounts are older than the rule.
abstract final class AccountRules {
  static const int passwordMinLength = 8;

  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _capital = RegExp('[A-Z]');
  static final RegExp _number = RegExp('[0-9]');
  static final RegExp _symbol = RegExp(r'[!@#$%^&*()\-_=+{}|:;<>,.?~]');

  /// Spaces around the address are not a mistake: they are taken off before
  /// it is sent.
  static bool isEmail(String text) => _email.hasMatch(text.trim());

  /// A doctor's syndicate number: digits only, ten at most, no fixed length.
  /// The server checks the same (App\Rules\SyndicateNumber): change both
  /// together.
  static const int syndicateNumberMaxDigits = 10;
  static const String syndicateNumberKey = 'registration_number';

  static final RegExp _syndicateNumber = RegExp(
    '^[0-9]{1,$syndicateNumberMaxDigits}\$',
  );

  static bool isSyndicateNumber(String text) =>
      _syndicateNumber.hasMatch(text);

  static bool isLongEnough(String password) =>
      password.length >= passwordMinLength;
  static bool hasCapital(String password) => _capital.hasMatch(password);
  static bool hasNumber(String password) => _number.hasMatch(password);
  static bool hasSymbol(String password) => _symbol.hasMatch(password);

  static bool acceptsNewPassword(String password) =>
      isLongEnough(password) &&
      hasCapital(password) &&
      hasNumber(password) &&
      hasSymbol(password);
}
