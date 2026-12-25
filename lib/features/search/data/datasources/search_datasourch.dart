import '../../../../exports.dart';

abstract class SearchDataSource {
  Future<GetSearchModelResponse> getSearchHome({
    required String patient,
    required String dose,
    String doctor = '',
  });
}

class SearchDataSourceImpl implements SearchDataSource {
  final ApiServices _apiServices;

  SearchDataSourceImpl(this._apiServices);

  @override
  Future<GetSearchModelResponse> getSearchHome(
      {required String patient,
      required String dose,
      String doctor = ''}) async {
    return await _apiServices.searchHome(
        patient, dose, doctor.isEmpty ? null : doctor, null, null);
  }
}
