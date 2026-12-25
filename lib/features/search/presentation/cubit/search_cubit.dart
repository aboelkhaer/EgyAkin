import '../../../../exports.dart';

/// Where the main search looks.
enum SearchScope { all, patients, doctors, doses }

class SearchCubit extends SafeCubit<SearchState> {
  SearchCubit(this._getSearchHomeUsecase) : super(const SearchState.initial());
  final GetSearchHomeUsecase _getSearchHomeUsecase;
  static SearchCubit get(context) => BlocProvider.of(context);

  /// Longer than any name; the server refuses more than 255.
  static const int maxLength = 100;

  /// The search runs this long after the last key.
  static const Duration typingDelay = Duration(milliseconds: 400);

  TextEditingController searchController = TextEditingController();
  ScrollController? searchScrollController;

  /// The doctor's choice; clearing the text keeps it.
  SearchScope scope = SearchScope.all;
  bool patientsOnlyMode = false;

  void configurePatientsOnlyMode() {
    patientsOnlyMode = true;
    scope = SearchScope.patients;
  }

  bool looksIn(SearchScope group) =>
      scope == SearchScope.all || scope == group;

  int _request = 0;

  /// The field is empty again: back to the hint. The scope stays.
  void showHint() {
    _request++;
    emit(const SearchState.initial());
  }

  /// Looks in [scope], leaving out what this account may not see.
  Future<void> getSearchHome({
    required bool canSeePatients,
    bool canSeeDoses = true,
  }) async {
    final text = searchController.text.trim();
    if (text.isEmpty) return;
    final request = ++_request;
    emit(const SearchState.loading());
    String textFor(SearchScope group, {bool allowed = true}) =>
        allowed && looksIn(group) ? text : '';

    final result = await _getSearchHomeUsecase.execute(
      GetSearchHomeUsecaseInput(
        patient: textFor(SearchScope.patients, allowed: canSeePatients),
        dose: textFor(SearchScope.doses, allowed: canSeeDoses),
        doctor: textFor(SearchScope.doctors),
      ),
    );
    // The doctor typed on: only the last search shows.
    if (isClosed || request != _request) return;
    result.fold(
      (l) => emit(SearchState.error(l.message)),
      (r) => emit(
        SearchState.loaded(r.data?.patients, r.data?.doses, r.data?.doctors),
      ),
    );
  }

  void clearSearchResults() {
    searchController.clear();
    showHint();
  }
}
