import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/marked_patients/data/models/get_marked_patients_model_response.dart';
import 'package:egy_akin/features/marked_patients/domain/usecases/get_marked_patients_usecase.dart';
import 'package:egy_akin/features/marked_patients/presentation/cubit/marked_patients_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

class _Profile extends Fake implements GetProfilePatientsUsecase {
  @override
  Future<Either<Failure, GetProfilePatientsModelResponse>> execute(
    GetProfilePatientsUsecaseInput input,
  ) async => const Right(
    GetProfilePatientsModelResponse(
      data: GetProfilePatientsDataModelResponse(
        currentPage: 1,
        lastPage: 1,
        total: 1,
        data: [PatientHomeDataModel(id: 1, name: 'Ahmed Samir', egfr: 38)],
      ),
    ),
  );
}

class _Marked extends Fake implements GetMarkedPatientsUsecase {
  @override
  Future<Either<Failure, GetMarkedPatientsModelResponse>> execute(
    int page,
  ) async => const Right(
    GetMarkedPatientsModelResponse(
      data: GetMarkedPatientsDataModelResponse(
        currentPage: 1,
        lastPage: 1,
        total: 1,
        data: [PatientHomeDataModel(id: 2, name: 'Mona Adel', egfr: 71)],
      ),
    ),
  );
}

class _MarkedFailsOnce extends _Marked {
  bool _asked = false;

  @override
  Future<Either<Failure, GetMarkedPatientsModelResponse>> execute(int page) {
    if (_asked) return super.execute(page);
    _asked = true;
    return Future.value(Left(Failure(500, 'No connection')));
  }
}

class _Home extends Fake implements HomeCubit {
  @override
  final HomeState state = const HomeState.initial();
  @override
  Stream<HomeState> get stream => const Stream.empty();
  @override
  final HomeModelResponse homeDataModel = const HomeModelResponse();
  @override
  final String? doctorPatientCount = null;
}

Future<void> _pump(
  WidgetTester tester, {
  required String doctorId,
  bool darkRtl = false,
}) async {
  final profile = ProfilePatientsCubit(_Profile());
  final marked = MarkedPatientsCubit(_Marked());
  addTearDown(profile.close);
  addTearDown(marked.close);
  await pumpDesktop(
    tester,
    ProfilePatientsScreen(
      doctorId: doctorId,
      currentDoctorModel: const DoctorModel(id: 7),
      accountVerification: true,
      isSyndicateCardRequired: 'Required',
      doctorFirstName: 'sara',
      currentDoctorRole: 'doctor',
      currentDoctorPoints: 0,
      homeDataModel: const HomeModelResponse(
        verified: true,
        markedPatientsCount: '1',
      ),
    ),
    providers: [
      BlocProvider<ProfilePatientsCubit>.value(value: profile),
      BlocProvider<MarkedPatientsCubit>.value(value: marked),
    ],
    dark: darkRtl,
    rtl: darkRtl,
  );
}

void main() {
  testWidgets("another doctor's patients: table only, no tabs or search", (
    tester,
  ) async {
    await _pump(tester, doctorId: '9');
    expect(find.text('Patients of Dr. Sara'), findsWidgets);
    expect(find.textContaining('Ahmed Samir'), findsWidgets);
    expect(find.byType(AppSegmentedTabs), findsNothing);
    expect(find.text(AppStrings.searchPatients), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('own patients: My and Marked tabs switch the table', (
    tester,
  ) async {
    await _pump(tester, doctorId: '7');
    expect(find.textContaining('Ahmed Samir'), findsWidgets);
    expect(find.byType(AppSegmentedTabs), findsOneWidget);

    await tester.tap(find.textContaining(AppStrings.marked).first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Mona Adel'), findsWidgets);
    expect(find.textContaining('Ahmed Samir'), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('dark RTL: own patients build', (tester) async {
    await _pump(tester, doctorId: '7', darkRtl: true);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('phone: a list that was not read says so and loads again', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final usecase = _MarkedFailsOnce();
    final marked = MarkedPatientsCubit(usecase);
    final profile = ProfilePatientsCubit(_Profile());
    final home = _Home();
    addTearDown(marked.close);
    addTearDown(profile.close);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MultiBlocProvider(
          providers: [
            BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
            BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
            BlocProvider<HomeCubit>.value(value: home),
            BlocProvider<ProfilePatientsCubit>.value(value: profile),
            BlocProvider<MarkedPatientsCubit>.value(value: marked),
          ],
          child: const MaterialApp(
            home: ProfilePatientsScreen(
              doctorId: '7',
              currentDoctorModel: DoctorModel(id: 7),
              accountVerification: true,
              isSyndicateCardRequired: 'Verified',
              doctorFirstName: 'sara',
              currentDoctorRole: 'doctor',
              currentDoctorPoints: 0,
              homeDataModel: HomeModelResponse(verified: true),
              initialShowMarked: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('load-error-view')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('load-error-retry')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Mona Adel'), findsWidgets);
    expect(find.byKey(const ValueKey('load-error-view')), findsNothing);
  });
}
