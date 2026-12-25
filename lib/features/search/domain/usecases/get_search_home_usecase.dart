import 'package:dartz/dartz.dart';
import '../../../../exports.dart';

class GetSearchHomeUsecase
    implements BaseUseCase<GetSearchHomeUsecaseInput, GetSearchModelResponse> {
  final SearchRepository repository;

  GetSearchHomeUsecase(this.repository);

  @override
  Future<Either<Failure, GetSearchModelResponse>> execute(
      GetSearchHomeUsecaseInput input) async {
    return await repository.getSearchHome(
        patient: input.patient, dose: input.dose, doctor: input.doctor);
  }
}

class GetSearchHomeUsecaseInput {
  final String patient;
  final String dose;

  /// A colleague's name; empty leaves doctors out.
  final String doctor;

  GetSearchHomeUsecaseInput({
    required this.patient,
    required this.dose,
    this.doctor = '',
  });
}
