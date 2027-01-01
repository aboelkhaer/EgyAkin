import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/create_new_medicine_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/create_recommendations_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/delete_patient_recommendation_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/get_recommendations_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/search_for_dose_in_medication_section_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/update_patient_recommendation_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository implements PatientSectionDetailsRepository {
  List<QuestionModel> questions = const [];
  final sent = <Map<String, dynamic>>[];

  /// The next save waits for it.
  Completer<Either<Failure, UpdatePatientSectionDetailsModelResponse>> save =
      Completer();

  @override
  Future<Either<Failure, GetPatientSectionDetailsModelResponse>>
  getPatientSectionDetails(String sectionId, String patientId) async =>
      Right(GetPatientSectionDetailsModelResponse(data: questions));

  @override
  Future<Either<Failure, UpdatePatientSectionDetailsModelResponse>>
  updatePatientSectionDetails(
    String sectionId,
    String patientId,
    Map<String, dynamic> map,
  ) {
    sent.add(map);
    return save.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  late _Repository repo;
  late PatientSectionDetailsCubit cubit;

  Future<void> open(List<QuestionModel> questions) async {
    repo.questions = questions;
    await cubit.getPatientSectionDetails('2', '9');
  }

  setUp(() {
    repo = _Repository();
    cubit = PatientSectionDetailsCubit(
      GetPatientSectionDetailsUsecase(repo),
      UpdatePatientSectionDetailsUsecase(repo),
      GetRecommendationsUsecase(repo),
      CreateRecommendationsUsecase(repo),
      SearchForDoseInMedicationSectionUsecase(repo),
      DeletePatientRecommendationUsecase(repo),
      UpdatePatientRecommendationUsecase(repo),
      CreateNewMedicineUsecase(repo),
    );
  });

  tearDown(() => cubit.close());

  bool submitting() => cubit.state.maybeMap(
    orElse: () => false,
    loaded: (value) => value.isSubmitLoading,
  );

  test('"Remove all" that fails puts the files back and says why', () async {
    await open(const [
      QuestionModel(
        id: 5,
        question: 'Reports',
        type: AppStrings.questionTypeFiles,
        answer: ['a.pdf', 'b.pdf'],
      ),
    ]);
    final done = cubit.removeAllFilesInFilesQuestion(
      patientId: '9',
      sectionId: '2',
      questionId: '5',
    );
    expect(cubit.questionModelList.single.answer, isEmpty);
    repo.save.complete(Left(Failure(0, 'No connection')));
    await done;

    expect(cubit.questionModelList.single.answer, ['a.pdf', 'b.pdf']);
    expect(
      cubit.state.maybeMap(
        orElse: () => '',
        loaded: (value) => value.message,
      ),
      'No connection',
    );
  });

  test('typing during a submit does not free the button', () async {
    await open(const [
      QuestionModel(id: 1, question: 'Note', type: 'string', mandatory: false),
    ]);
    cubit.formData['1'] = 'x';
    cubit.updatePatientSectionDetails('2', '9');
    await pumpEventQueue();
    expect(repo.sent, hasLength(1));
    expect(submitting(), isTrue);

    cubit.updateQuestionAnswer('1', 'xy');
    expect(submitting(), isTrue);
    repo.save.complete(Left(Failure(0, 'No connection')));
    await pumpEventQueue();
    expect(submitting(), isFalse);
  });

  test('readings without a date go back with the list', () async {
    await open(const [
      QuestionModel(
        id: 7,
        question: 'Creatinine',
        type: AppStrings.questionTypeRepeatable,
        mandatory: false,
        answer: [
          {'value': '1.1', 'timestamp': null},
          {'value': '1.2', 'timestamp': '2026-12-01T08:00:00'},
        ],
      ),
    ]);
    cubit.updatePatientSectionDetails('2', '9');
    await pumpEventQueue();

    final values = (repo.sent.single['7'] as List).map((e) => e['value']);
    expect(values, unorderedEquals(['1.1', '1.2']));
  });
}
