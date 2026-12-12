import '../../../../exports.dart';

abstract class DoctorProfileViewDataSource {
  Future<UpdateDoctorProfileModelResponse> updateDoctorProfile({
    required Map<String, dynamic> body,
  });
}

class DoctorProfileViewDataSourceImpl implements DoctorProfileViewDataSource {
  final ApiServices _apiServices;

  DoctorProfileViewDataSourceImpl(this._apiServices);

  @override
  Future<UpdateDoctorProfileModelResponse> updateDoctorProfile({
    required Map<String, dynamic> body,
  }) async {
    return await _apiServices.updateProfile(body);
  }
}
