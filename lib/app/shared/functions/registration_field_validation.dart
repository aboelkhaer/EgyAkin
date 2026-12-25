import 'package:egy_akin/app/constants/app_strings.dart';
import 'package:egy_akin/app/services/localization_service.dart';
import 'package:egy_akin/app/shared/functions/account_rules.dart';
import 'package:egy_akin/app/shared/functions/app_validator.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/latin_digits_formatter.dart';
import 'package:flutter/services.dart';

/// Client-side validation for a dynamic registration / profile field.
/// [saved]: the value the account already has. A syndicate number from before
/// its rule does not stop the doctor from saving the rest.
String? validateRegistrationField(
  RegistrationFieldModel field,
  dynamic raw, {
  String? confirmPassword,
  String? saved,
}) {
  final key = field.key ?? '';
  final text = raw == null
      ? ''
      : raw is List
          ? raw.join(',')
          : raw.toString().trim();

  if (field.isRequired && text.isEmpty) {
    return _say('Required');
  }
  if (text.isEmpty) return null;

  final validation = field.validation;
  if (validation != null) {
    final min = validation['min_length'];
    final max = validation['max_length'];
    final regex = validation['regex']?.toString();
    final message = validation['message']?.toString();

    if (min is num && text.length < min.toInt()) {
      return message ?? _say('Too short');
    }
    if (max is num && text.length > max.toInt()) {
      return message ?? _say('Too long');
    }
    if (regex != null && regex.isNotEmpty) {
      try {
        if (!RegExp(regex).hasMatch(text)) {
          return message ?? _say('Invalid');
        }
      } catch (_) {}
    }
  }

  if (key == 'email' && text.isNotEmpty) {
    if (!AccountRules.isEmail(text)) return _say('Invalid email');
  }

  if (key == AccountRules.syndicateNumberKey && text != saved) {
    final broken = _syndicateNumberRule(text);
    if (broken != null) return broken;
  }

  if (key == 'password_confirmation' && confirmPassword != null) {
    if (text != confirmPassword) return _say('Passwords do not match');
  }

  return null;
}

String _say(String key) => LocalizationService.instance.translate(key);

/// The syndicate number where the form has fixed fields.
String? syndicateNumberError(String? text, {String? saved}) =>
    AppValidators.fieldsIsEmptyValidation(text ?? '') ??
    (text == saved ? null : _syndicateNumberRule(text!));

String? _syndicateNumberRule(String text) =>
    AccountRules.isSyndicateNumber(text)
    ? null
    : LocalizationService.instance
          .translate(AppStrings.syndicateNumberRule)
          .replaceAll('{max}', '${AccountRules.syndicateNumberMaxDigits}');

/// Digits only, Arabic ones too, up to the longest number.
final List<TextInputFormatter> syndicateNumberFormatters = [
  const LatinDigitsFormatter(),
  LengthLimitingTextInputFormatter(AccountRules.syndicateNumberMaxDigits),
];

int? maxLengthForField(RegistrationFieldModel field) {
  if (field.key == AccountRules.syndicateNumberKey) {
    return AccountRules.syndicateNumberMaxDigits;
  }
  final max = field.validation?['max_length'];
  if (max is num) return max.toInt();
  return null;
}

/// Whether [field] takes digits only: Arabic digits typed in it become 0–9.
bool isDigitsField(RegistrationFieldModel field) {
  const keys = {'phone', 'age', AccountRules.syndicateNumberKey};
  final kind = (field.keyboardType ?? field.type ?? '').toLowerCase();
  return keys.contains(field.key) || kind == 'phone' || kind == 'number';
}

bool fieldVisibleForUserType(
  RegistrationFieldModel field,
  String? userType,
) {
  final types = field.userTypes;
  if (types == null || types.isEmpty) return true;
  if (userType == null || userType.isEmpty) return true;
  return types.contains(userType);
}
