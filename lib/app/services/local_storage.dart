import 'dart:convert';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/services/doctor_leftovers.dart';
import 'package:egy_akin/app/services/idle_session.dart';
import 'package:egy_akin/app/services/native_shared_auth.dart';
import 'package:egy_akin/app/services/session_vault.dart';
import 'package:egy_akin/app/services/website_session/website_session.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../exports.dart';

abstract class LocalStorageProcess {
  Future<void> setData(String key, dynamic value);
  Future<int>? getInt(String key);
  Future<String>? getString(String key);
  Future<bool>? getBool(String key);
  Future<double>? getDouble(String key);
  Future<dynamic> getDynamicData(String key);
  Future<void> clearAllData();
  Future<void> removeData(String key);
  Future<void> removeDoctorData({bool endWebsite = true});
  Future<void> setDoctorData(DoctorModel doctorModel);
  Future<DoctorModel?> getDoctorData();
  Future<void> setBool(String key, bool value);
  Future<void> setInt(String key, int value);
  Future<void> updateDoctorImageData(String newImageUrl);
  Future<void> updateDoctorProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String age,
    required String job,
    required String workplace,
    required String registerationNumber,
    required String specialty,
    required String highestDegree,
    required String userType,
  });
}

class AppPreferences implements LocalStorageProcess {
  final SharedPreferences _sharedPreferences;

  /// Phones: holds the session encrypted. Null on web, where the browser
  /// offers no such place, and in tests.
  final SessionVault? _vault;

  AppPreferences(this._sharedPreferences, {SessionVault? vault})
    : _vault = vault;

  Future<String?> _read(String key) async {
    final vault = _vault;
    return vault != null && SessionVault.keys.contains(key)
        ? vault.read(key)
        : _sharedPreferences.getString(key);
  }

  Future<void> _write(String key, String value) async {
    final vault = _vault;
    vault != null && SessionVault.keys.contains(key)
        ? await vault.write(key, value)
        : await _sharedPreferences.setString(key, value);
  }

  Future<void> _remove(String key) async {
    final vault = _vault;
    vault != null && SessionVault.keys.contains(key)
        ? await vault.remove(key)
        : await _sharedPreferences.remove(key);
  }

  @override
  Future<bool>? getBool(String key) async {
    return _sharedPreferences.getBool(key) ?? false;
  }

  @override
  Future setBool(String key, bool value) async {
    return _sharedPreferences.setBool(key, value);
  }

  @override
  Future<void> setInt(String key, int value) async {
    await _sharedPreferences.setInt(key, value);
  }

  @override
  Future<double>? getDouble(String key) async {
    return _sharedPreferences.getDouble(key) ?? 0.0;
  }

  @override
  Future getDynamicData(String key) {
    throw UnimplementedError();
  }

  @override
  Future<int>? getInt(String key) async {
    return _sharedPreferences.getInt(key) ?? 0;
  }

  @override
  Future<String>? getString(String key) async {
    return await _read(key) ?? '';
  }

  @override
  Future<void> setData(String key, value) async {
    await _write(key, value);
    if (key == AppLocalStrings.keyToken) {
      unawaited(NativeSharedAuth.save(value as String?));
      // Web: the 12 hours without use count from here.
      if (kIsWeb) IdleSession.instance.touch(always: true);
      // Web: a sign-in inside /app signs the EGYAKIN website in too.
      if (kIsWeb && value is String && value.isNotEmpty) {
        unawaited(linkWebsiteSession(value));
      }
    }
  }

  @override
  Future<void> removeData(String key) async {
    await _remove(key);
    if (key == AppLocalStrings.keyToken) {
      unawaited(NativeSharedAuth.save(null));
    }
  }

  @override
  Future<void> clearAllData() async {
    final vaultState = _sharedPreferences.getInt(SessionVault.stateKey);
    if (_vault != null) {
      for (final key in SessionVault.keys) {
        await _vault.remove(key);
      }
    }
    await _sharedPreferences.clear();
    if (vaultState != null) {
      await _sharedPreferences.setInt(SessionVault.stateKey, vaultState);
    }
    unawaited(NativeSharedAuth.save(null));
    unawaited(AppAnalytics.reset());
  }

  @override
  Future<void> setDoctorData(DoctorModel doctorModel) async {
    final modelContainer = jsonEncode(doctorModel.toJson());
    await _write(AppLocalStrings.doctorData, modelContainer);
    await DoctorLeftovers.claim(_sharedPreferences, doctorModel.id);
    unawaited(AppAnalytics.identify(doctorModel.id));
  }

  @override
  Future<DoctorModel?> getDoctorData() async {
    final json = await _read(AppLocalStrings.doctorData);
    if (json != null) {
      final Map<String, dynamic> map = jsonDecode(json);
      return DoctorModel.fromJson(map);
    }
    return null;
  }

  @override
  Future<void> removeDoctorData({bool endWebsite = true}) async {
    // Web: [endWebsite] false when the website itself ended the session or
    // moved on to another account, so it must not be signed out again.
    final signedOutUserId = endWebsite && kIsWeb ? _storedDoctorId() : null;
    await _remove(AppLocalStrings.keyToken);
    unawaited(NativeSharedAuth.save(null));
    if (endWebsite) {
      unawaited(endWebsiteSession(userId: signedOutUserId));
    }
    await _remove(AppLocalStrings.doctorData);
    await _sharedPreferences.remove(AppLocalStrings.isExistVerificationBanner);
    await _sharedPreferences.remove(AppLocalStrings.localProfileImageUrl);
    await _sharedPreferences.remove(AppLocalStrings.localProfileImagePath);
    await _sharedPreferences.remove(AppLocalStrings.lastSentPushToken);
    unawaited(AppAnalytics.reset());
  }

  /// Web only, where the profile is in the plain settings.
  int? _storedDoctorId() {
    try {
      final json = _sharedPreferences.getString(AppLocalStrings.doctorData);
      if (json == null) return null;
      final id = (jsonDecode(json) as Map<String, dynamic>)['id'];
      return id is int ? id : int.tryParse('$id');
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> updateDoctorImageData(String newImageUrl) async {
    // Retrieve the doctor model from shared preferences
    final doctorModelString = await _read(AppLocalStrings.doctorData);
    if (doctorModelString != null) {
      final doctorMap = jsonDecode(doctorModelString) as Map<String, dynamic>;
      final doctorModel = DoctorModel.fromJson(doctorMap);

      // Update the image parameter in the doctor model
      final updatedDoctorModel = doctorModel.copyWith(image: newImageUrl);

      // Save the updated doctor model back to shared preferences
      await setDoctorData(updatedDoctorModel);
    }
  }

  @override
  Future<void> updateDoctorProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String age,
    required String job,
    required String workplace,
    required String registerationNumber,
    required String specialty,
    required String highestDegree,
    required String userType,
  }) async {
    // Retrieve the doctor model from shared preferences
    final doctorModelString = await _read(AppLocalStrings.doctorData);
    if (doctorModelString != null) {
      final doctorMap = jsonDecode(doctorModelString) as Map<String, dynamic>;
      final doctorModel = DoctorModel.fromJson(doctorMap);
      final emailChanged = (email.trim().toLowerCase()) !=
          (doctorModel.email ?? '').trim().toLowerCase();

      final updatedDoctorModel = doctorModel.copyWith(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        age: age,
        job: job,
        workingplace: workplace,
        registrationNumber: registerationNumber,
        specialty: specialty,
        highestdegree: highestDegree,
        userType: userType,
        // Changing email requires re-verification.
        emailVerifiedAt: emailChanged ? null : doctorModel.emailVerifiedAt,
      );

      await setDoctorData(updatedDoctorModel);

      if (emailChanged) {
        // Show the verify banner again for the new address.
        await _sharedPreferences
            .remove(AppLocalStrings.isExistVerificationBanner);
      }
    }
  }
}
