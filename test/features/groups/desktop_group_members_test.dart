import 'package:dartz/dartz.dart' show Either, Right;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/group_members/presentation/pages/group_members_screen.dart';
import 'package:egy_akin/features/group_members/presentation/widgets/desktop/desktop_group_members.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

DoctorModel _doctor(int id, String name) => DoctorModel(
  id: id,
  firstName: name,
  lastName: 'Test',
  isSyndicateCardRequired: 'Verified',
);

class _Members extends Fake implements GetGroupMembersUsecase {
  final pages = <int>[];

  @override
  Future<Either<Failure, GetGroupMembersModelResponse>> execute(
    GetGroupMembersUsecaseInput input,
  ) async {
    pages.add(input.pageNumber);
    return Right(
      GetGroupMembersModelResponse(
        data: GetGroupMembersDataModelResponse(
          members: MembersDataModelResponse(
            data: input.pageNumber == 1
                ? [_doctor(7, 'Owner'), _doctor(8, 'Sara')]
                : [_doctor(9, 'Hoda')],
            currentPage: input.pageNumber,
            lastPage: 2,
            total: 3,
          ),
          pendingInvitations: [_doctor(10, 'Youssef')],
        ),
      ),
    );
  }
}

class _Likes extends Fake implements GetPostLikesUsecase {}

class _Remove extends Fake implements RemoveMemberFromGroupUsecase {}

class _Respond extends Fake implements AcceptOrDeclineMemberInGroupUsecase {}

void main() {
  Future<_Members> pump(WidgetTester tester, {required int me}) async {
    final members = _Members();
    final cubit = GroupMembersCubit(members, _Likes(), _Remove(), _Respond());
    addTearDown(cubit.close);
    await pumpDesktop(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDesktopGroupMembers(
              context: context,
              builder: (_) => BlocProvider<GroupMembersCubit>.value(
                value: cubit,
                child: GroupMembersScreen(
                  groupId: '3',
                  postId: '',
                  ownerId: '7',
                  currentDoctorModel: DoctorModel(id: me),
                  homeDataModel: const HomeModelResponse(role: 'User'),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return members;
  }

  testWidgets('the owner sees pending doctors, roles and Remove', (
    tester,
  ) async {
    final members = await pump(tester, me: 7);
    expect(find.byKey(const ValueKey('accept-10')), findsOneWidget);
    expect(find.byKey(const ValueKey('remove-8')), findsOneWidget);
    expect(find.byKey(const ValueKey('remove-7')), findsNothing);
    expect(find.textContaining('3 ${AppStrings.members}'), findsOneWidget);

    // A short first page doesn't scroll, so See more loads the next one.
    await tester.tap(find.byKey(const ValueKey('members-more')));
    await tester.pumpAndSettle();
    expect(members.pages, [1, 2]);
    expect(find.textContaining('Hoda'), findsOneWidget);
    expect(find.byKey(const ValueKey('members-more')), findsNothing);

    // Remove asks first.
    await tester.tap(find.byKey(const ValueKey('remove-8')));
    await tester.pumpAndSettle();
    expect(find.textContaining(AppStrings.removeMemberConfirm), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('a member sees no Remove button', (tester) async {
    await pump(tester, me: 8);
    expect(find.byKey(const ValueKey('remove-7')), findsNothing);
    expect(find.byKey(const ValueKey('remove-8')), findsNothing);
  }, variant: desktopWidths);
}
