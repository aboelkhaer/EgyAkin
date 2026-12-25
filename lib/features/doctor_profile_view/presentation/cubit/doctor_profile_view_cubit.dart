import 'package:egy_akin/app/shared/functions/parent_dependent_options.dart';
import 'package:egy_akin/app/shared/functions/registration_field_validation.dart';
import 'package:egy_akin/features/authentication/data/datasources/registration_form_cache.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/features/doctor_profile_view/presentation/cubit/doctor_profile_view_state.dart';

import '../../../../exports.dart';

class DoctorProfileViewCubit extends SafeCubit<DoctorProfileViewState> {
  DoctorProfileViewCubit(this._updateDoctorProfileUsecase)
      : super(const DoctorProfileViewState.initial());
  final UpdateDoctorProfileUsecase _updateDoctorProfileUsecase;

  static DoctorProfileViewCubit get(context) => BlocProvider.of(context);
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  String firstName = '';
  String lastName = '';
  String email = '';
  String phone = '';
  String age = '';
  String job = '';
  String workplace = '';
  String registrationNumber = '';
  String specialty = '';
  String highestDegree = '';
  bool isMedicalStatistics = false;
  bool originalIsMedicalStatistics = false;

  int profileErrorValid = 0;

  // Original values for comparison
  String originalFirstName = '';
  String originalLastName = '';
  String originalEmail = '';
  String originalPhone = '';
  String originalAge = '';
  String originalJob = '';
  String originalWorkplace = '';
  String originalRegistrationNumber = '';
  String originalSpecialty = '';
  String originalHighestDegree = '';

  /// Keys that belong to the Research Member professional block.
  static const researchDetailKeys = <String>{
    'phone',
    'age',
    'job',
    'workingplace',
    'registration_number',
    'specialty',
    'highestdegree',
  };

  List<RegistrationFieldModel> profileFields = [];
  final Map<String, dynamic> profileValues = {};
  final Map<String, dynamic> originalProfileValues = {};
  bool get hasDynamicProfileFields =>
      profileFields.any(_isEditableProfileField);

  /// True when Research Member is selected but API/dynamic fields omit the
  /// research detail keys — UI should fall back to the legacy research card.
  bool get needsLegacyResearchFields {
    if (!isMedicalStatistics) return false;
    final keys = editableProfileFields().map((f) => f.key).toSet();
    const professional = {
      'job',
      'workingplace',
      'registration_number',
      'specialty',
      'highestdegree',
    };
    return !professional.any(keys.contains);
  }

  getCurrentDoctorModelFromLocal() async {
    emit(const DoctorProfileViewState.loading());
    await Future.delayed(const Duration(
        milliseconds: AppStrings.delayForAPIRequestInMilliseconds));

    DoctorModel currentDoctorModel =
        (await sl<AppPreferences>().getDoctorData())!;
    _seedFromDoctor(currentDoctorModel);

    // Prefer live profile_fields from /user/me when available.
    try {
      final me = await sl<ApiServices>().getUserMe();
      if (me.profileFields != null && me.profileFields!.isNotEmpty) {
        profileFields = List<RegistrationFieldModel>.from(me.profileFields!);
        profileValues.clear();
        originalProfileValues.clear();
        for (final field in profileFields) {
          final key = field.key;
          if (key == null) continue;
          profileValues[key] = field.value;
          originalProfileValues[key] = field.value;
          _syncLegacyFromKey(key, field.value);
        }
        final type = profileValues['user_type']?.toString();
        if (type != null && type.isNotEmpty) {
          isMedicalStatistics = type == 'medical_statistics';
          originalIsMedicalStatistics = isMedicalStatistics;
        }
        // Keep doctor-seeded research values when /user/me omitted those keys.
        _ensureResearchValuesOnMaps();
        await _supplementProfileFieldsFromRegistrationForm();
      }
    } catch (e) {
      debugPrint('profile_fields load failed: $e');
    }

    emit(DoctorProfileViewState.loaded(
        currentDoctorModel, false, '', false, false, isMedicalStatistics));
  }

  bool _isEditableProfileField(RegistrationFieldModel f) {
    final key = f.key ?? '';
    if (key == 'password' || key == 'password_confirmation') return false;
    if (f.editableInProfile == true || f.editable == true) return true;
    // profile_fields items often omit flags — treat as editable unless denied.
    if (f.editable == false && f.editableInProfile != true) return false;
    return f.editable == null && f.editableInProfile == null;
  }

  void _ensureResearchValuesOnMaps() {
    final seeded = <String, String>{
      'phone': phone,
      'age': age,
      'job': job,
      'workingplace': workplace,
      'registration_number': registrationNumber,
      'specialty': specialty,
      'highestdegree': highestDegree,
      'user_type': isMedicalStatistics ? 'medical_statistics' : 'normal',
      'name': firstName,
      'lname': lastName,
      'email': email,
    };
    for (final entry in seeded.entries) {
      final existing = profileValues[entry.key];
      final empty = existing == null || existing.toString().isEmpty;
      if (empty && entry.value.isNotEmpty) {
        profileValues[entry.key] = entry.value;
      }
      final orig = originalProfileValues[entry.key];
      final origEmpty = orig == null || orig.toString().isEmpty;
      if (origEmpty && entry.value.isNotEmpty) {
        originalProfileValues[entry.key] = entry.value;
      }
    }
  }

  /// When `/user/me` only returns basic fields, pull research / profile-editable
  /// definitions from the cached registration form so they can render.
  Future<void> _supplementProfileFieldsFromRegistrationForm() async {
    try {
      final form = await RegistrationFormCache.instance.getStoredForm();
      if (form == null || form.data.isEmpty) return;
      final existing =
          profileFields.map((f) => f.key).whereType<String>().toSet();
      for (final field in form.data) {
        final key = field.key;
        if (key == null || key.isEmpty || existing.contains(key)) continue;
        if (key == 'password' || key == 'password_confirmation') continue;

        final types = field.userTypes;
        final researchOnly = types != null &&
            types.isNotEmpty &&
            types.every((t) => t == 'medical_statistics');
        final canEdit = field.editableInProfile == true ||
            field.editable == true ||
            (researchOnly && field.editable != false) ||
            (field.showInProfile == true && field.editable != false);
        if (!canEdit) continue;

        profileFields.add(field);
        existing.add(key);
        if (!profileValues.containsKey(key) ||
            (profileValues[key]?.toString().isEmpty ?? true)) {
          final legacy = _legacyValueForKey(key);
          if (legacy != null) {
            profileValues[key] = legacy;
            originalProfileValues.putIfAbsent(key, () => legacy);
          }
        }
      }
    } catch (e) {
      debugPrint('registration form supplement failed: $e');
    }
  }

  String? _legacyValueForKey(String key) {
    switch (key) {
      case 'name':
        return firstName;
      case 'lname':
        return lastName;
      case 'email':
        return email;
      case 'phone':
        return phone;
      case 'age':
        return age;
      case 'job':
        return job;
      case 'workingplace':
        return workplace;
      case 'registration_number':
        return registrationNumber;
      case 'specialty':
        return specialty;
      case 'highestdegree':
        return highestDegree;
      case 'user_type':
        return isMedicalStatistics ? 'medical_statistics' : 'normal';
      default:
        return null;
    }
  }

  void _seedFromDoctor(DoctorModel currentDoctorModel) {
    firstName = currentDoctorModel.firstName ?? '';
    lastName = currentDoctorModel.lastName ?? '';
    email = currentDoctorModel.email ?? '';
    phone = currentDoctorModel.phone ?? '';
    age = currentDoctorModel.age ?? '';
    job = currentDoctorModel.job ?? '';
    workplace = currentDoctorModel.workingplace ?? '';
    registrationNumber = currentDoctorModel.registrationNumber ?? '';
    specialty = currentDoctorModel.specialty ?? '';
    highestDegree = currentDoctorModel.highestdegree ?? '';
    isMedicalStatistics = currentDoctorModel.userType == 'medical_statistics';

    originalFirstName = firstName;
    originalLastName = lastName;
    originalEmail = email;
    originalPhone = phone;
    originalAge = age;
    originalJob = job;
    originalWorkplace = workplace;
    originalRegistrationNumber = registrationNumber;
    originalSpecialty = specialty;
    originalHighestDegree = highestDegree;
    originalIsMedicalStatistics = isMedicalStatistics;

    profileValues
      ..clear()
      ..addAll({
        'name': firstName,
        'lname': lastName,
        'email': email,
        'phone': phone,
        'age': age,
        'job': job,
        'workingplace': workplace,
        'registration_number': registrationNumber,
        'specialty': specialty,
        'highestdegree': highestDegree,
        'user_type':
            isMedicalStatistics ? 'medical_statistics' : 'normal',
      });
    originalProfileValues
      ..clear()
      ..addAll(Map<String, dynamic>.from(profileValues));
  }

  void _syncLegacyFromKey(String key, dynamic value) {
    final text = value?.toString() ?? '';
    switch (key) {
      case 'name':
        firstName = text;
        break;
      case 'lname':
        lastName = text;
        break;
      case 'email':
        email = text;
        break;
      case 'phone':
        phone = text;
        break;
      case 'age':
        age = text;
        break;
      case 'job':
        job = text;
        break;
      case 'workingplace':
        workplace = text;
        break;
      case 'registration_number':
        registrationNumber = text;
        break;
      case 'specialty':
        specialty = text;
        break;
      case 'highestdegree':
        highestDegree = text;
        break;
      case 'user_type':
        isMedicalStatistics = text == 'medical_statistics';
        break;
    }
  }

  List<RegistrationFieldModel> editableProfileFields() {
    final type =
        isMedicalStatistics ? 'medical_statistics' : 'normal';
    return profileFields
        .where(_isEditableProfileField)
        .where((f) => fieldVisibleForUserType(f, type))
        .where((f) => f.key != null && f.key!.isNotEmpty)
        .toList();
  }

  void setProfileValue(String key, dynamic value) {
    profileValues[key] = value;
    _syncLegacyFromKey(key, value);

    for (final field in profileFields) {
      if (field.dependsOnKey == key) {
        final childKey = field.key;
        if (childKey == null) continue;
        final options = optionsForParent(
          byParent: field.valuesByParent,
          dependsOnQuestionId: field.dependsOnQuestionId,
          parentValue: value?.toString(),
          fallbackValues: field.values,
          savedAnswer: profileValues[childKey],
        );
        final current = profileValues[childKey]?.toString();
        if (current != null &&
            current.isNotEmpty &&
            !options.map((e) => e.toString()).contains(current)) {
          profileValues.remove(childKey);
        }
      }
    }
    checkForChanges();
  }

  profileChangedIsTrue() {
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => DoctorProfileViewState.loaded(value.currentDoctorModel,
          true, '', false, false, isMedicalStatistics),
    ));
  }

  profileChangedIsFalse() {
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => DoctorProfileViewState.loaded(value.currentDoctorModel,
          false, '', false, false, isMedicalStatistics),
    ));
  }

  void toggleMedicalStatistics(bool value) {
    isMedicalStatistics = value;
    profileValues['user_type'] =
        value ? 'medical_statistics' : 'normal';
    state.maybeMap(
      orElse: () {},
      loaded: (loadedState) {
        emit(DoctorProfileViewState.loaded(
          loadedState.currentDoctorModel,
          _hasChanges(),
          '',
          false,
          false,
          isMedicalStatistics,
        ));
      },
    );
  }

  bool _legacyResearchChanged() {
    return phone != originalPhone ||
        age != originalAge ||
        job != originalJob ||
        workplace != originalWorkplace ||
        registrationNumber != originalRegistrationNumber ||
        specialty != originalSpecialty ||
        highestDegree != originalHighestDegree;
  }

  bool _hasChanges() {
    if (hasDynamicProfileFields) {
      if (isMedicalStatistics != originalIsMedicalStatistics) return true;
      for (final field in editableProfileFields()) {
        final key = field.key!;
        if (key == 'user_type') continue;
        final now = profileValues[key]?.toString() ?? '';
        final was = originalProfileValues[key]?.toString() ?? '';
        if (now != was) return true;
      }
      if (needsLegacyResearchFields && _legacyResearchChanged()) return true;
      return false;
    }
    return firstName != originalFirstName ||
        lastName != originalLastName ||
        email != originalEmail ||
        phone != originalPhone ||
        age != originalAge ||
        job != originalJob ||
        workplace != originalWorkplace ||
        registrationNumber != originalRegistrationNumber ||
        specialty != originalSpecialty ||
        highestDegree != originalHighestDegree ||
        isMedicalStatistics != originalIsMedicalStatistics;
  }

  checkForChanges() {
    if (_hasChanges()) {
      profileChangedIsTrue();
    } else {
      profileChangedIsFalse();
    }
  }

  Map<String, dynamic> _buildUpdateBody() {
    final body = <String, dynamic>{
      'dynamic_form': true,
      'user_type': isMedicalStatistics ? 'medical_statistics' : 'normal',
    };

    // An emptied field is sent empty, so the server clears it too.
    void put(String key, String value, String original) {
      final text = value.trim();
      if (text.isNotEmpty || original.trim().isNotEmpty) body[key] = text;
    }

    void putResearch() {
      put('phone', phone, originalPhone);
      put('age', age, originalAge);
      put('job', job, originalJob);
      put('workingplace', workplace, originalWorkplace);
      put('registration_number', registrationNumber, originalRegistrationNumber);
      put('specialty', specialty, originalSpecialty);
      put('highestdegree', highestDegree, originalHighestDegree);
    }

    if (hasDynamicProfileFields) {
      for (final field in editableProfileFields()) {
        final key = field.key!;
        if (key == 'user_type') continue;
        final now = profileValues[key];
        final was = originalProfileValues[key];
        final nowText = now?.toString() ?? '';
        final wasText = was?.toString() ?? '';
        if (nowText == wasText) continue;
        if (nowText.isEmpty) {
          // Required fields cannot be sent empty — skip; validator blocks save.
          if (field.isRequired) continue;
          body[key] = '';
          continue;
        }
        body[key] = now is String ? now.trim() : now;
      }
      if (needsLegacyResearchFields) {
        putResearch();
      }
      return body;
    }

    body['name'] = firstName;
    body['lname'] = lastName;
    body['email'] = email;

    putResearch();
    return body;
  }

  /// The sign-in address was changed with a code: nothing is left to save.
  Future<void> emailWasChanged(String changed) async {
    email = changed;
    originalEmail = changed;
    profileValues['email'] = changed;
    originalProfileValues['email'] = changed;
    final preferences = sl<AppPreferences>();
    final doctor = await preferences.getDoctorData();
    if (doctor == null) return;
    final updated = doctor.copyWith(
      email: changed,
      emailVerifiedAt: DateTime.now().toIso8601String(),
    );
    await preferences.setDoctorData(updated);
    await resolveHomeCubit().getDoctorDataFromLocal();
    emit(
      DoctorProfileViewState.loaded(
        updated,
        _hasChanges(),
        '',
        false,
        false,
        isMedicalStatistics,
      ),
    );
  }

  updateDoctorProfile() async {
    if (formKey.currentState?.validate() ?? false) {
      emit(state.maybeMap(
        orElse: () => state,
        loaded: (value) => DoctorProfileViewState.loaded(
            value.currentDoctorModel,
            false,
            '',
            true,
            false,
            isMedicalStatistics),
      ));
      final body = _buildUpdateBody();

      final result = await _updateDoctorProfileUsecase.execute(
        UpdateDoctorProfileUsecaseInput(body: body),
      );
      result.fold((l) {
        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) => DoctorProfileViewState.loaded(
              value.currentDoctorModel,
              false,
              l.message,
              false,
              false,
              isMedicalStatistics),
        ));
      }, (r) async {
        if (r.value == true) {
          final emailChanged = email.trim().toLowerCase() !=
              originalEmail.trim().toLowerCase();
          final previousDoctor = state.maybeWhen(
            loaded: (model, _, __, ___, ____, _____) => model,
            orElse: () => const DoctorModel(),
          );

          await sl<AppPreferences>().updateDoctorProfile(
            firstName: firstName,
            lastName: lastName,
            email: email,
            phone: phone,
            age: age,
            job: job,
            workplace: workplace,
            registerationNumber: registrationNumber,
            specialty: specialty,
            highestDegree: highestDegree,
            userType: isMedicalStatistics ? 'medical_statistics' : 'normal',
          );

          lastEmailChanged = emailChanged;
          lastUserTypeChanged =
              isMedicalStatistics != originalIsMedicalStatistics;

          originalFirstName = firstName;
          originalLastName = lastName;
          originalEmail = email;
          originalPhone = phone;
          originalAge = age;
          originalJob = job;
          originalWorkplace = workplace;
          originalRegistrationNumber = registrationNumber;
          originalSpecialty = specialty;
          originalHighestDegree = highestDegree;
          originalIsMedicalStatistics = isMedicalStatistics;
          originalProfileValues
            ..clear()
            ..addAll(Map<String, dynamic>.from(profileValues));

          final updatedDoctor = previousDoctor.copyWith(
            firstName: firstName,
            lastName: lastName,
            email: email,
            phone: phone,
            age: age,
            job: job,
            workingplace: workplace,
            registrationNumber: registrationNumber,
            specialty: specialty,
            highestdegree: highestDegree,
            userType:
                isMedicalStatistics ? 'medical_statistics' : 'normal',
            emailVerifiedAt:
                emailChanged ? null : previousDoctor.emailVerifiedAt,
          );

          emit(DoctorProfileViewState.loaded(
            updatedDoctor,
            false,
            AppStrings.profileUpdatedSuccessfully,
            false,
            true,
            isMedicalStatistics,
          ));
          return;
        }

        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) => DoctorProfileViewState.loaded(
            value.currentDoctorModel,
            false,
            AppStrings.profileUpdatedSuccessfully,
            false,
            true,
            isMedicalStatistics,
          ),
        ));
      });
    }
  }

  bool lastEmailChanged = false;
  bool lastUserTypeChanged = false;
}
