import '../../../../exports.dart';

class NotificationCubit extends SafeCubit<NotificationState> {
  NotificationCubit(
      this._updateNotificationUsecase, this._getAllNotificationUsecase)
      : super(const NotificationState.initial());
  final UpdateNotificationUsecase _updateNotificationUsecase;
  final GetAllNotificationUsecase _getAllNotificationUsecase;
  static NotificationCubit get(context) => BlocProvider.of(context);
  ScrollController? scrollController;

  DateTime? _lastFetchedAt;
  static const Duration _cacheTtl = Duration(minutes: 3);

  bool get hasCachedNotifications => state.maybeWhen(
        loaded: (_, __) => true,
        orElse: () => false,
      );

  bool get _isCacheFresh =>
      _lastFetchedAt != null &&
      DateTime.now().difference(_lastFetchedAt!) < _cacheTtl;

  /// Prefer cached list when opening the tab. Refetch only when empty,
  /// stale, or [force] (e.g. unread badge / pull-to-refresh).
  Future<void> ensureNotificationsLoaded({bool force = false}) async {
    if (!force && hasCachedNotifications && _isCacheFresh) return;
    await getAllNotifications(showLoading: !hasCachedNotifications);
  }

  /// Why the last refresh failed while older rows were kept on screen.
  String? refreshError;

  /// The next page did not load. Scrolling does not ask for it again by
  /// itself; the page offers a "Try again" for it.
  bool moreFailed = false;

  /// Marks all as read on the server. When that fails the rows stay as they
  /// are: the doctor can still read them, and the next opening marks them.
  Future<void> updateNotification() async {
    final result = await _updateNotificationUsecase.execute(NoParams());
    if (isClosed) return;
    result.fold(
      (l) {},
      (r) => emit(state.maybeMap(
        orElse: () => state,
        loaded: (value) =>
            NotificationState.loaded(value.notificationData, false),
      )),
    );
  }

  int currentPage = 1;

  Future<void> getAllNotifications({bool showLoading = true}) async {
    if (showLoading) {
      emit(const NotificationState.loading());
    }
    refreshError = null;
    final result = await _getAllNotificationUsecase.execute(1);
    if (isClosed) return;

    await result.fold<Future<void>>(
      (l) async {
        // Rows already on screen stay there.
        if (hasCachedNotifications) {
          refreshError = l.message;
        } else {
          emit(NotificationState.error(l.message));
        }
      },
      (notificationData) async {
        _lastFetchedAt = DateTime.now();
        currentPage = 1;
        moreFailed = false;
        isLastPage = (notificationData.recentRecords?.lastPage ?? 1) <= 1;
        emit(NotificationState.loaded(notificationData, false));
        // Mark all as read on the server so the home header badge stays cleared.
        await updateNotification();
      },
    );
  }

  bool isLoadingMoreForScroll = false;
  bool isLastPage = false;

  Future<void> loadMoreNotifications() async {
    isLoadingMoreForScroll = true;
    moreFailed = false;
    final page = currentPage + 1;
    _emitLoaded((data) => data, isSeeMore: true);
    final result = await _getAllNotificationUsecase.execute(page);
    isLoadingMoreForScroll = false;
    if (isClosed) return;
    result.fold(
      (l) {
        moreFailed = true;
        _emitLoaded((data) => data, isSeeMore: false);
      },
      (more) {
        // Refreshed meanwhile: the rows start from page 1 again.
        if (currentPage != page - 1) {
          _emitLoaded((data) => data, isSeeMore: false);
          return;
        }
        currentPage = page;
        _emitLoaded(
          (data) {
            isLastPage = currentPage >= (data.recentRecords?.lastPage ?? 1);
            return data.copyWith(
              recentRecords: data.recentRecords?.copyWith(
                data: [
                  ...?data.recentRecords?.data,
                  ...?more.recentRecords?.data,
                ],
              ),
            );
          },
          isSeeMore: false,
        );
      },
    );
  }

  /// Changes the rows on screen, if there are any.
  void _emitLoaded(
    GetAllNotificationsModelResponse Function(GetAllNotificationsModelResponse)
        change, {
    required bool isSeeMore,
  }) {
    state.maybeWhen(
      orElse: () {},
      loaded: (data, _) =>
          emit(NotificationState.loaded(change(data), isSeeMore)),
    );
  }
}
