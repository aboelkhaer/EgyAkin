import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

class _History extends Fake implements GetPatientHistoryForAddPatientUsecase {}

class _Add extends Fake implements AddPatientForFirstTimetUsecase {
  final sent = <Map<String, dynamic>>[];

  @override
  Future<Either<Failure, AddPatientForFirstTimeModelResponse>> execute(
    Map<String, dynamic> map,
  ) async {
    sent.add({...map});
    return Left(Failure(500, 'Down'));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Add add;
  late AddPatientCubit cubit;

  setUp(() {
    add = _Add();
    cubit = AddPatientCubit(_History(), add)
      ..questionModelList = const [
        QuestionModel(id: 1, question: 'Name', type: 'string', mandatory: true),
        QuestionModel(id: 7, question: 'Age', type: 'string', mandatory: false),
        QuestionModel(
          id: 8,
          question: 'Diseases',
          type: 'multiple',
          mandatory: true,
        ),
      ];
  });
  tearDown(() => cubit.close());

  Map<String, dynamic> form({required String age, Object? diseases}) => {
    '1': 'Mona Adel',
    '7': age,
    '8': {
      'answers': diseases ?? ['DM'],
      'other_field': '',
    },
  };

  test('an age typed in Arabic digits is sent as 45', () async {
    cubit.formData = form(age: '٤٥');
    await cubit.addPatientForFirstTime();
    expect(add.sent.single['7'], '45');
  });

  test('a wrong age stops the save, also where age is optional', () async {
    cubit.formData = form(age: '450');
    await cubit.addPatientForFirstTime();
    expect(add.sent, isEmpty);
    expect(cubit.firstInvalidQuestionId, '7');
  });

  test('"Others" from voice, as one text, still asks for its text', () async {
    cubit.formData = form(age: '45', diseases: 'DM, Others');
    await cubit.addPatientForFirstTime();
    expect(add.sent, isEmpty);
    expect(cubit.firstInvalidQuestionId, '8');
  });
}
