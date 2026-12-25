import '../../../exports.dart';

class AppValidators {
  static String? emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return LocalizationService.instance
          .translate(AppStrings.pleaseEnterYourEmail);
    }
    if (!AccountRules.isEmail(value)) {
      return LocalizationService.instance
          .translate(AppStrings.pleaseEnterAVlidEmail);
    }
    return null;
  }

  /// A password that already exists: only asked to be there.
  static String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return LocalizationService.instance
          .translate(AppStrings.pleaseEnterYourPassword);
    }
    return null;
  }

  /// A new password (sign-up, reset, change).
  static String? passwordValidateForRegister(
      String value, BuildContext context) {
    if (value.isEmpty) {
      return LocalizationService.instance
          .translate(AppStrings.pleaseEnterYourPassword);
    }
    if (!AccountRules.acceptsNewPassword(value)) {
      return LocalizationService.instance
          .translate(AppStrings.newPasswordRule)
          .replaceAll('{n}', '${AccountRules.passwordMinLength}');
    }
    return null;
  }

  static String? firstAndLastNameValidation(
      String value, BuildContext context) {
    if (value.isEmpty) {
      return LocalizationService.instance
          .translate(AppStrings.provideAValidNamePlease);
    } else {
      RegExp(r'^[a-zA-Z0-9_\-=@,\.;]+$').hasMatch(value)
          ? LocalizationService.instance
              .translate(AppStrings.arabicCharactersOnly)
          : null;
    }
    return null;
  }

  static String? confirmPassword(String value, String textController) {
    if (value.isEmpty) {
      return LocalizationService.instance
          .translate(AppStrings.confirmYourPasswordPlease);
    }
    if (value != textController) {
      return LocalizationService.instance
          .translate(AppStrings.passwordNotMatch);
    }
    return null;
  }

  static String? fieldsIsEmptyValidation(String value) {
    if (value.trim().isEmpty) {
      return LocalizationService.instance
          .translate(AppStrings.provideThisFieldPlease);
    }
    return null;
  }

  static String? validateAge(String value) {
    // Check if the entered value is a number
    if (int.tryParse(value) == null) {
      return LocalizationService.instance
          .translate(AppStrings.enterAVaildNumber);
    }

    int age = int.parse(value);

    // Check if the number is between 18 and 99
    if (age < 18 || age > 99) {
      return LocalizationService.instance
          .translate('Age between 18 and 99');
    }

    return null; // Return null for a valid age
  }

  static String? validatePhoneNumber(String value) {
    // Check if the entered value is a number
    if (int.tryParse(value) == null) {
      return LocalizationService.instance
          .translate(AppStrings.enterAVaildNumber);
    }

    // Check if the length is exactly 11 digits
    if (value.length != 11) {
      return LocalizationService.instance
          .translate('Phone must be 11 digits');
    }

    return null; // Return null for a valid phone number
  }
}
