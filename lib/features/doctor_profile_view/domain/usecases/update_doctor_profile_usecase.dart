import 'package:dartz/dartz.dart';
import '../../../../exports.dart';

class UpdateDoctorProfileUsecase
    implements
        BaseUseCase<UpdateDoctorProfileUsecaseInput,
            UpdateDoctorProfileModelResponse> {
  final DoctorProfileViewRepository repository;

  UpdateDoctorProfileUsecase(this.repository);

  @override
  Future<Either<Failure, UpdateDoctorProfileModelResponse>> execute(
      UpdateDoctorProfileUsecaseInput input) async {
    return await repository.updateDoctorProfile(body: input.body);
  }
}

class UpdateDoctorProfileUsecaseInput {
  final Map<String, dynamic> body;

  UpdateDoctorProfileUsecaseInput({required this.body});
}
