import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/send_consultation/data/models/invite_external_model_response.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/add_doctors_for_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/get_members_for_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/invite_external_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/remove_member_from_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/presentation/cubit/send_consultation_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _Search extends Fake implements GetConsultationSearchUsecase {
  @override
  Future<Either<Failure, GetConsultationSearchModelResponse>> execute(
    GetConsultationSearchUsecaseInput input,
  ) async => const Right(GetConsultationSearchModelResponse(data: []));
}

class _Send extends Fake implements SendConsultationUsecase {
  @override
  Future<Either<Failure, SendConsultationModelResponse>> execute(
    SendConsultationUsecaseInput input,
  ) async => const Right(
    SendConsultationModelResponse(message: 'Sent', consultationId: 4),
  );
}

class _Group extends Fake implements SendGroupInvitationUsecase {}

class _Members extends Fake implements GetMembersForConsultationUsecase {}

class _Remove extends Fake implements RemoveMemberFromConsultationUsecase {}

class _Add extends Fake implements AddDoctorsForConsultationUsecase {}

class _External extends Fake implements InviteExternalConsultationUsecase {
  final refused = {'b@example.com'};

  @override
  Future<Either<Failure, InviteExternalModelResponse>> execute(
    InviteExternalConsultationUsecaseInput input,
  ) async => refused.contains(input.email)
      ? Left(Failure(500, 'Mail is down.'))
      : const Right(InviteExternalModelResponse());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('an e-mail invite that failed is named, not called sent', () async {
    final external = _External();
    final cubit = SendConsultationCubit(
      _Search(),
      _Send(),
      _Group(),
      _Members(),
      _Remove(),
      _Add(),
      external,
    );
    addTearDown(cubit.close);
    String? message() => cubit.state.maybeMap(
      loaded: (value) => value.message,
      orElse: () => null,
    );

    Future<void> send() async {
      cubit
        ..queuePendingExternalInvite(email: 'a@example.com')
        ..queuePendingExternalInvite(email: 'b@example.com');
      await cubit.sendConsultation('9');
    }

    cubit.emit(
      const SendConsultationState.loaded(
        false,
        false,
        '',
        GetConsultationSearchModelResponse(data: []),
        0,
        false,
        false,
        null,
        false,
        false,
      ),
    );
    await send();
    expect(message(), contains('b@example.com'));
    expect(message(), isNot(contains('a@example.com')));
    expect(message(), contains('Mail is down.'));

    external.refused.clear();
    await send();
    expect(message(), 'Sent');
  });
}
