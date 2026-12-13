import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/responsive/responsive_design_size.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/marked_patients/data/models/get_marked_patients_model_response.dart';
import 'package:egy_akin/features/marked_patients/domain/usecases/get_marked_patients_usecase.dart';
import 'package:egy_akin/features/marked_patients/presentation/cubit/marked_patients_cubit.dart';
import 'package:egy_akin/features/marked_patients/presentation/pages/marked_patients_screen.dart';
import 'package:flutter_test/flutter_test.dart';

final _widths = ValueVariant<double>({652, 1000, 1440});

class _FakeMarked extends Fake implements GetMarkedPatientsUsecase {
  @override
  Future<Either<Failure, GetMarkedPatientsModelResponse>> execute(
    int page,
  ) async =>
      const Right(
        GetMarkedPatientsModelResponse(
          data: GetMarkedPatientsDataModelResponse(
            currentPage: 1,
            lastPage: 1,
            total: 2,
            data: [
              PatientHomeDataModel(
                id: 1,
                name: 'Ahmed Samir',
                hospital: 'Mansoura University Hospital',
                egfr: 38,
              ),
              PatientHomeDataModel(
                id: 2,
                name: 'Mona Adel',
                hospital: 'Kasr Al Ainy',
                egfr: 71,
              ),
            ],
          ),
        ),
      );
}

class _FailingMarked extends Fake implements GetMarkedPatientsUsecase {
  int calls = 0;

  @override
  Future<Either<Failure, GetMarkedPatientsModelResponse>> execute(
    int page,
  ) async {
    calls++;
    return Left(Failure(500, 'Server error'));
  }
}

Future<void> _pump(WidgetTester tester, MarkedPatientsCubit cubit) async {
  final width = _widths.currentValue ?? 1000;
  tester.view.physicalSize = Size(width, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DesktopShellScope(
      active: true,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          BlocProvider<MarkedPatientsCubit>.value(value: cubit),
        ],
        child: ScreenUtilInit(
          designSize: responsiveDesignSize(Size(width, 1000)),
          builder: (_, __) => const MaterialApp(
            home: MarkedPatientsScreen(
              currentDoctorModel: DoctorModel(id: 7),
              homeDataModel: HomeModelResponse(verified: true),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('desktop marked patients: Try again after an error', (
    tester,
  ) async {
    final usecase = _FailingMarked();
    final cubit = MarkedPatientsCubit(usecase);
    addTearDown(cubit.close);
    await _pump(tester, cubit);

    expect(find.text(AppStrings.back), findsOneWidget);
    expect(usecase.calls, 1);
    await tester.tap(find.byKey(const ValueKey('marked-retry')));
    await tester.pump();
    expect(usecase.calls, 2);
  });

  testWidgets('desktop marked patients use the patients table', (
    tester,
  ) async {
    final width = _widths.currentValue!;
    tester.view.physicalSize = Size(width, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = MarkedPatientsCubit(_FakeMarked());
    addTearDown(cubit.close);

    await tester.pumpWidget(
      DesktopShellScope(
        active: true,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
            BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
            BlocProvider<MarkedPatientsCubit>.value(value: cubit),
          ],
          child: ScreenUtilInit(
            designSize: responsiveDesignSize(Size(width, 1000)),
            builder: (_, __) => const MaterialApp(
              home: MarkedPatientsScreen(
                currentDoctorModel: DoctorModel(id: 7),
                homeDataModel: HomeModelResponse(verified: true),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('Ahmed Samir'), findsWidgets);
    expect(find.textContaining('Mona Adel'), findsWidgets);
    expect(find.byType(PatientCard), findsNothing);
  }, variant: _widths);
}
