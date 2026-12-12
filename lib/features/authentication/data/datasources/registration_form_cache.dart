import 'dart:convert';

import 'package:egy_akin/app/services/local_storage.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/injection_container.dart';

/// Caches `GET /registration/questions` with its opaque `version` string.
class RegistrationFormCache {
  RegistrationFormCache(this._prefs);

  final AppPreferences _prefs;

  static const formKey = 'registration_form_json';
  static const versionKey = 'registration_form_version';

  Future<String?> getStoredVersion() async {
    final v = await _prefs.getString(versionKey);
    if (v == null || v.isEmpty) return null;
    return v;
  }

  Future<RegistrationQuestionsResponse?> getStoredForm() async {
    final raw = await _prefs.getString(formKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw);
      if (json is Map<String, dynamic>) {
        return RegistrationQuestionsResponse.fromJson(json);
      }
      if (json is Map) {
        return RegistrationQuestionsResponse.fromJson(
          Map<String, dynamic>.from(json),
        );
      }
    } catch (_) {}
    return null;
  }

  Future<void> save(RegistrationQuestionsResponse form) async {
    await _prefs.setData(formKey, jsonEncode(form.toJson()));
    if (form.version != null) {
      await _prefs.setData(versionKey, form.version!);
    }
  }

  static RegistrationFormCache get instance =>
      sl.isRegistered<RegistrationFormCache>()
          ? sl<RegistrationFormCache>()
          : RegistrationFormCache(sl<AppPreferences>());
}
