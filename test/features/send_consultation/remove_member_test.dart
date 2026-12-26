import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/send_consultation/presentation/cubit/send_consultation_state.dart';
import 'package:egy_akin/features/send_consultation/data/models/get_members_for_consultation_model_response.dart';
import 'package:egy_akin/features/send_consultation/data/models/remove_member_from_consultation_model_response.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/add_doctors_for_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/get_members_for_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/invite_external_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/remove_member_from_consultation_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

class _Search extends Fake implements GetConsultationSearchUsecase {}

class _Send extends Fake implements SendConsultationUsecase {}

class _Group extends Fake implements SendGroupInvitationUsecase {}

class _Add extends Fake implements AddDoctorsForConsultationUsecase {}

class _External extends Fake implements InviteExternalConsultationUsecase {}

GetMembersForConsultationModelResponse _list(List<int> ids) =>
    GetMembersForConsultationModelResponse(
      value: true,
      data: [
        for (final id in ids) DoctorModelInConsultationModelResponse(id: id),
      ],
    );

class _Members extends Fake implements GetMembersForConsultationUsecase {
  /// The members on the server; null when it does not answer.
  List<int>? ids = [1, 2, 3];
  int reads = 0;

  @override
  Future<Either<Failure, GetMembersForConsultationModelResponse>> execute(
    String consultationId,
  ) async {
    reads++;
    final now = ids;
    return now == null ? Left(Failure(0, 'No internet')) : Right(_list(now));
  }
}

class _Remove extends Fake implements RemoveMemberFromConsultationUsecase {
  final answers =
      <
        String,
        Completer<Either<Failure, RemoveMemberFromConsultationModelResponse>>
      >{};

  @override
  Future<Either<Failure, RemoveMemberFromConsultationModelResponse>> execute(
    RemoveMemberFromConsultationUsecaseInput input,
  ) => (answers[input.doctorId] = Completer()).future;

  void fail(String id) => answers[id]!.complete(Left(Failure(500, 'Refused.')));

  void work(String id) => answers[id]!.complete(
    const Right(RemoveMemberFromConsultationModelResponse()),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Members server;
  late _Remove remove;
  late SendConsultationCubit cubit;

  setUp(() async {
    server = _Members();
    remove = _Remove();
    cubit = SendConsultationCubit(
      _Search(),
      _Send(),
      _Group(),
      server,
      remove,
      _Add(),
      _External(),
    );
    await cubit.getMembersForConsultation('4');
    server.reads = 0;
  });
  tearDown(() => cubit.close());

  List<int?>? shown() => cubit.state.maybeMap(
    loaded: (value) => [
      for (final d in value.membersForConsultation?.data ?? const []) d.id,
    ],
    orElse: () => null,
  );
  String? message() => cubit.state.maybeMap(
    loaded: (value) => value.message,
    orElse: () => null,
  );

  test('a removal that works stays as it was: one request', () async {
    final done = cubit.removeMemberFromConsultation('4', '2');
    expect(shown(), [1, 3]);
    remove.work('2');
    await done;
    expect(shown(), [1, 3]);
    expect(message(), '');
    expect(server.reads, 0);
  });

  test('a removal that fails shows the doctor again and says why', () async {
    final done = cubit.removeMemberFromConsultation('4', '2');
    expect(shown(), [1, 3]);
    remove.fail('2');
    await done;
    expect(shown(), [1, 2, 3]);
    expect(message(), 'Refused.');
  });

  test('offline the doctor is put back at the same place', () async {
    server.ids = null;
    final done = cubit.removeMemberFromConsultation('4', '2');
    remove.fail('2');
    await done;
    expect(shown(), [1, 2, 3]);
    expect(message(), 'Refused.');
  });

  test('a removal whose answer was lost is not called failed', () async {
    server.ids = [1, 3];
    final done = cubit.removeMemberFromConsultation('4', '2');
    remove.fail('2');
    await done;
    expect(shown(), [1, 3]);
    expect(message(), '');
  });

  test('a failed removal does not bring back another one', () async {
    final first = cubit.removeMemberFromConsultation('4', '2');
    final second = cubit.removeMemberFromConsultation('4', '3');
    remove.fail('2');
    await first;
    expect(shown(), [1, 2]);
    remove.work('3');
    await second;
    expect(shown(), [1, 2]);
  });
}
