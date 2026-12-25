import 'package:egy_akin/app/shared/functions/account_rules.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';

/// Client-side validation for a dynamic registration / profile field.
String? validateRegistrationField(
  RegistrationFieldModel field,
  dynamic raw, {
  String? confirmPassword,
}) {
  final key = field.key ?? '';
  final text = raw == null
      ? ''
      : raw is List
          ? raw.join(',')
          : raw.toString().trim();

  if (field.isRequired && text.isEmpty) {
    return 'Required';
  }
  if (text.isEmpty) return null;

  final validation = field.validation;
  if (validation != null) {
    final min = validation['min_length'];
    final max = validation['max_length'];
    final regex = validation['regex']?.toString();
    final message = validation['message']?.toString();

    if (min is num && text.length < min.toInt()) {
      return message ?? 'Too short';
    }
    if (max is num && text.length > max.toInt()) {
      return message ?? 'Too long';
    }
    if (regex != null && regex.isNotEmpty) {
      try {
        if (!RegExp(regex).hasMatch(text)) {
          return message ?? 'Invalid';
        }
      } catch (_) {}
    }
  }

  if (key == 'email' && text.isNotEmpty) {
    if (!AccountRules.isEmail(text)) return 'Invalid email';
  }

  if (key == 'password_confirmation' && confirmPassword != null) {
    if (text != confirmPassword) return 'Passwords do not match';
  }

  return null;
}

/// Whether [field] takes digits only, typed in English or Arabic.
bool isDigitsField(RegistrationFieldModel field) {
  const keys = {'phone', 'age', 'registration_number'};
  final kind = (field.keyboardType ?? field.type ?? '').toLowerCase();
  return keys.contains(field.key) || kind == 'phone' || kind == 'number';
}

int? maxLengthForField(RegistrationFieldModel field) {
  final max = field.validation?['max_length'];
  if (max is num) return max.toInt();
  return null;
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
