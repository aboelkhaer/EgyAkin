import 'package:egy_akin/app/shared/safe_cubit.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/constants/app_strings.dart';
import 'package:egy_akin/app/shared/functions/clean_old_temp_files.dart';
import 'package:egy_akin/app/shared/functions/country_field_validation.dart';
import 'package:egy_akin/app/shared/functions/parent_dependent_options.dart';
import 'package:egy_akin/app/shared/functions/select_question_has_displayable_answer.dart';
import 'package:egy_akin/features/patient_section_details/presentation/utils/patient_section_file_utils.dart';
import 'package:egy_akin/features/patient_section_details/presentation/utils/patient_section_multiple_answer_utils.dart';
import 'package:egy_akin/features/patient_section_details/presentation/utils/section_answers.dart';
import 'package:egy_akin/app/services/localization_service.dart';
import 'package:egy_akin/app/utilities/custom_snack_bar.dart';
import 'package:egy_akin/app/utilities/local_files.dart';
import 'package:egy_akin/features/add_patient/data/models/get_patient_history_for_add_patient.dart';
import 'package:egy_akin/features/patient_section_details/data/models/patient_recommendation_model.dart';
import 'package:egy_akin/features/patient_section_details/data/section_photo.dart';
import 'package:egy_akin/features/patient_section_details/data/models/get_recommendations_model_response.dart';
import 'package:egy_akin/features/patient_section_details/data/models/search_for_dose_model_response.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/create_new_medicine_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/create_recommendations_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/delete_patient_recommendation_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/get_patient_section_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/get_recommendations_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/search_for_dose_in_medication_section_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/update_patient_recommendation_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/update_patient_section_details_usecase.dart';
import 'package:egy_akin/features/patient_section_details/presentation/cubit/patient_section_details_state.dart';
import 'package:egy_akin/features/patient_section_details/presentation/models/repeatable_reading_entry.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PatientSectionDetailsCubit extends SafeCubit<PatientSectionDetailsState> {
  PatientSectionDetailsCubit(
      this._getPatientSectionDetailsUsecase,
      this._updatePatientSectionDetailsUsecase,
      this._getRecommendationsUsecase,
      this._createRecommendationsUsecase,
      this._searchForDoseInMedicationSectionUsecase,
      this._deletePatientRecommendationUsecase,
      this._updateRecommendationUsecase,
      this._createNewMedicineUsecase)
      : super(const PatientSectionDetailsState.initial());
  final GetPatientSectionDetailsUsecase _getPatientSectionDetailsUsecase;
  final UpdatePatientSectionDetailsUsecase _updatePatientSectionDetailsUsecase;
  final GetRecommendationsUsecase _getRecommendationsUsecase;
  final SearchForDoseInMedicationSectionUsecase
      _searchForDoseInMedicationSectionUsecase;
  final DeletePatientRecommendationUsecase _deletePatientRecommendationUsecase;
  final CreateRecommendationsUsecase _createRecommendationsUsecase;
  final UpdatePatientRecommendationUsecase _updateRecommendationUsecase;
  final CreateNewMedicineUsecase _createNewMedicineUsecase;
  static PatientSectionDetailsCubit get(context) => BlocProvider.of(context);

  ScrollController patientSectionDetailsScrollController = ScrollController();
  List<QuestionModel> questionModelList = [];
  Map<String, dynamic> formData = {};
  GlobalKey<FormState> sectionDetailsKeyForm = GlobalKey<FormState>();
  int snackbarErrorCounter = 0;
  String removeFilesId = '';
  int counterChanges = 0;
  String? sectionAiMode;

  /// When true, popping this screen should mark the section completed
  /// on the patients-sections list (e.g. after file upload or adding a dose).
  bool markSectionCompletedOnPop = false;

  void markSectionProgressForBackScreen() {
    markSectionCompletedOnPop = true;
  }

  /// Question id to scroll to after validation failure (UI reads this).
  String? firstInvalidQuestionId;

  /// Index in [questionModelList] for the first invalid question.
  int? firstInvalidQuestionIndex;

  void _emitFieldError(String questionId, String message) {
    firstInvalidQuestionId = questionId;
    firstInvalidQuestionIndex = questionModelList.indexWhere(
      (q) => q.id.toString() == questionId,
    );
    if (firstInvalidQuestionIndex != null && firstInvalidQuestionIndex! < 0) {
      firstInvalidQuestionIndex = null;
    }
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => PatientSectionDetailsState.loaded(
        value.questions,
        false,
        false,
        message,
        snackbarErrorCounter += 1,
        false,
        false,
        0.0,
        false,
        false,
        false,
        counterChanges,
        false,
        false,
        '',
      ),
    ));
  }

  /// Clears the red highlight after the user edits the invalid field.
  void clearInvalidHighlight([String? questionId]) {
    if (firstInvalidQuestionId == null) return;
    if (questionId != null && firstInvalidQuestionId != questionId) return;
    firstInvalidQuestionId = null;
    firstInvalidQuestionIndex = null;
  }

  /// Clears the dialog message only — keeps highlight + scroll target.
  void acknowledgeFieldErrorDialog() {
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) {
        if (value.message.isEmpty) return state;
        return PatientSectionDetailsState.loaded(
          value.questions,
          value.isSubmitLoading,
          value.isSubmitted,
          '',
          value.snackbarErrorCounter,
          value.isChooseFilesLoading,
          value.isChooseFilesLoaded,
          value.uploadFilesProgress,
          value.isGetMedicationsLoading,
          value.isGetMedicationsLoaded,
          value.isSearchMedicationLoading,
          value.counterChanges,
          value.isCreateMedicationLoading,
          value.isCreateMedicationLoaded,
          value.dialogMessage,
        );
      },
    ));
  }

  /// HTML guidance from API (`ai_hint`) for voice recording.
  String? sectionAiHint;

  /// Max voice recording length from API (`ai_voice_time`), in seconds.
  int? sectionAiVoiceTime;

  /// Question ids whose current value was last applied from voice/AI (cleared on manual edit).
  final Set<String> aiFilledQuestionIds = {};

  // Pagination variables for search
  bool isLastPageInSearch = false;
  bool isLoadingMoreForScrollInSearch = false;

  String deletePatientRecommendationId = '';
  deletePatientRecommendation(String patientId) async {
    // Set loading to true at the start
    emit(state.maybeMap(
      orElse: () => state,
      medicationSectionLoaded: (value) =>
          PatientSectionDetailsState.medicationSectionLoaded(
        value.response,
        value.changesCounter,
        '',
        '',
        value.isSubmitLoading,
        value.isSubmitLoaded,
        false,
        value.searchForDoseInMedicationSectionResponse,
        true,
        false,
      ),
    ));
    final result = await _deletePatientRecommendationUsecase.execute(
        DeletePatientRecommendationUsecaseInput(
            patientId: patientId,
            ids: [int.parse(deletePatientRecommendationId)]));

    result.fold(
      (l) {
        emit(state.maybeMap(
          orElse: () => state,
          medicationSectionLoaded: (value) =>
              PatientSectionDetailsState.medicationSectionLoaded(
            value.response,
            value.changesCounter,
            l.message,
            '',
            value.isSubmitLoading,
            value.isSubmitLoaded,
            false,
            value.searchForDoseInMedicationSectionResponse,
            false,
            false,
          ),
        ));
      },
      (deleteResponse) {
        emit(state.maybeMap(
          orElse: () => state,
          medicationSectionLoaded: (value) =>
              PatientSectionDetailsState.medicationSectionLoaded(
            value.response.copyWith(
                data: value.response.data
                    ?.where((element) =>
                        element.id != int.parse(deletePatientRecommendationId))
                    .toList()),
            value.changesCounter,
            deleteResponse.message ?? '',
            '',
            value.isSubmitLoading,
            value.isSubmitLoaded,
            false,
            value.searchForDoseInMedicationSectionResponse,
            false,
            false,
          ),
        ));
      },
    );

    deletePatientRecommendationId = '';
  }

  searchForDoseInMedicationSection(String dose) async {
    // Reset pagination for new search
    currentPageInSearch = 1;
    isLastPageInSearch = false;
    isLoadingMoreForScrollInSearch = false;

    emit(state.maybeMap(
      orElse: () => state,
      medicationSectionLoaded: (value) =>
          PatientSectionDetailsState.medicationSectionLoaded(
        value.response,
        value.changesCounter,
        '',
        '',
        value.isSubmitLoading,
        value.isSubmitLoaded,
        true,
        value.searchForDoseInMedicationSectionResponse,
        value.isDeletePatientRecommendationLoading,
        false,
      ),
    ));
    final result = await _searchForDoseInMedicationSectionUsecase.execute(
        SearchForDoseInMedicationSectionUsecaseInput(
            dose: dose, page: currentPageInSearch));
    result.fold(
      (l) {
        emit(state.maybeMap(
          orElse: () => state,
          medicationSectionLoaded: (value) =>
              PatientSectionDetailsState.medicationSectionLoaded(
            value.response,
            value.changesCounter,
            l.message,
            '',
            value.isSubmitLoading,
            value.isSubmitLoaded,
            false,
            value.searchForDoseInMedicationSectionResponse,
            value.isDeletePatientRecommendationLoading,
            false,
          ),
        ));
      },
      (medicationResponse) {
        // Check if this is the last page based on the initial response
        // If the response is empty or has very few items, it's likely the last page
        if (medicationResponse.data?.data == null ||
            medicationResponse.data!.data!.isEmpty) {
          isLastPageInSearch = true;
        }

        emit(state.maybeMap(
          orElse: () => state,
          medicationSectionLoaded: (value) =>
              PatientSectionDetailsState.medicationSectionLoaded(
            value.response,
            value.changesCounter,
            '',
            '',
            value.isSubmitLoading,
            value.isSubmitLoaded,
            false,
            medicationResponse,
            value.isDeletePatientRecommendationLoading,
            false,
          ),
        ));
      },
    );
  }

  int currentPageInSearch = 1;
  loadMoreSearchForDoseInMedicationSection(String dose) async {
    // Don't load more if we're already at the last page or currently loading
    if (isLoadingMoreForScrollInSearch || isLastPageInSearch) return;

    currentPageInSearch++;
    isLoadingMoreForScrollInSearch = true;

    emit(state.maybeMap(
      orElse: () => state,
      medicationSectionLoaded: (value) =>
          PatientSectionDetailsState.medicationSectionLoaded(
        value.response,
        value.changesCounter,
        '',
        '',
        value.isSubmitLoading,
        value.isSubmitLoaded,
        false, // Keep existing search results visible
        value.searchForDoseInMedicationSectionResponse,
        value.isDeletePatientRecommendationLoading,
        true, // Show loading more indicator
      ),
    ));
    final result = await _searchForDoseInMedicationSectionUsecase.execute(
        SearchForDoseInMedicationSectionUsecaseInput(
            dose: dose, page: currentPageInSearch));
    result.fold(
      (l) {
        currentPageInSearch--; // Roll back the page increment if the API call fails
        isLoadingMoreForScrollInSearch = false;
        emit(state.maybeMap(
          orElse: () => state,
          medicationSectionLoaded: (value) =>
              PatientSectionDetailsState.medicationSectionLoaded(
            value.response,
            value.changesCounter,
            l.message,
            '',
            value.isSubmitLoading,
            value.isSubmitLoaded,
            false,
            value.searchForDoseInMedicationSectionResponse,
            value.isDeletePatientRecommendationLoading,
            false,
          ),
        ));
      },
      (medicationResponse) {
        emit(state.maybeMap(
          orElse: () => state,
          medicationSectionLoaded: (value) {
            // Get existing search results
            final existingSearchResponse =
                value.searchForDoseInMedicationSectionResponse;

            // If we have existing results, append new data to it
            if (existingSearchResponse != null &&
                existingSearchResponse.data != null &&
                medicationResponse.data != null &&
                medicationResponse.data!.data != null) {
              // Get existing dose list
              final existingDoses = List<DoseModelInSearch>.from(
                  existingSearchResponse.data!.data ?? []);
              // Get new dose list
              final newDoses = List<DoseModelInSearch>.from(
                  medicationResponse.data!.data ?? []);

              // Combine the lists
              existingDoses.addAll(newDoses);

              // Create updated data model with combined doses
              final updatedDataModel =
                  SearchForDoseInMedicationSectionDataModelResponse(
                data: existingDoses,
              );

              // Create updated response with combined data
              final updatedResponse =
                  medicationResponse.copyWith(data: updatedDataModel);

              // Check if this is the last page based on response data
              // If the new response is empty, it's definitely the last page
              if (newDoses.isEmpty) {
                isLastPageInSearch = true;
              }

              isLoadingMoreForScrollInSearch = false;

              return PatientSectionDetailsState.medicationSectionLoaded(
                value.response,
                value.changesCounter,
                '',
                '',
                value.isSubmitLoading,
                value.isSubmitLoaded,
                false,
                updatedResponse,
                value.isDeletePatientRecommendationLoading,
                false,
              );
            } else {
              // If no existing results, just use the new response
              isLoadingMoreForScrollInSearch = false;

              return PatientSectionDetailsState.medicationSectionLoaded(
                value.response,
                value.changesCounter,
                '',
                '',
                value.isSubmitLoading,
                value.isSubmitLoaded,
                false,
                medicationResponse,
                value.isDeletePatientRecommendationLoading,
                false,
              );
            }
          },
        ));
      },
    );
  }

  void updateQuestionAnswer(String questionId, dynamic newAnswer) {
    // Create a new list from the existing list
    final updatedQuestionModelList =
        List<QuestionModel>.from(questionModelList);

    final questionIndex = updatedQuestionModelList
        .indexWhere((question) => question.id.toString() == questionId);
    if (questionIndex != -1) {
      updatedQuestionModelList[questionIndex] =
          updatedQuestionModelList[questionIndex].copyWith(answer: newAnswer);
      questionModelList =
          updatedQuestionModelList; // Replace the old list with the new list
      emit(PatientSectionDetailsState.loaded(
        updatedQuestionModelList,
        // Typing while the section is being sent must not free the button.
        state.maybeMap(
          orElse: () => false,
          loaded: (value) => value.isSubmitLoading,
        ),
        false,
        '',
        snackbarErrorCounter,
        false,
        false,
        0.0,
        false,
        false,
        false,
        counterChanges,
        false,
        false,
        '',
      ));
    }
  }

  getPatientSectionDetails(String sectionId, String patientId) async {
    sectionAiMode = null;
    sectionAiHint = null;
    sectionAiVoiceTime = null;
    formData.clear();
    emit(const PatientSectionDetailsState.loading());
    final result = await _getPatientSectionDetailsUsecase.execute(
        GetPatientSectionDetailsUsecaseInput(
            patientId: patientId, sectionId: sectionId));

    result.fold(
      (l) {
        sectionAiHint = null;
        sectionAiVoiceTime = null;
        emit(PatientSectionDetailsState.error(l.message));
      },
      (response) async {
        _savedAnswerIds
          ..clear()
          ..addAll(answeredQuestionIds(response.data ?? []));
        _undatedReadings.clear();
        questionModelList =
            _hydrateRepeatableAnswersFromApi(response.data ?? []);
        sectionAiMode = response.aiMode?.trim().toLowerCase();
        sectionAiHint = response.aiHint;
        sectionAiVoiceTime = response.aiVoiceTime;
        aiFilledQuestionIds.clear();
        emit(PatientSectionDetailsState.loaded(
          questionModelList,
          false,
          false,
          '',
          0,
          false,
          false,
          0.0,
          false,
          false,
          false,
          counterChanges,
          false,
          false,
          '',
        ));
      },
    );
  }

  /// Questions that had an answer on the server when the section opened.
  final Set<String> _savedAnswerIds = {};

  /// Readings the server holds without a date, by question id. The list on the
  /// screen has no place for them, but a save replaces the whole list: they go
  /// back with it as they came.
  final Map<String, List<dynamic>> _undatedReadings = {};

  /// What Submit sends.
  Map<String, dynamic> _answersToSend() {
    final answers = withoutUnsavedBlanks(
      sanitizeMultipleAnswersInFormData(formData, questionModelList),
      _savedAnswerIds,
    );
    for (final MapEntry(key: id, value: undated) in _undatedReadings.entries) {
      final readings = answers[id];
      if (readings is List) answers[id] = [...readings, ...undated];
    }
    return answers;
  }

  List<QuestionModel> _hydrateRepeatableAnswersFromApi(
      List<QuestionModel> questions) {
    return questions.map((question) {
      if (question.type?.trim() != AppStrings.questionTypeRepeatable) {
        return question;
      }

      final id = question.id?.toString();
      final undated = RepeatableReadingEntry.undatedOf(question.answer);
      if (id != null && undated.isNotEmpty) _undatedReadings[id] = undated;

      final entries = RepeatableReadingEntry.listFromAnswer(question.answer);
      if (entries.isEmpty) return question;

      final payload = RepeatableReadingEntry.toApiPayload(entries);
      if (id != null) {
        formData[id] = payload;
      }
      return question.copyWith(answer: payload);
    }).toList();
  }

  getMedicationSection(String patientId) async {
    emit(const PatientSectionDetailsState.loading());
    final result = await _getRecommendationsUsecase.execute(patientId);

    result.fold(
      (l) {
        emit(PatientSectionDetailsState.error(l.message));
      },
      (response) async {
        sectionAiMode = null;
        sectionAiHint = null;
        sectionAiVoiceTime = null;
        emit(PatientSectionDetailsState.medicationSectionLoaded(
          response,
          counterChanges,
          '',
          '',
          false,
          false,
          false,
          null,
          false,
          false,
        ));
      },
    );
  }

  updateScreen() {
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => PatientSectionDetailsState.loaded(
        value.questions,
        false,
        false,
        '',
        snackbarErrorCounter += 1,
        false,
        false,
        0.0,
        false,
        false,
        false,
        counterChanges,
        false,
        false,
        '',
      ),
    ));
  }

  updatePatientSectionDetails(String sectionId, String patientId) async {
    if (_answersToSend().isNotEmpty) {
      bool isValid = true;

      for (var question in questionModelList) {
        final qid = question.id?.toString() ?? '';
        if (question.mandatory == true) {
          if (question.type == AppStrings.questionTypeMultiple ||
              question.type == AppStrings.multipleType) {
            final questionId = question.id?.toString();
            if (!hasValidMultipleAnswer(
              storedInForm: questionId != null ? formData[questionId] : null,
              storedOnQuestion: question.answer,
            )) {
              final messageKey = multipleValidationMessageKey(
                storedInForm: questionId != null ? formData[questionId] : null,
                storedOnQuestion: question.answer,
              );

              _emitFieldError(
                qid,
                '${LocalizationService.instance.translate(messageKey)} \n{${question.question}}',
              );

              isValid = false;
              break;
            }
          }

          if (question.type == AppStrings.selectType ||
              question.type == AppStrings.questionTypeSelect) {
            if (!_hasValidSelectAnswer(question)) {
              _emitFieldError(
                qid,
                '${LocalizationService.instance.translate(AppStrings.youMustSelectAtLeastOneChoice)} \n{${question.question}}',
              );

              isValid = false;
              break;
            }
          }
          if (question.question == 'Name') {
            if (formData.containsKey(question.id.toString())) {
              final name = '${formData[question.id.toString()] ?? ''}';

              // Regular expression for checking only English alphabetic characters
              RegExp englishCharRegex = RegExp(r'^[a-zA-Z\s]+$');

              if (!englishCharRegex.hasMatch(name)) {
                _emitFieldError(
                  qid,
                  LocalizationService.instance.translate(
                      AppStrings.nameShouldContainOnlyEnglishLetters),
                );

                isValid = false;
                break;
              }
            }
          }
          if (question.type == AppStrings.questionTypeString) {
            if (question.question == 'National ID' ||
                question.question == 'Phone' ||
                question.question == 'Mobile') {
              final raw = question.answer?.toString() ?? '';
              final country = _countryForQuestion(question);
              final rule = resolveValidationRule(
                validationByParent: question.validationByParent,
                validation: question.validation,
                country: country,
              );
              final fallback = LocalizationService.instance.translate(
                question.question == 'National ID'
                    ? AppStrings.nationalIDShouldHave14Digits
                    : AppStrings.phoneShouldHave11Digits,
              );
              final error = question.question == 'National ID'
                  ? validateWithRule(
                      raw,
                      rule: rule,
                      fallbackMessage: fallback,
                    )
                  : validatePhoneForCountry(
                      value: raw,
                      isoCode: _isoCodeForCountry(country),
                      rule: rule,
                      fallbackMessage: fallback,
                    );
              if (error != null) {
                _emitFieldError(qid, error);
                isValid = false;
                break;
              }
            }

            if (question.question == 'Age') {
              // The server can send a number, or nothing.
              final age = '${question.answer ?? ''}'.trim();

              if (age.isEmpty) {
                _emitFieldError(
                  qid,
                  '${LocalizationService.instance.translate(AppStrings.thisQuestionIsRequired)} \n{${question.question}}',
                );
                isValid = false;
                break;
              }

              if (int.tryParse(age) == null ||
                  (int.parse(age) > 119 || int.parse(age) <= 0)) {
                _emitFieldError(
                  qid,
                  LocalizationService.instance
                      .translate(AppStrings.ageShouldBeLessThan120),
                );

                isValid = false;
                break;
              }
            }

          }
          if (question.type == AppStrings.questionTypeRepeatable) {
            final answer = question.answer;
            final isEmpty =
                answer == null || (answer is List && answer.isEmpty);
            if (isEmpty) {
              _emitFieldError(
                qid,
                '${LocalizationService.instance.translate(AppStrings.thisQuestionIsRequired)} \n{${question.question}}',
              );
              isValid = false;
              break;
            }
            continue;
          }

          if (question.answer == null || question.answer == '') {
            _emitFieldError(
              qid,
              '${LocalizationService.instance.translate(AppStrings.thisQuestionIsRequired)} \n{${question.question}}',
            );

            isValid = false;
            break;
          }
        }
      }

      if (isValid == true) {
        firstInvalidQuestionId = null;
        firstInvalidQuestionIndex = null;
        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) => PatientSectionDetailsState.loaded(
            value.questions,
            true,
            false,
            '',
            snackbarErrorCounter += 1,
            false,
            false,
            0.0,
            false,
            false,
            false,
            counterChanges,
            false,
            false,
            '',
          ),
        ));

        final result = await _updatePatientSectionDetailsUsecase.execute(
            UpdatePatientSectionDetailsUsecaseInput(
              patientId: patientId,
              sectionId: sectionId,
              map: _answersToSend(),
            ));

        result.fold(
          (l) {
            emit(state.maybeMap(
              orElse: () => state,
              loaded: (value) => PatientSectionDetailsState.loaded(
                value.questions,
                false,
                false,
                l.message,
                snackbarErrorCounter += 1,
                false,
                false,
                0.0,
                false,
                false,
                false,
                counterChanges,
                false,
                false,
                '',
              ),
            ));
          },
          (response) async {
            emit(state.maybeMap(
              orElse: () => state,
              loaded: (value) => PatientSectionDetailsState.loaded(
                value.questions,
                false,
                true,
                response.message.toString(),
                snackbarErrorCounter += 1,
                false,
                false,
                0.0,
                false,
                false,
                false,
                counterChanges,
                false,
                false,
                '',
              ),
            ));
          },
        );
      } else {}
    } else {
      emit(state.maybeMap(
        orElse: () => state,
        loaded: (value) => PatientSectionDetailsState.loaded(
          value.questions,
          false,
          false,
          LocalizationService.instance
              .translate(AppStrings.youShouldUpdateAnyDataToSubmit),
          snackbarErrorCounter += 1,
          false,
          false,
          0.0,
          false,
          false,
          false,
          counterChanges,
          false,
          false,
          '',
        ),
      ));
    }
  }

  /// Takes every file off a question. The files go back on the screen when
  /// the server refuses; its words are in the state then.
  Future<void> removeAllFilesInFilesQuestion({
    required String patientId,
    required String sectionId,
    required String questionId,
  }) async {
    final typedBefore = formData[questionId];
    final answerBefore = questionModelList
        .where((question) => question.id.toString() == questionId)
        .firstOrNull
        ?.answer;

    formData.remove(questionId);
    _showFilesOfQuestion(questionId, const []);

    final result = await _updatePatientSectionDetailsUsecase.execute(
      UpdatePatientSectionDetailsUsecaseInput(
        patientId: patientId,
        sectionId: sectionId,
        map: {questionId: []},
      ),
    );

    result.fold(
      (failure) {
        if (typedBefore != null) formData[questionId] = typedBefore;
        _showFilesOfQuestion(
          questionId,
          answerBefore,
          message: failure.message,
        );
      },
      (_) => _savedAnswerIds.remove(questionId),
    );
  }

  void _showFilesOfQuestion(
    String questionId,
    dynamic files, {
    String message = '',
  }) {
    questionModelList = [
      for (final question in questionModelList)
        question.id.toString() == questionId
            ? question.copyWith(answer: files)
            : question,
    ];
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => PatientSectionDetailsState.loaded(
        questionModelList,
        value.isSubmitLoading,
        value.isSubmitted,
        message,
        snackbarErrorCounter += 1,
        value.isChooseFilesLoading,
        value.isChooseFilesLoaded,
        0.0,
        false,
        false,
        false,
        counterChanges,
        false,
        false,
        '',
      ),
    ));
  }

  String questionIndexWhichDoctorClicked = '';
  pickFilesForQuestions(
      int questionIndex, String patientId, String sectionId, context) async {
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => PatientSectionDetailsState.loaded(
        value.questions,
        value.isSubmitLoading,
        value.isSubmitted,
        '',
        snackbarErrorCounter += 1,
        true,
        false,
        0.0,
        false,
        false,
        false,
        counterChanges,
        false,
        false,
        '',
      ),
    ));

    // Pick multiple files
    final pickedFiles = await FilePicker.pickFiles();
    if (pickedFiles.isNotEmpty) {
      List<Map<String, String>> filesList = [];
      int totalSizeInBytes = 0;

      // Validate each file
      for (var pickedFile in pickedFiles) {
        File file = LocalFiles.fromPlatformFile(pickedFile)!;
        int fileSize = await LocalFiles.length(file); // Size in bytes
        double fileSizeInMB = fileSize / (1024 * 1024); // Convert to MB

        // Check if individual file exceeds 1MB
        if (fileSizeInMB > 2) {
          emit(state.maybeMap(
            orElse: () => state,
            loaded: (value) => PatientSectionDetailsState.loaded(
              value.questions,
              value.isSubmitLoading,
              value.isSubmitted,
              '${LocalizationService.instance.translate(AppStrings.file)} ${pickedFile.name} ${LocalizationService.instance.translate(AppStrings.exceedsThe2MBLimit)}',
              snackbarErrorCounter += 1,
              false,
              false,
              0.0,
              false,
              false,
              false,
              counterChanges,
              false,
              false,
              '',
            ),
          ));
          return;
        }

        // Add file size to the total
        totalSizeInBytes += fileSize;
      }

      // Check if total size exceeds 5MB
      double totalSizeInMB =
          totalSizeInBytes / (1024 * 1024); // Convert total to MB
      if (totalSizeInMB > 10) {
        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) => PatientSectionDetailsState.loaded(
            value.questions,
            value.isSubmitLoading,
            value.isSubmitted,
            LocalizationService.instance
                .translate(AppStrings.totalSizeOfSelectedFilesExceeds10MB),
            snackbarErrorCounter += 1,
            false,
            false,
            0.0,
            false,
            false,
            false,
            counterChanges,
            false,
            false,
            '',
          ),
        ));
        return;
      }

      // Show dialog with no dismiss while reading and uploading
      showDialog(
        context: context,
        barrierDismissible: false, // Prevent dismissing the dialog
        builder: (BuildContext context) {
          return Dialog(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(width: 16),
                  Text(LocalizationService.instance
                      .translate(AppStrings.uploadingFiles)),
                ],
              ),
            ),
          );
        },
      );

      // Process valid files
      try {
        for (final pickedFile in pickedFiles) {
          final fileName = pickedFile.name;
          final picked = LocalFiles.fromPlatformFile(pickedFile)!;
          final bytes = await LocalFiles.readBytes(picked);
          // What is sent from here on is in the list.
          unawaited(deleteTempCopies([picked]));
          const pictures = [
            '.jpg',
            '.jpeg',
            '.png',
            '.gif',
            '.bmp',
            '.tiff',
            '.webp',
          ];
          filesList.add({
            'file_name': fileName,
            'file_data': pictures.any(fileName.toLowerCase().endsWith)
                ? await sectionPhotoBase64(bytes)
                : base64Encode(bytes),
          });
        }
      } catch (_) {
        if (context.mounted) Navigator.pop(context);
        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) => PatientSectionDetailsState.loaded(
            value.questions,
            value.isSubmitLoading,
            value.isSubmitted,
            LocalizationService.instance
                .translate('The file could not be opened. Try again.'),
            snackbarErrorCounter += 1,
            false,
            false,
            0.0,
            false,
            false,
            false,
            counterChanges,
            false,
            false,
            '',
          ),
        ));
        return;
      }

      final questionId = questionModelList[questionIndex].id.toString();
      // Keep already-uploaded files and append the newly picked ones,
      // otherwise the API replaces the whole list.
      final mergedFiles = _mergeExistingFilesWithNewUploads(
        questionId: questionId,
        questionIndex: questionIndex,
        newlyPicked: filesList,
      );
      formData[questionId] = mergedFiles;

      emit(state.maybeMap(
        orElse: () => state,
        loaded: (value) => PatientSectionDetailsState.loaded(
          value.questions,
          value.isSubmitLoading,
          value.isSubmitted,
          '',
          snackbarErrorCounter += 1,
          false,
          true,
          0.0,
          false,
          false,
          false,
          counterChanges,
          false,
          false,
          '',
        ),
      ));

      // API call to upload files (send only this question so other
      // answers are not wiped while appending files).
      final getResponse = await _updatePatientSectionDetailsUsecase.execute(
          UpdatePatientSectionDetailsUsecaseInput(
              patientId: patientId,
              sectionId: sectionId,
              map: {questionId: mergedFiles}));
      getResponse.fold(
        (l) {
          // The screen was left: its loading box went with it.
          if (!context.mounted) return;
          Navigator.pop(context);
          customSnackBar(context: context, message: l.message);
        },
        (response) async {
          if (context.mounted) {
            Navigator.pop(context);
            customSnackBar(
                context: context, message: response.message.toString());
          }
          markSectionProgressForBackScreen();
          await _refreshFileQuestionAfterUpload(
            questionIndex: questionIndex,
            sectionId: sectionId,
            patientId: patientId,
          );
        },
      );
    }

    // Reset state after processing
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => PatientSectionDetailsState.loaded(
        value.questions,
        value.isSubmitLoading,
        value.isSubmitted,
        '',
        snackbarErrorCounter += 1,
        false,
        false,
        0.0,
        false,
        false,
        false,
        counterChanges,
        false,
        false,
        '',
      ),
    ));
  }

  Future<void> _refreshFileQuestionAfterUpload({
    required int questionIndex,
    required String sectionId,
    required String patientId,
  }) async {
    final questionId = questionModelList[questionIndex].id?.toString();
    if (questionId == null) return;

    final result = await _getPatientSectionDetailsUsecase.execute(
      GetPatientSectionDetailsUsecaseInput(
        patientId: patientId,
        sectionId: sectionId,
      ),
    );

    result.fold(
      (l) {},
      (response) {
        // Only the files question: the other questions keep what was typed
        // and not sent yet.
        final updated = (response.data ?? const <QuestionModel>[])
            .where((q) => q.id?.toString() == questionId)
            .firstOrNull;
        if (updated == null) return;
        if (!isBlankAnswer(updated.answer)) _savedAnswerIds.add(questionId);

        questionModelList[questionIndex] = updated;
        formData.remove(questionId);

        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) => PatientSectionDetailsState.loaded(
            List<QuestionModel>.from(questionModelList),
            value.isSubmitLoading,
            value.isSubmitted,
            value.message,
            snackbarErrorCounter,
            false,
            true,
            0.0,
            value.isGetMedicationsLoading,
            value.isGetMedicationsLoaded,
            value.isSearchMedicationLoading,
            counterChanges + 1,
            value.isCreateMedicationLoading,
            value.isCreateMedicationLoaded,
            value.dialogMessage,
          ),
        ));
      },
    );
  }

  List<dynamic> _existingFilesForQuestion({
    required String questionId,
    required int questionIndex,
  }) {
    final formEntry = formData[questionId];
    if (formEntry is List && formEntry.isNotEmpty) {
      return List<dynamic>.from(formEntry);
    }

    final answer = questionModelList[questionIndex].answer;
    if (answer is List && answer.isNotEmpty) {
      return List<dynamic>.from(answer);
    }
    return const [];
  }

  /// Builds the payload as [existing kept files] + [newly picked uploads]
  /// so adding more files does not wipe previous ones on the API.
  List<dynamic> _mergeExistingFilesWithNewUploads({
    required String questionId,
    required int questionIndex,
    required List<Map<String, String>> newlyPicked,
  }) {
    final existing = _existingFilesForQuestion(
      questionId: questionId,
      questionIndex: questionIndex,
    );
    final kept = <dynamic>[];

    for (final item in existing) {
      if (item is String && isRemoteFileUrl(item)) {
        kept.add(item);
        continue;
      }

      if (item is Map) {
        final map = Map<String, dynamic>.from(
          item.map((k, v) => MapEntry(k.toString(), v)),
        );
        final url = remoteFileUrlFromEntry(map);
        if (url != null) {
          kept.add({
            'file_name': fileDisplayName(map),
            'file_url': url,
          });
          continue;
        }

        final data = map['file_data']?.toString();
        if (data != null && data.isNotEmpty && !isRemoteFileUrl(data)) {
          kept.add({
            'file_name': map['file_name']?.toString() ?? 'file',
            'file_data': data,
          });
        }
      }
    }

    return [...kept, ...newlyPicked];
  }

// Add these methods to your cubit:
  String getCurrentWholeValue(int index) {
    final current = questionModelList[index].answer ?? 0.0;
    if (current is double) return current.toString().split('.')[0];
    if (current is String)
      return double.tryParse(current)?.toString().split('.')[0] ?? '0';
    return '0';
  }

  String getCurrentDecimalValue(int index) {
    final current = questionModelList[index].answer ?? 0.0;
    if (current is double) {
      final parts = current.toString().split('.');
      return parts.length > 1
          ? parts[1].padRight(2, '0').substring(0, 2)
          : '00';
    }
    if (current is String) {
      final parsed = double.tryParse(current);
      if (parsed != null) {
        final parts = parsed.toString().split('.');
        return parts.length > 1
            ? parts[1].padRight(2, '0').substring(0, 2)
            : '00';
      }
    }
    return '00';
  }

  /// True when the server took it; its refusal is in the state.
  Future<bool> addPatientRecommendation(
      PatientRecommendationModel medication, String patientId) async {
    // Show loading state
    emit(state.maybeMap(
      orElse: () => state,
      medicationSectionLoaded: (value) =>
          PatientSectionDetailsState.medicationSectionLoaded(
        value.response,
        value.changesCounter,
        '',
        '',
        true, // Set loading to true
        value.isSubmitLoaded,
        value.isSearchMedicationLoading,
        value.searchForDoseInMedicationSectionResponse,
        value.isDeletePatientRecommendationLoading,
        false,
      ),
    ));

    // Prepare the request body
    final Map<String, dynamic> body = {
      'recommendations': [
        {
          'dose_name': medication.doseName,
          'dose': medication.dose,
          'route': medication.route,
          'frequency': medication.frequency,
          'duration': medication.duration,
          'type': medication.type,
          'content': medication.content,
        }
      ],
    };

    // Call the API
    final result = await _createRecommendationsUsecase.execute(
      CreateRecommendationsUsecaseInput(
        patientId: patientId,
        body: body,
      ),
    );

    return result.fold(
      (failure) {
        // Handle failure
        emit(state.maybeMap(
          orElse: () => state,
          medicationSectionLoaded: (value) =>
              PatientSectionDetailsState.medicationSectionLoaded(
            value.response,
            value.changesCounter,
            failure.message,
            '',
            false,
            value.isSubmitLoaded,
            value.isSearchMedicationLoading,
            value.searchForDoseInMedicationSectionResponse,
            value.isDeletePatientRecommendationLoading,
            false,
          ),
        ));
        return false;
      },
      (response) {
        // Handle success
        markSectionProgressForBackScreen();
        emit(state.maybeMap(
          orElse: () => state,
          medicationSectionLoaded: (value) {
            final updatedData = List<GetRecommendationsDataModelResponse>.from(
                value.response.data ?? []);

            // Use the actual data from the API response if available
            if (response.data != null && response.data!.isNotEmpty) {
              // Add the newly created recommendation with the actual ID from the API
              updatedData.insertAll(0, response.data!);
            } else {
              // Fallback to creating a new recommendation with the temporary ID
              final newMedication = GetRecommendationsDataModelResponse(
                id: int.tryParse(medication.id),
                doseName: medication.doseName,
                dose: medication.dose,
                route: medication.route,
                frequency: medication.frequency,
                duration: medication.duration,
                type: medication.type,
                content: medication.content,
              );
              updatedData.insert(0, newMedication);
            }

            return PatientSectionDetailsState.medicationSectionLoaded(
              value.response.copyWith(data: updatedData),
              value.changesCounter + 1,
              response.message ?? '',
              '',
              false,
              value.isSubmitLoaded,
              value.isSearchMedicationLoading,
              value.searchForDoseInMedicationSectionResponse,
              value.isDeletePatientRecommendationLoading,
              false,
            );
          },
        ));
        return true;
      },
    );
  }

  /// True when the server took it; its refusal is in the state.
  Future<bool> updatePatientRecommendation(
    PatientRecommendationModel medication,
    String patientId,
  ) async {
    // Show loading state
    emit(state.maybeMap(
      orElse: () => state,
      medicationSectionLoaded: (value) =>
          PatientSectionDetailsState.medicationSectionLoaded(
        value.response,
        value.changesCounter,
        '',
        '',
        true, // Set loading to true
        value.isSubmitLoaded,
        value.isSearchMedicationLoading,
        value.searchForDoseInMedicationSectionResponse,
        value.isDeletePatientRecommendationLoading,
        false,
      ),
    ));

    // Prepare the request body
    final Map<String, dynamic> body = {
      'recommendations': [
        {
          'id': int.parse(medication.id),
          'dose_name': medication.doseName,
          'dose': medication.dose,
          'route': medication.route,
          'frequency': medication.frequency,
          'duration': medication.duration,
          'type': medication.type,
          'content': medication.content,
        }
      ],
    };

    // Call the API
    final result = await _updateRecommendationUsecase.execute(
      UpdatePatientRecommendationUsecaseInput(
        patientId: patientId,
        body: body,
      ),
    );

    return result.fold(
      (failure) {
        // Handle failure
        emit(state.maybeMap(
          orElse: () => state,
          medicationSectionLoaded: (value) =>
              PatientSectionDetailsState.medicationSectionLoaded(
            value.response,
            value.changesCounter,
            failure.message,
            '',
            false,
            value.isSubmitLoaded,
            value.isSearchMedicationLoading,
            value.searchForDoseInMedicationSectionResponse,
            value.isDeletePatientRecommendationLoading,
            false,
          ),
        ));
        return false;
      },
      (response) {
        // Handle success
        emit(state.maybeMap(
          orElse: () => state,
          medicationSectionLoaded: (value) {
            // Update the existing medication in the list
            final updatedData = List<GetRecommendationsDataModelResponse>.from(
                value.response.data ?? []);
            final index = updatedData.indexWhere(
                (element) => element.id == int.parse(medication.id));

            if (index != -1) {
              updatedData[index] = GetRecommendationsDataModelResponse(
                id: int.parse(medication.id),
                doseName: medication.doseName,
                dose: medication.dose,
                route: medication.route,
                frequency: medication.frequency,
                duration: medication.duration,
                type: medication.type,
                content: medication.content,
              );
            }

            return PatientSectionDetailsState.medicationSectionLoaded(
              value.response.copyWith(data: updatedData),
              value.changesCounter + 1,
              response.message ?? '',
              '',
              false,
              value.isSubmitLoaded,
              value.isSearchMedicationLoading,
              value.searchForDoseInMedicationSectionResponse,
              value.isDeletePatientRecommendationLoading,
              false,
            );
          },
        ));
        return true;
      },
    );
  }

  Future<bool> createNewMedicine(
    String title,
    String description,
    String dose,
  ) async {
    // Show loading state
    emit(state.maybeMap(
      orElse: () => state,
      medicationSectionLoaded: (value) =>
          PatientSectionDetailsState.medicationSectionLoaded(
        value.response,
        value.changesCounter,
        '',
        '',
        true, // Set loading to true
        value.isSubmitLoaded,
        value.isSearchMedicationLoading,
        value.searchForDoseInMedicationSectionResponse,
        value.isDeletePatientRecommendationLoading,
        false,
      ),
    ));

    // Call the API
    final result = await _createNewMedicineUsecase.execute(
      CreateNewMedicineUsecaseInput(
        title: title,
        description: description,
        dose: dose,
      ),
    );

    return result.fold(
      (failure) {
        // Handle failure
        emit(state.maybeMap(
          orElse: () => state,
          medicationSectionLoaded: (value) =>
              PatientSectionDetailsState.medicationSectionLoaded(
            value.response,
            value.changesCounter,
            failure.message,
            '',
            false,
            value.isSubmitLoaded,
            value.isSearchMedicationLoading,
            value.searchForDoseInMedicationSectionResponse,
            value.isDeletePatientRecommendationLoading,
            false,
          ),
        ));
        return false; // Return false for failure
      },
      (response) {
        // Handle success
        emit(state.maybeMap(
          orElse: () => state,
          medicationSectionLoaded: (value) {
            return PatientSectionDetailsState.medicationSectionLoaded(
              value.response,
              value.changesCounter + 1,
              response.message ?? '',
              '',
              false,
              value.isSubmitLoaded,
              value.isSearchMedicationLoading,
              value.searchForDoseInMedicationSectionResponse,
              value.isDeletePatientRecommendationLoading,
              false,
            );
          },
        ));
        return true; // Return true for success
      },
    );
  }

  dynamic _normalizeVoiceAnswer(QuestionModel question, dynamic value) {
    if (question.type == AppStrings.multipleType) {
      if (value is Map<String, dynamic>) return value;
      if (value is List) {
        return {
          AppStrings.answers: value,
          AppStrings.otherField: AppStrings.empty,
        };
      }
      if (value is String && value.trim().isNotEmpty) {
        return {
          AppStrings.answers: value.split(',').map((e) => e.trim()).toList(),
          AppStrings.otherField: AppStrings.empty,
        };
      }
    }

    if (question.type == AppStrings.questionTypeSelect) {
      if (value is Map<String, dynamic>) return value;
      return {
        AppStrings.answers: value,
        AppStrings.otherField: AppStrings.empty,
      };
    }

    return value;
  }

  bool _hasValidSelectAnswer(QuestionModel question) {
    final questionId = question.id?.toString();
    if (questionId == null) return false;

    return selectQuestionHasDisplayableAnswer(
          optionValues: question.values,
          storedAnswer: formData[questionId],
        ) ||
        selectQuestionHasDisplayableAnswer(
          optionValues: question.values,
          storedAnswer: question.answer,
        );
  }

  bool _hasDisplayableAiAnswer(QuestionModel question, dynamic value) {
    if (value == null) return false;

    if (question.type == AppStrings.questionTypeSelect) {
      return selectQuestionHasDisplayableAnswer(
        optionValues: question.values,
        storedAnswer: value,
      );
    }

    if (question.type == AppStrings.questionTypeMultiple) {
      if (value is Map) {
        final answers = value[AppStrings.answers];
        if (answers is List) return answers.isNotEmpty;
        if (answers is String) return answers.trim().isNotEmpty;
        return answers != null;
      }
      if (value is List) return value.isNotEmpty;
      if (value is String) return value.trim().isNotEmpty;
      return false;
    }

    if (value is String) return value.trim().isNotEmpty;
    if (value is Map) return value.isNotEmpty;
    if (value is List) return value.isNotEmpty;
    return true;
  }

  /// Whether the last AI result had something for a question the doctor had
  /// answered already; that answer stays.
  bool aiKeptOwnAnswers = false;

  /// Applies an AI (voice or image) result; returns how many questions it
  /// filled or changed. Readings are added to the list; any other answer that
  /// the AI did not write itself stays as it is.
  int applyVoiceAnswers(Map<String, dynamic> answersMap) {
    aiKeptOwnAnswers = false;
    if (questionModelList.isEmpty) return 0;
    var filledCount = 0;
    final answers = aiAnswersById(answersMap, questionModelList);
    final updatedQuestionModelList =
        List<QuestionModel>.from(questionModelList);

    for (var i = 0; i < updatedQuestionModelList.length; i++) {
      final question = updatedQuestionModelList[i];
      final idKey = question.id.toString();
      final value = answers[idKey];
      // A result with no content must never clear an existing answer.
      if (isBlankAnswer(value)) continue;

      dynamic normalizedValue;
      if (question.type == AppStrings.questionTypeRepeatable) {
        normalizedValue = RepeatableReadingEntry.mergeIncomingReadings(
          formData[idKey] ?? question.answer,
          value,
        );
        if (normalizedValue == null) continue;
      } else {
        normalizedValue = _normalizeVoiceAnswer(question, value);
        final current = formData[idKey] ?? question.answer;
        if (!aiFilledQuestionIds.contains(idKey) && !isBlankAnswer(current)) {
          if (!sameAnswer(current, normalizedValue)) aiKeptOwnAnswers = true;
          continue;
        }
      }
      formData[idKey] = normalizedValue;
      filledCount++;
      updatedQuestionModelList[i] = question.copyWith(answer: normalizedValue);
      if (_hasDisplayableAiAnswer(question, normalizedValue)) {
        aiFilledQuestionIds.add(idKey);
      } else {
        aiFilledQuestionIds.remove(idKey);
      }
    }
    questionModelList = updatedQuestionModelList;

    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => PatientSectionDetailsState.loaded(
        updatedQuestionModelList,
        value.isSubmitLoading,
        value.isSubmitted,
        value.message,
        snackbarErrorCounter + 1,
        value.isChooseFilesLoading,
        value.isChooseFilesLoaded,
        value.uploadFilesProgress,
        value.isGetMedicationsLoading,
        value.isGetMedicationsLoaded,
        value.isSearchMedicationLoading,
        counterChanges + 1,
        value.isCreateMedicationLoading,
        value.isCreateMedicationLoaded,
        value.dialogMessage,
      ),
    ));
    return filledCount;
  }

  void clearAiFilledMark(String questionId) {
    if (!aiFilledQuestionIds.remove(questionId)) return;
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => PatientSectionDetailsState.loaded(
        value.questions,
        value.isSubmitLoading,
        value.isSubmitted,
        value.message,
        value.snackbarErrorCounter + 1,
        value.isChooseFilesLoading,
        value.isChooseFilesLoaded,
        value.uploadFilesProgress,
        value.isGetMedicationsLoading,
        value.isGetMedicationsLoaded,
        value.isSearchMedicationLoading,
        counterChanges,
        value.isCreateMedicationLoading,
        value.isCreateMedicationLoaded,
        value.dialogMessage,
      ),
    ));
  }

  String? _countryForQuestion(QuestionModel question) {
    final parentId = question.dependsOnQuestionId;
    if (parentId != null) {
      for (final q in questionModelList) {
        if (q.id == parentId) {
          return parentAnswerFromForm({parentId.toString(): q.answer}, parentId);
        }
      }
    }
    for (final q in questionModelList) {
      if (q.question == 'Country') {
        return parentAnswerFromForm({q.id.toString(): q.answer}, q.id);
      }
    }
    return null;
  }

  String? _isoCodeForCountry(String? country) {
    if (country == null || country.isEmpty) return null;
    for (final q in questionModelList) {
      if (q.question == 'Country' && q.optionCodes != null) {
        return q.optionCodes![country];
      }
    }
    return null;
  }
}
