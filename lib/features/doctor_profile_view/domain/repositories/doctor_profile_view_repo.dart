import '../../../../exports.dart';
import 'package:dartz/dartz.dart';

abstract class DoctorProfileViewRepository {
  Future<Either<Failure, UpdateDoctorProfileModelResponse>>
      updateDoctorProfile({
    required Map<String, dynamic> body,
  });
}
