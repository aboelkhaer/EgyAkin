import 'package:dartz/dartz.dart' show Either, Right;
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/add_doctors_for_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/get_members_for_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/invite_external_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/remove_member_from_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/presentation/widgets/desktop/desktop_doctor_picker.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

const _doctors = [
  DoctorModelInConsultationModelResponse(
    id: 1,
    firstName: 'Ahmed',
    lastName: 'Fouad',
    specialty: 'Internal Medicine',
    email: 'a.fouad@example.com',
    isSyndicateCardRequired: 'Verified',
  ),
  DoctorModelInConsultationModelResponse(
    id: 2,
    firstName: 'Ahmed',
    lastName: 'Samir',
  ),
];

class _Search extends Fake implements GetConsultationSearchUsecase {
  String? groupId;
  List<DoctorModelInConsultationModelResponse> result = _doctors;

  @override
  Future<Either<Failure, GetConsultationSearchModelResponse>> execute(
    GetConsultationSearchUsecaseInput input,
  ) async {
    groupId = input.groupId;
    return Right(
      GetConsultationSearchModelResponse(value: true, data: result),
    );
  }
}

class _Send extends Fake implements SendConsultationUsecase {}

class _Group extends Fake implements SendGroupInvitationUsecase {}

class _Members extends Fake implements GetMembersForConsultationUsecase {}

class _Remove extends Fake implements RemoveMemberFromConsultationUsecase {}

class _Add extends Fake implements AddDoctorsForConsultationUsecase {}

class _External extends Fake implements InviteExternalConsultationUsecase {}

void main() {
  late _Search search;

  Future<SendConsultationCubit> pump(
    WidgetTester tester, {
    required bool consultation,
  }) async {
    search = _Search();
    final cubit = SendConsultationCubit(
      search,
      _Send(),
      _Group(),
      _Members(),
      _Remove(),
      _Add(),
      _External(),
    );
    addTearDown(cubit.close);
    await pumpDesktop(
      tester,
      SendConsultationScreen(
        homeDataModel: const HomeModelResponse(verified: true, scoreValue: '5'),
        currentDoctorModel: const DoctorModel(id: 7),
        patientId: '9',
        isSendConsultation: consultation,
        groupId: '3',
        isForAddNewDoctors: false,
        consultationId: '',
        ownerOfConsultationId: '',
      ),
      providers: [BlocProvider<SendConsultationCubit>.value(value: cubit)],
    );
    return cubit;
  }

  Future<void> searchFor(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const ValueKey('picker-field')), text);
    await tester.tap(find.byKey(const ValueKey('picker-search')));
    await tester.pumpAndSettle();
  }

  testWidgets('group invite: pick a doctor, see the chip, confirm', (
    tester,
  ) async {
    final cubit = await pump(tester, consultation: false);
    await searchFor(tester, 'ahmed');
    expect(search.groupId, '3');
    expect(find.text('Internal Medicine · a.fouad@example.com'), findsOneWidget);

    AppButton submit() => tester.widget<AppButton>(
      find.byKey(const ValueKey('picker-submit')),
    );
    expect(submit().onPressed, isNull);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(cubit.doctorsChecked.single.id, 1);
    expect(find.byKey(const ValueKey('chip-1')), findsOneWidget);
    expect(submit().onPressed, isNotNull);

    await tester.tap(find.byKey(const ValueKey('picker-submit')));
    await tester.pumpAndSettle();
    expect(find.byType(DesktopSendConfirmDialog), findsOneWidget);
    // Group invites have no note.
    expect(find.byKey(const ValueKey('send-note')), findsNothing);
  }, variant: desktopWidths);

  testWidgets('consultation: a doctor already asked can not be ticked, and the '
      'question is needed', (tester) async {
    final cubit = await pump(tester, consultation: true);
    search.result = [
      _doctors.first,
      _doctors.last.copyWith(openConsultationId: 31, askedAt: '2026-12-20'),
    ];
    await searchFor(tester, 'ahmed');
    expect(find.textContaining('Asked on'), findsOneWidget);
    expect(find.byKey(const ValueKey('row-action-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('row-action-1')), findsNothing);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(cubit.doctorsChecked.single.id, 1);
    await tester.tap(find.byKey(const ValueKey('picker-submit')));
    await tester.pumpAndSettle();
    AppButton send() =>
        tester.widget<AppButton>(find.byKey(const ValueKey('send-confirm')));
    expect(send().onPressed, isNull, reason: 'no question yet');
    await tester.enterText(find.byKey(const ValueKey('send-note')), 'Dialyse?');
    await tester.pump();
    expect(send().onPressed, isNotNull);
  }, variant: desktopWidths);

  testWidgets('consultation: an unknown email joins the invite list', (
    tester,
  ) async {
    final cubit = await pump(tester, consultation: true);
    search.result = const [];
    await searchFor(tester, 'new.doctor@example.com');
    expect(search.groupId, isNull);

    await tester.tap(find.text(AppStrings.addEmailToInviteList));
    await tester.pumpAndSettle();
    expect(cubit.pendingExternalInvites.single.email, 'new.doctor@example.com');

    await tester.tap(find.byKey(const ValueKey('picker-submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('send-note')), 'Please');
    expect(cubit.consultMessage, 'Please');
    await tester.pump(const Duration(seconds: 10));
  }, variant: desktopWidths);
}
