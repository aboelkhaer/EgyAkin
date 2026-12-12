import 'package:dartz/dartz.dart';
import '../../../../exports.dart';

class DoctorProfileViewRepositoryImpl extends DoctorProfileViewRepository {
  final DoctorProfileViewDataSource doctorProfileViewDataSource;
  final NetworkInfo networkInfo;

  DoctorProfileViewRepositoryImpl(
      this.doctorProfileViewDataSource, this.networkInfo);

  @override
  Future<Either<Failure, UpdateDoctorProfileModelResponse>> updateDoctorProfile({
    required Map<String, dynamic> body,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        await Future.delayed(const Duration(
            milliseconds: AppStrings.delayForAPIRequestInMilliseconds));
        final response = await doctorProfileViewDataSource.updateDoctorProfile(
          body: body,
        );
        return Right(response);
      } catch (error) {
        debugPrint(error.toString());
        return Left(ErrorHandler.handle(error).failure);
      }
    }
    return Left(DataSource.noInternetConnection.getFailure());
  }
}
