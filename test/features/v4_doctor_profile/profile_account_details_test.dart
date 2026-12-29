import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_api.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/doctor_profile_links.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/doctor_profile_route.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/pages/doctor_profile_page.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:flutter_test/flutter_test.dart';

import 'profile_harness.dart';

class _Info extends Fake implements GetDoctorInfoViewUsecase {
  @override
  Future<Either<Failure, DoctorInfoViewModelResponse>> execute(
    String doctorId,
  ) async => const Right(
    DoctorInfoViewModelResponse(
      patientCount: '128',
      scoreValue: '92',
      postsCount: '14',
      data: DoctorModel(
        id: 71,
        firstName: 'Mona',
        lastName: 'Fathy',
        specialty: 'Nephrology',
        workingplace: 'Mansoura University Hospital',
        job: 'Consultant',
        highestdegree: 'MD',
        email: 'mona@example.com',
        phone: '01000000000',
        age: '34',
        registrationNumber: '123456',
        isSyndicateCardRequired: 'Verified',
      ),
    ),
  );
}

class _Achievements extends Fake implements GetAchievementsUsecase {
  @override
  Future<Either<Failure, List<GetAchievementsModelResponse>>> execute(
    String doctorId,
  ) async => const Right([]);
}

class _Syndicate extends Fake implements ChangeSyndicateCardStatusUsecase {}

class _Block extends Fake implements BlockUserUsecase {}

class _Verify extends Fake implements VerifyUserEmailUsecase {}

class _Home extends Fake implements HomeCubit {}

DoctorInfoViewCubit _details() => DoctorInfoViewCubit(
  _Info(),
  _Achievements(),
  _Syndicate(),
  _Block(),
  _Verify(),
  _Home(),
);

const _me = DoctorModel(id: 7);
const _home = HomeModelResponse(verified: true);

void main() {
  late FakeDoctorProfileApi api;

  setUp(() {
    api = FakeDoctorProfileApi();
    PermissionHelper.setGrantedForTest(AppPermissions.values.toSet());
  });
  tearDown(() => PermissionHelper.setGrantedForTest(const {}));

  Widget page({bool toCardReview = false}) => DoctorProfilePage(
    api: api,
    links: const DoctorProfileLinks(doctor: _me, homeData: _home),
    doctorId: '71',
    accountDetails: _details,
    toCardReview: toCardReview,
    olderScreen: (_) => const Text('older'),
  );

  for (final size in const [Size(360, 760), Size(1200, 900)]) {
    testWidgets('the details and admin tools share the page at $size', (
      tester,
    ) async {
      await pumpProfile(tester, page(), size: size);
      expect(byKey('profile-header'), findsOneWidget);
      expect(byKey('profile-information'), findsOneWidget);
      expect(byKey('profile-admin'), findsOneWidget);
      expect(find.text('mona@example.com'), findsOneWidget);
      expect(find.byType(Switch), findsNWidgets(3));

      await tapKey(tester, 'profile-more');
      await tester.tap(byKey('profile-menu-details'));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(byKey('profile-details')).dy,
        lessThan(size.height / 2),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the card review scrolls to the syndicate card', (tester) async {
    await pumpProfile(tester, page(toCardReview: true));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    final tools = tester.getRect(byKey('profile-admin'));
    expect(tools.top, lessThan(844));
  });

  testWidgets('the card review still opens when the profile fails', (
    tester,
  ) async {
    api.readError = httpError(404);
    await pumpProfile(tester, page(toCardReview: true));
    expect(find.text('older'), findsOneWidget);
  });

  test('only administrators get the details', () async {
    PatientApiSwitch.apply(4);
    sl.registerSingleton<DoctorProfileApi>(api);
    sl.registerFactory<DoctorInfoViewCubit>(_details);
    addTearDown(() async {
      PatientApiSwitch.apply(3);
      await sl.reset();
    });
    DoctorProfilePage route(String id) =>
        professionalProfileFor(
              AppRoutesArgs.doctorInfoViewRouteArgs(
                doctorId: id,
                currentDoctorModel: _me,
                accountVerification: true,
                isSyndicateCardRequired: 'Verified',
                currentDoctorRole: 'User',
                currentDoctorPoints: 0,
                homeDataModel: _home,
                initialIndex: 0,
                isNavigateToTheButtonOfInformationTab: true,
              ),
              olderScreen: (_) => const SizedBox(),
            )!
            as DoctorProfilePage;

    expect(route('71').accountDetails, isNotNull);
    expect(route('71').toCardReview, isTrue);
    expect(route('7').accountDetails, isNull);
    PermissionHelper.setGrantedForTest(const {});
    expect(route('71').accountDetails, isNull);
    expect(route('71').toCardReview, isFalse);
  });
}
