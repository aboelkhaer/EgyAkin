import 'package:phone_numbers_parser/phone_numbers_parser.dart';

/// Per-country validation rules from the API (`validation_by_parent` / `validation`).
class FieldValidationRule {
  const FieldValidationRule({
    this.regex,
    this.maxLength,
    this.minLength,
    this.message,
  });

  final String? regex;
  final int? maxLength;
  final int? minLength;
  final String? message;

  factory FieldValidationRule.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const FieldValidationRule();
    return FieldValidationRule(
      regex: json['regex']?.toString(),
      maxLength: _asInt(json['max_length']),
      minLength: _asInt(json['min_length']),
      message: json['message']?.toString(),
    );
  }

  static int? _asInt(Object? v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }
}

/// Picks `validation_by_parent[country]` or falls back to `validation`.
FieldValidationRule resolveValidationRule({
  required Map<String, dynamic>? validationByParent,
  required Map<String, dynamic>? validation,
  required String? country,
}) {
  if (country != null &&
      country.isNotEmpty &&
      validationByParent != null &&
      validationByParent[country] is Map) {
    return FieldValidationRule.fromJson(
      Map<String, dynamic>.from(validationByParent[country] as Map),
    );
  }
  return FieldValidationRule.fromJson(validation);
}

/// Validates [value] against [rule]. Returns null when valid, else [rule.message]
/// or [fallbackMessage].
String? validateWithRule(
  String? value, {
  required FieldValidationRule rule,
  String? fallbackMessage,
}) {
  if (value == null || value.trim().isEmpty) return null;
  final text = value.trim();

  if (rule.maxLength != null && text.length > rule.maxLength!) {
    return rule.message ?? fallbackMessage;
  }
  if (rule.minLength != null && text.length < rule.minLength!) {
    return rule.message ?? fallbackMessage;
  }

  final pattern = rule.regex;
  if (pattern != null && pattern.isNotEmpty) {
    try {
      if (!RegExp(pattern).hasMatch(text)) {
        return rule.message ?? fallbackMessage;
      }
    } catch (_) {
      return rule.message ?? fallbackMessage;
    }
  } else if (rule.maxLength != null && text.length != rule.maxLength) {
    // Length-only rule when regex is null (server may still require exact length).
    // Only enforce exact length when min == max or min is null and max is set
    // as the sole constraint used historically for National ID.
    if (rule.minLength == null || rule.minLength == rule.maxLength) {
      if (text.length != rule.maxLength) {
        return rule.message ?? fallbackMessage;
      }
    }
  }
  return null;
}

/// Validates a local phone number for [isoCode] (e.g. `EG`, `SA`).
/// Also applies [rule] (max_length / regex) so client matches server 422s.
String? validatePhoneForCountry({
  required String? value,
  required String? isoCode,
  FieldValidationRule? rule,
  String? fallbackMessage,
}) {
  if (value == null || value.trim().isEmpty) return null;
  final digits = value.trim();

  final fromRule = validateWithRule(
    digits,
    rule: rule ?? const FieldValidationRule(),
    fallbackMessage: fallbackMessage,
  );
  if (fromRule != null) return fromRule;

  if (isoCode == null || isoCode.isEmpty) return null;

  try {
    final iso = IsoCode.values.firstWhere(
      (c) => c.name == isoCode.toUpperCase(),
      orElse: () => IsoCode.EG,
    );
    final parsed = PhoneNumber.parse(digits, callerCountry: iso);
    if (!parsed.isValid()) {
      return rule?.message ?? fallbackMessage;
    }
  } catch (_) {
    return rule?.message ?? fallbackMessage;
  }
  return null;
}

/// Input max length from the active rule, with a sensible fallback.
int maxLengthForRule(FieldValidationRule? rule, {required int fallback}) =>
    rule?.maxLength ?? fallback;
