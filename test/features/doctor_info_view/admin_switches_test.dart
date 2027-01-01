import 'package:dartz/dartz.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

class _Info extends Fake implements GetDoctorInfoViewUsecase {}

class _Achievements extends Fake implements GetAchievementsUsecase {}

class _Email extends Fake implements VerifyUserEmailUsecase {}

class _Home extends Fake implements HomeCubit {
  final removed = <String>[];

  @override
  Future<void> removeDoctorInDoctorsActivation(String doctorId) async =>
      removed.add(doctorId);
}

class _Card extends Fake implements ChangeSyndicateCardStatusUsecase {
  Failure? refusal = Failure(500, 'Try again.');

  @override
  Future<Either<Failure, SyndicateCardVerifyModelResponse>> execute(
    ChangeSyndicateCardStatusUsecaseInput input,
  ) async => refusal != null
      ? Left(refusal!)
      : const Right(SyndicateCardVerifyModelResponse());
}

class _Block extends Fake implements BlockUserUsecase {
  final answers = <Completer<Either<Failure, BlockUserModelResponse>>>[];

  @override
  Future<Either<Failure, BlockUserModelResponse>> execute(
    BlockUserUsecaseInput input,
  ) {
    answers.add(Completer());
    return answers.last.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a switch moves only once the server made the change', () async {
    final home = _Home();
    final card = _Card();
    final block = _Block();
    final cubit = DoctorInfoViewCubit(
      _Info(),
      _Achievements(),
      card,
      block,
      _Email(),
      home,
    )..updatedDoctor = const DoctorInfoViewModelResponse(
      data: DoctorModel(id: 5, isSyndicateCardRequired: 'Pending'),
    );
    addTearDown(cubit.close);

    final refused = cubit.changeBlockUserStatus('5');
    expect(cubit.isChanging, isTrue);
    expect(cubit.doctorBlocked, isFalse);
    // A second press while the first is on its way sends nothing.
    await cubit.changeBlockUserStatus('5');
    expect(block.answers, hasLength(1));
    block.answers.single.complete(Left(Failure(403, 'Not allowed.')));
    expect(await refused, 'Not allowed.');
    expect(cubit.doctorBlocked, isFalse);
    expect(cubit.isChanging, isFalse);

    final made = cubit.changeBlockUserStatus('5');
    block.answers.last.complete(const Right(BlockUserModelResponse()));
    expect(await made, isNull);
    expect(cubit.doctorBlocked, isTrue);

    expect(await cubit.changeSyndicateCardStatus('5'), 'Try again.');
    expect(cubit.isSyndicateCardVerified, isFalse);
    expect(home.removed, isEmpty);
    card.refusal = null;
    expect(await cubit.changeSyndicateCardStatus('5'), isNull);
    expect(cubit.isSyndicateCardVerified, isTrue);
    expect(home.removed, ['5']);
    // The other switch keeps what it had.
    expect(cubit.doctorBlocked, isTrue);
  });
}
