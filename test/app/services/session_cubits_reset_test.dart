import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/marked_patients/data/models/get_marked_patients_model_response.dart';
import 'package:egy_akin/features/marked_patients/domain/usecases/get_marked_patients_usecase.dart';
import 'package:egy_akin/features/marked_patients/presentation/cubit/marked_patients_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

class _Marked extends Fake implements GetMarkedPatientsUsecase {
  Completer<void>? gate;

  @override
  Future<Either<Failure, GetMarkedPatientsModelResponse>> execute(
    int input,
  ) async {
    await gate?.future;
    return const Right(GetMarkedPatientsModelResponse());
  }
}

class _Mine extends Fake implements GetCurrentDoctorConsultationUsecase {}

class _Received extends Fake implements GetReceivedConsultationUsecase {}

void main() {
  tearDown(sl.reset);

  test('the next doctor does not get the marked patients list', () async {
    final usecase = _Marked();
    sl
      ..registerSingleton<GetMarkedPatientsUsecase>(usecase)
      ..registerLazySingleton(() => MarkedPatientsCubit(sl()));
    final old = resolveMarkedPatientsCubit();
    await old.getMarkedPatients();
    expect(old.hasLoadedList, isTrue);

    resetCommunitySessionCubits();

    expect(old.isClosed, isTrue);
    final next = resolveMarkedPatientsCubit();
    expect(next, isNot(same(old)));
    expect(next.hasLoadedList, isFalse);
  });

  test('an answer after the sign-out is dropped, not an error', () async {
    final usecase = _Marked()..gate = Completer<void>();
    sl
      ..registerSingleton<GetMarkedPatientsUsecase>(usecase)
      ..registerLazySingleton(() => MarkedPatientsCubit(sl()));
    final old = resolveMarkedPatientsCubit();
    final loading = old.getMarkedPatients();
    resetCommunitySessionCubits();
    usecase.gate!.complete();
    await loading;
    expect(old.hasLoadedList, isFalse);
  });

  test('consultations are renewed too', () {
    sl
      ..registerSingleton<GetCurrentDoctorConsultationUsecase>(_Mine())
      ..registerSingleton<GetReceivedConsultationUsecase>(_Received())
      ..registerLazySingleton(() => ConsultationCubit(sl(), sl()));
    final old = resolveConsultationCubit();
    resetCommunitySessionCubits();
    expect(old.isClosed, isTrue);
    expect(resolveConsultationCubit(), isNot(same(old)));
    for (final registered in [
      sl.isRegistered<SavedPostsCubit>(),
      sl.isRegistered<ShowSingleFeedCubit>(),
    ]) {
      expect(registered, isTrue);
    }
  });
}
