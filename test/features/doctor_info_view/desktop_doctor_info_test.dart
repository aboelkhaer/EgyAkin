import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/responsive/responsive_design_size.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

final _widths = ValueVariant<double>({652, 1000, 1440});

class _FakeInfo extends Fake implements GetDoctorInfoViewUsecase {
  _FakeInfo(this.patientCount);

  final String? patientCount;

  @override
  Future<Either<Failure, DoctorInfoViewModelResponse>> execute(
    String doctorId,
  ) async =>
      Right(
        DoctorInfoViewModelResponse(
          patientCount: patientCount,
          scoreValue: '92',
          postsCount: '14',
          savedPostsCount: '3',
          data: const DoctorModel(
            id: 42,
            firstName: 'Sara',
            lastName: 'Elhosary',
            specialty: 'nephrology',
            workingplace: 'Kasr Al Ainy',
            job: 'Consultant',
            highestdegree: 'MD',
            isSyndicateCardRequired: 'Verified',
          ),
        ),
      );
}

class _FakeAchievements extends Fake implements GetAchievementsUsecase {
  @override
  Future<Either<Failure, List<GetAchievementsModelResponse>>> execute(
    String doctorId,
  ) async =>
      const Right([]);
}

class _FakeSyndicate extends Fake implements ChangeSyndicateCardStatusUsecase {}

class _FakeBlock extends Fake implements BlockUserUsecase {}

class _FakeVerify extends Fake implements VerifyUserEmailUsecase {}

class _FakeHome extends Fake implements HomeCubit {}

Future<void> _pump(
  WidgetTester tester, {
  required String doctorId,
  String? patientCount = '128',
}) async {
  tester.view.physicalSize = Size(_widths.currentValue!, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final cubit = DoctorInfoViewCubit(
    _FakeInfo(patientCount),
    _FakeAchievements(),
    _FakeSyndicate(),
    _FakeBlock(),
    _FakeVerify(),
    _FakeHome(),
  );
  addTearDown(cubit.close);
  await tester.pumpWidget(
    DesktopShellScope(
      active: true,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          BlocProvider<DoctorInfoViewCubit>.value(value: cubit),
        ],
        child: ScreenUtilInit(
          designSize: responsiveDesignSize(Size(_widths.currentValue!, 1000)),
          builder: (_, __) => MaterialApp(
            home: DoctorInfoViewScreen(
              doctorId: doctorId,
              currentDoctorModel: const DoctorModel(id: 7),
              isSyndicateCardRequired: 'Verified',
              accountVerification: true,
              currentDoctorRole: 'User',
              currentDoctorPoints: 0,
              homeDataModel: const HomeModelResponse(verified: true),
              initialIndex: 0,
              isNavigateToTheButtonOfInformationTab: false,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('another doctor: header, metrics, Message, tabs', (tester) async {
    await _pump(tester, doctorId: '42');

    expect(find.textContaining('Sara'), findsWidgets);
    expect(find.text('Nephrology · Kasr Al Ainy'), findsOneWidget);
    expect(find.text('Consultant'), findsWidgets);
    expect(find.byKey(const ValueKey('doctor-message')), findsOneWidget);
    expect(find.byKey(const ValueKey('doctor-report')), findsOneWidget);
    expect(find.byKey(const ValueKey('doctor-edit')), findsNothing);
    // Patients, score and posts; what someone saved is theirs alone.
    expect(find.byKey(const ValueKey('doctor-metric-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('doctor-metric-3')), findsNothing);
    expect(find.text('128'), findsOneWidget);
    expect(find.text(AppStrings.information), findsOneWidget);
    expect(find.text(AppStrings.achievements), findsOneWidget);
  }, variant: _widths);

  // API v4 answers null for a doctor who keeps their research numbers private.
  testWidgets('no patients tile when the server gives no count', (
    tester,
  ) async {
    await _pump(tester, doctorId: '42', patientCount: null);
    expect(find.text(AppStrings.patients), findsNothing);
    expect(find.text('92'), findsOneWidget);
    expect(find.byKey(const ValueKey('doctor-metric-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('doctor-metric-2')), findsNothing);
  }, variant: _widths);

  testWidgets('own profile shows Edit instead of Message', (tester) async {
    await _pump(tester, doctorId: '7');
    expect(find.byKey(const ValueKey('doctor-edit')), findsOneWidget);
    expect(find.byKey(const ValueKey('doctor-message')), findsNothing);
    expect(find.byKey(const ValueKey('doctor-report')), findsNothing);
  }, variant: ValueVariant<double>({1440}));
}
