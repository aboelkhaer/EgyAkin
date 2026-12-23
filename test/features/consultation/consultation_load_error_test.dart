import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/consultation_details/domain/usecases/lock_or_unlock_consultation_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements ConsultationRepository {
  bool offline = true;

  @override
  Future<Either<Failure, List<GetCurrentDoctorConsultationModelResponse>>>
  getCurrentDoctorConsultation() async =>
      offline ? Left(Failure(500, 'Down')) : const Right([]);

  @override
  Future<Either<Failure, List<GetCurrentDoctorConsultationModelResponse>>>
  getReceivedConsultation() => getCurrentDoctorConsultation();
}

class _Details extends Fake implements ConsultationDetailsRepository {
  int asked = 0;

  @override
  Future<Either<Failure, GetConsultationDetailsModelResponse>>
  getConsultationDetails(String consultationId) async {
    asked++;
    return Left(Failure(500, 'Down'));
  }
}

void main() {
  Future<void> pump(WidgetTester tester, BlocProvider provider, Widget page) {
    const size = Size(390, 844);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          provider,
        ],
        child: ScreenUtilInit(
          designSize: size,
          builder: (_, __) => MaterialApp(home: Scaffold(body: page)),
        ),
      ),
    );
  }

  final retry = find.byKey(const ValueKey('load-error-retry'));

  testWidgets('received list: a failed load is not "no consultations"', (
    tester,
  ) async {
    final repo = _Repo();
    final cubit = ConsultationCubit(
      GetCurrentDoctorConsultationUsecase(repo),
      GetReceivedConsultationUsecase(repo),
    );
    addTearDown(cubit.close);
    await pump(
      tester,
      BlocProvider<ConsultationCubit>.value(value: cubit),
      const ReceivedTab(
        currentDoctorModel: DoctorModel(id: 7),
        homeDataModel: HomeModelResponse(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Down'), findsOneWidget);
    repo.offline = false;
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(retry, findsNothing);
    expect(cubit.receivedError, isNull);
  });

  testWidgets('details that did not load offer another try', (tester) async {
    final repo = _Details();
    final cubit = ConsultationDetailsCubit(
      GetConsultationDetailsUsecase(repo),
      AddConsultationReplyUsecase(repo),
      LockOrUnlockConsultationUsecase(repo),
    );
    addTearDown(cubit.close);
    await pump(
      tester,
      BlocProvider<ConsultationDetailsCubit>.value(value: cubit),
      const ConsultationDetailsScreen(
        consultationId: '5',
        patientName: 'Ahmed Samir',
        isReceivedConsultation: true,
        isOpen: true,
        currentDoctorModel: DoctorModel(id: 7),
        homeDataModel: HomeModelResponse(),
      ),
    );
    await tester.pumpAndSettle();
    expect(retry, findsOneWidget);
    final before = repo.asked;
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(repo.asked, before + 1);
  });
}
