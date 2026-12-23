import '../../../exports.dart';

class AppValidators {
  static String? emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return LocalizationService.instance
          .translate(AppStrings.pleaseEnterYourEmail);
    }
    if (!_isValidEmail(value)) {
      return LocalizationService.instance
          .translate(AppStrings.pleaseEnterAVlidEmail);
    }
    return null;
  }

  static String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return LocalizationService.instance
          .translate(AppStrings.pleaseEnterYourPassword);
    }
    if (value.length <= 6) {
      return LocalizationService.instance
          .translate(AppStrings.pleaseEnterAVlidPassword);
    }
    return null;
  }

  static bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  static String? passwordValidateForRegister(
      String value, BuildContext context) {
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return LocalizationService.instance
          .translate(AppStrings.pleaseEnterYourPassword);
    }

    // Password must contain at least one numeric number
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return LocalizationService.instance
          .translate(AppStrings.pleaseEnterAVlidPassword);
    }

    // Password must contain at least one special character
    if (!RegExp(r'[!@#$%^&*()\-_=+{}|:;<>,.?~]').hasMatch(value)) {
      return LocalizationService.instance
          .translate(AppStrings.pleaseEnterAVlidPassword);
    }

    // Password must have a minimum length of 6 characters
    if (value.length < 6) {
      // return 'Password must have a minimum length of 6 characters';
      return LocalizationService.instance
          .translate(AppStrings.pleaseEnterAVlidPassword);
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
