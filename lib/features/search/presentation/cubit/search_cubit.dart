import '../../../../exports.dart';

class SearchCubit extends SafeCubit<SearchState> {
  SearchCubit(this._getSearchHomeUsecase) : super(const SearchState.initial());
  final GetSearchHomeUsecase _getSearchHomeUsecase;
  static SearchCubit get(context) => BlocProvider.of(context);

  TextEditingController searchController = TextEditingController();
  ScrollController? searchScrollController;

  bool patientOrDoctorOrHospital = false;
  bool dose = true;
  bool patientsOnlyMode = false;

  void configurePatientsOnlyMode() {
    patientsOnlyMode = true;
    patientOrDoctorOrHospital = true;
    dose = false;
  }

  int _request = 0;

  /// The field is empty again: back to the hint. The filters stay.
  void showHint() {
    _request++;
    emit(const SearchState.initial());
  }

  getSearchHome(bool isVerifiedUser) async {
    if (searchController.text.trim().isNotEmpty) {
      final request = ++_request;
      emit(const SearchState.loading());
      // _currentPage = 1;
      String patientValue = '';
      String doseValue = '';
      if (patientOrDoctorOrHospital) {
        patientValue = searchController.text;
      }
      if (dose && !patientsOnlyMode) {
        doseValue = searchController.text;
      }

      final result = await _getSearchHomeUsecase.execute(
        GetSearchHomeUsecaseInput(
            patient: isVerifiedUser ? patientValue : '', dose: doseValue),
      );
      // The doctor typed on: only the last search shows.
      if (isClosed || request != _request) return;
      result.fold(
        (l) => emit(SearchState.error(l.message)),
        (r) {
          emit(SearchState.loaded(
            r.data!.patients,
            patientsOnlyMode ? const [] : r.data!.doses,
          ));
        },
      );
    }
  }

  void clearSearchResults() {
    _request++;
    searchController.clear();
    if (patientsOnlyMode) {
      patientOrDoctorOrHospital = true;
      dose = false;
    } else {
      patientOrDoctorOrHospital = false;
      dose = true;
    }
    emit(const SearchState.initial());
  }

  // void loadMorePatients() async {
  //   _currentPage++;
  //   emit(state.maybeMap(
  //     orElse: () => state,
  //     loaded: (value) => SearchState.loaded(value.response, true),
  //   ));
  //   final result = await _getSearchHomeUsecase.excute(
  //     GetSearchHomeUsecaseInput(
  //         searchContent: searchController.text, page: _currentPage),
  //   );
  //   result.fold(
  //     (l) {
  //       _currentPage--;
  //       emit(SearchState.error(l.message));
  //     },
  //     (loadMorePatients) async {
  //       final currentState = state;
  //       currentState.when(
  //         initial: () {},
  //         loading: () {},
  //         loaded: (responseData, isSeeMore) {
  //           final updatedData = responseData!.copyWith(
  //             data: responseData.data!.copyWith(
  //               data: [
  //                 ...responseData.data!.data!,
  //                 ...loadMorePatients.data!.data!
  //               ],
  //             ),
  //           );
  //           if (_currentPage >= responseData.data!.lastPage!) {
  //             isLastPage = true;
  //           } else {
  //             isLastPage = false;
  //           }
  //           isLoadingMoreForScroll = false;
  //           emit(SearchState.loaded(updatedData, false));
  //         },
  //         error: (error) {},
  //       );
  //     },
  //   );
  // }
}
