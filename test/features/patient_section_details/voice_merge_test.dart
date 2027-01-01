import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/create_new_medicine_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/create_recommendations_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/delete_patient_recommendation_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/get_recommendations_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/search_for_dose_in_medication_section_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/update_patient_recommendation_usecase.dart';
import 'package:egy_akin/features/patient_section_details/presentation/models/repeatable_reading_entry.dart';
import 'package:flutter_test/flutter_test.dart';

class _UnusedRepository implements PatientSectionDetailsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('not used by voice merge');
}

PatientSectionDetailsCubit _cubit() {
  final repo = _UnusedRepository();
  return PatientSectionDetailsCubit(
    GetPatientSectionDetailsUsecase(repo),
    UpdatePatientSectionDetailsUsecase(repo),
    GetRecommendationsUsecase(repo),
    CreateRecommendationsUsecase(repo),
    SearchForDoseInMedicationSectionUsecase(repo),
    DeletePatientRecommendationUsecase(repo),
    UpdatePatientRecommendationUsecase(repo),
    CreateNewMedicineUsecase(repo),
  );
}

Map<String, dynamic> _reading(String ts, String value) => {
  'timestamp': ts,
  'value': value,
};

void main() {
  const creatinineId = 80;
  const noteId = 12;

  late PatientSectionDetailsCubit cubit;

  setUp(() {
    cubit = _cubit();
    cubit.questionModelList = [
      const QuestionModel(
        id: creatinineId,
        question: 'Creatinine',
        type: AppStrings.questionTypeRepeatable,
      ),
      const QuestionModel(id: noteId, question: 'Note', type: 'string'),
    ];
  });

  tearDown(() => cubit.close());

  List<RepeatableReadingEntry> readings() =>
      RepeatableReadingEntry.listFromAnswer(
        cubit.formData[creatinineId.toString()],
      );

  test('two voice results keep both sets of readings', () {
    cubit.applyVoiceAnswers({
      '$creatinineId': [_reading('2026-12-01T08:00:00', '1.2')],
    });
    cubit.applyVoiceAnswers({
      '$creatinineId': [_reading('2026-12-03T08:00:00', '2.4')],
    });

    expect(readings().map((e) => e.value), ['1.2', '2.4']);
    expect(
      RepeatableReadingEntry.listFromAnswer(
        cubit.questionModelList.first.answer,
      ).length,
      2,
    );
  });

  test('the same reading said twice is kept once', () {
    final same = {
      '$creatinineId': [_reading('2026-12-01T08:00:00', '1.2')],
    };
    cubit.applyVoiceAnswers(same);
    cubit.applyVoiceAnswers(same);

    expect(readings().length, 1);
  });

  test('readings already on the question are kept', () {
    cubit.formData['$creatinineId'] = [_reading('2026-11-30T08:00:00', '0.9')];
    cubit.applyVoiceAnswers({
      '$creatinineId': [_reading('2026-12-01T08:00:00', '1.2')],
    });

    expect(readings().map((e) => e.value), ['0.9', '1.2']);
  });

  test('an empty result keeps the old answers', () {
    cubit.applyVoiceAnswers({
      '$creatinineId': [_reading('2026-12-01T08:00:00', '1.2')],
      '$noteId': 'stable',
    });
    cubit.applyVoiceAnswers({'$creatinineId': [], '$noteId': ''});
    cubit.applyVoiceAnswers({});

    expect(readings().map((e) => e.value), ['1.2']);
    expect(cubit.formData['$noteId'], 'stable');
  });

  test('an answer the doctor typed is not replaced, and it says so', () {
    cubit.formData['$noteId'] = 'typed';
    cubit.applyVoiceAnswers({'$noteId': 'spoken'});

    expect(cubit.formData['$noteId'], 'typed');
    expect(cubit.aiKeptOwnAnswers, isTrue);

    cubit.applyVoiceAnswers({'$noteId': 'Typed '});
    expect(cubit.aiKeptOwnAnswers, isFalse);
  });

  test('a later reading may replace what an earlier one filled', () {
    cubit.applyVoiceAnswers({'$noteId': 'first'});
    cubit.applyVoiceAnswers({'$noteId': 'second'});

    expect(cubit.formData['$noteId'], 'second');
  });
}
