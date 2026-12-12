import 'package:egy_akin/app/shared/functions/parent_dependent_options.dart';
import 'package:egy_akin/app/shared/functions/registration_field_validation.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/features/doctor_profile_view/presentation/cubit/doctor_profile_view_state.dart';

import '../../../../exports.dart';

class DoctorProfileViewCubit extends Cubit<DoctorProfileViewState> {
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

  List<RegistrationFieldModel> profileFields = [];
  final Map<String, dynamic> profileValues = {};
  final Map<String, dynamic> originalProfileValues = {};
  bool get hasDynamicProfileFields =>
      profileFields.any((f) => f.editable == true || f.editableInProfile == true);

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
      }
    } catch (e) {
      debugPrint('profile_fields load failed: $e');
    }

    emit(DoctorProfileViewState.loaded(
        currentDoctorModel, false, '', false, false, isMedicalStatistics));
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
        .where((f) => f.editable == true || f.editableInProfile == true)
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
          continue;
        }
        body[key] = now is String ? now.trim() : now;
      }
      return body;
    }

    body['name'] = firstName;
    body['lname'] = lastName;
    body['email'] = email;
    void putIfNotEmpty(String key, String value) {
      if (value.trim().isNotEmpty) body[key] = value.trim();
    }

    putIfNotEmpty('phone', phone);
    putIfNotEmpty('age', age);
    putIfNotEmpty('job', job);
    putIfNotEmpty('workingplace', workplace);
    putIfNotEmpty('registration_number', registrationNumber);
    putIfNotEmpty('specialty', specialty);
    putIfNotEmpty('highestdegree', highestDegree);
    return body;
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
