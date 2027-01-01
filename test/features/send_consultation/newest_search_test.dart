import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/add_doctors_for_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/get_members_for_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/invite_external_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/remove_member_from_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/presentation/cubit/send_consultation_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _Search extends Fake implements GetConsultationSearchUsecase {
  final answers = <Completer<Either<Failure, GetConsultationSearchModelResponse>>>[];

  @override
  Future<Either<Failure, GetConsultationSearchModelResponse>> execute(
    GetConsultationSearchUsecaseInput input,
  ) {
    answers.add(Completer());
    return answers.last.future;
  }
}

class _Send extends Fake implements SendConsultationUsecase {}

class _Group extends Fake implements SendGroupInvitationUsecase {}

class _Members extends Fake implements GetMembersForConsultationUsecase {}

class _Remove extends Fake implements RemoveMemberFromConsultationUsecase {}

class _Add extends Fake implements AddDoctorsForConsultationUsecase {}

class _External extends Fake implements InviteExternalConsultationUsecase {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a slow answer never replaces that of a newer search', () async {
    final search = _Search();
    final cubit = SendConsultationCubit(
      search,
      _Send(),
      _Group(),
      _Members(),
      _Remove(),
      _Add(),
      _External(),
    )..emitLoadedIfNotForMembers();
    addTearDown(cubit.close);
    List<int?>? shown() => cubit.state.maybeMap(
      loaded: (value) => value.response?.data?.map((d) => d.id).toList(),
      orElse: () => null,
    );
    Either<Failure, GetConsultationSearchModelResponse> found(int id) => Right(
      GetConsultationSearchModelResponse(
        data: [DoctorModelInConsultationModelResponse(id: id)],
      ),
    );

    cubit.searchController.text = 'ah';
    final first = cubit.getConsultationSearch();
    cubit.searchController.text = 'ahmed';
    final second = cubit.getConsultationSearch();
    search.answers[1].complete(found(2));
    await second;
    search.answers[0].complete(found(1));
    await first;
    expect(shown(), [2]);

    // An answer that comes after the box was emptied is left out too.
    final third = cubit.getConsultationSearch();
    cubit.clearInputFields();
    search.answers[2].complete(found(3));
    await third;
    expect(shown(), isNot([3]));
  });
}
