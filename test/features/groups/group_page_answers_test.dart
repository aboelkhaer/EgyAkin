import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/group_details_in_community/presentation/cubit/group_details_in_community_cubit.dart';
import 'package:egy_akin/features/group_details_in_community/presentation/cubit/group_details_in_community_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _Details extends Fake implements GetGroupDetailsInCommunityUsecase {
  final hold = <String, Completer<void>>{};

  @override
  Future<Either<Failure, GetGroupDetailsInCommunityModelResponse>> execute(
    GetGroupDetailsInCommunityUsecaseInput input,
  ) async {
    await hold[input.groupId]?.future;
    final id = int.parse(input.groupId);
    return Right(
      GetGroupDetailsInCommunityModelResponse(
        data: GetGroupDetailsInCommunityDataModelResponse(
          group: GroupModel(
            id: id,
            privacy: 'public',
            memberCount: 4,
            userStatus: id == 5 ? 'joined' : null,
          ),
        ),
      ),
    );
  }
}

class _Leave extends Fake implements LeaveGroupInCommunityUsecase {
  @override
  Future<Either<Failure, LeaveGroupModelResponse>> execute(
    String input,
  ) async => Left(Failure(403, 'Not now'));
}

class _Join extends Fake implements JoinGroupInCommunityUsecase {
  @override
  Future<Either<Failure, JoinGroupModelResponse>> execute(String input) async =>
      Left(Failure(403, 'Not now'));
}

class _F3 extends Fake implements AddLikeOnPostUsecase {}

class _F4 extends Fake implements SaveOrUnsavePostUsecase {}

class _F5 extends Fake implements DeleteGroupInCommunityUsecase {}

class _F6 extends Fake implements AcceptOrDeclineMemberInGroupUsecase {}

void main() {
  late _Details details;
  late GroupDetailsInCommunityCubit cubit;
  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 20));
  GroupModel? group() => cubit.state.maybeMap(
    loaded: (s) => s.groupDetails.data?.group,
    orElse: () => null,
  );

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    details = _Details();
    cubit = GroupDetailsInCommunityCubit(
      details,
      _Leave(),
      _Join(),
      _F3(),
      _F4(),
      _F5(),
      _F6(),
    );
  });
  tearDown(() => cubit.close());

  test('a late answer of the group opened before is dropped', () async {
    details.hold['5'] = Completer<void>();
    cubit.getGroupDetails('5');
    await cubit.getGroupDetails('6');
    details.hold['5']!.complete();
    await settle();
    expect(group()!.id, 6);
    expect(cubit.openGroupId, '6');
  });

  test('a refused leave and a refused join are taken back', () async {
    await cubit.getGroupDetails('5');
    cubit.leaveGroup('5');
    await settle();
    expect((group()!.userStatus, group()!.memberCount), ('joined', 4));

    await cubit.getGroupDetails('6');
    await cubit.joinGroup('6');
    await settle();
    expect((group()!.userStatus, group()!.memberCount), (null, 4));
  });
}
