import 'package:egy_akin/features/notification/presentation/widgets/notification_category.dart';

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

  /// The filter on screen. The server applies it.
  NotificationCategory? category;
  bool unreadOnly = false;

  /// Answers of an older filter or refresh are left out.
  int _request = 0;

  NoticesQuery _query(int page) => NoticesQuery(
    page: page,
    category: category,
    unreadOnly: unreadOnly,
  );

  Future<void> showOnly({
    NotificationCategory? category,
    bool unreadOnly = false,
  }) {
    if (category == this.category && unreadOnly == this.unreadOnly) {
      return Future.value();
    }
    this.category = category;
    this.unreadOnly = unreadOnly;
    return getAllNotifications();
  }

  /// All unread notices, also those behind the filter or on a later page.
  int get unreadCount => state.maybeWhen(
    loaded: (data, _) => int.tryParse(data.unreadCount ?? '') ?? 0,
    orElse: () => 0,
  );

  /// A notice is read when the doctor opens it. When the server cannot be
  /// told, the row is unread again.
  Future<void> readNotice(NotificationsModel notice) async {
    final id = notice.id;
    if (id == null || notice.read != false) return;
    _markRow(id, read: true);
    if (unreadOnly) _rowsLeft = true;
    final result = await _updateNotificationUsecase.readOne(id);
    if (isClosed) return;
    result.fold((_) => _markRow(id, read: false), (_) {});
  }

  /// Marks every notice as read; why it failed, or null.
  Future<String?> markAllRead() async {
    final result = await _updateNotificationUsecase.execute(NoParams());
    if (isClosed) return null;
    return result.fold((l) => l.message, (_) {
      if (unreadOnly) _rowsLeft = true;
      _emitLoaded(
        (data) => _mapRows(
          data,
          (n) => n.copyWith(read: true),
        ).copyWith(unreadCount: '0'),
      );
      return null;
    });
  }

  /// Takes one notice off the list; why it failed, or null.
  Future<String?> deleteNotice(NotificationsModel notice) async {
    final id = notice.id;
    if (id == null) return null;
    final result = await _updateNotificationUsecase.delete(id);
    if (isClosed) return null;
    return result.fold((l) => l.message, (_) {
      _rowsLeft = true;
      _emitLoaded((data) {
        final rows = [...?data.todayRecords, ...?data.recentRecords?.data];
        final wasUnread = rows.any((n) => n.id == id && n.read == false);
        return data.copyWith(
          unreadCount: _count(data, wasUnread ? -1 : 0),
          todayRecords: _without(data.todayRecords, id),
          recentRecords: data.recentRecords?.copyWith(
            data: _without(data.recentRecords?.data, id),
          ),
        );
      });
      return null;
    });
  }

  static List<NotificationsModel>? _without(
    List<NotificationsModel>? rows,
    int id,
  ) => rows?.where((n) => n.id != id).toList();

  static String _count(GetAllNotificationsModelResponse data, int change) {
    final count = (int.tryParse(data.unreadCount ?? '') ?? 0) + change;
    return '${count < 0 ? 0 : count}';
  }

  void _markRow(int id, {required bool read}) => _emitLoaded(
    (data) => _mapRows(
      data,
      (n) => n.id == id ? n.copyWith(read: read) : n,
    ).copyWith(unreadCount: _count(data, read ? -1 : 1)),
  );

  static GetAllNotificationsModelResponse _mapRows(
    GetAllNotificationsModelResponse data,
    NotificationsModel Function(NotificationsModel) change,
  ) => data.copyWith(
    todayRecords: data.todayRecords?.map(change).toList(),
    recentRecords: data.recentRecords?.copyWith(
      data: data.recentRecords?.data?.map(change).toList(),
    ),
  );

  int currentPage = 1;

  Future<void> getAllNotifications({bool showLoading = true}) async {
    if (showLoading) {
      emit(const NotificationState.loading());
    }
    refreshError = null;
    final request = ++_request;
    final result = await _getAllNotificationUsecase.execute(_query(1));
    if (isClosed || request != _request) return;

    result.fold(
      (l) {
        // Rows already on screen stay there.
        if (hasCachedNotifications) {
          refreshError = l.message;
        } else {
          emit(NotificationState.error(l.message));
        }
      },
      (notificationData) {
        _lastFetchedAt = DateTime.now();
        currentPage = 1;
        moreFailed = false;
        _rowsLeft = false;
        isLastPage = (notificationData.recentRecords?.lastPage ?? 1) <= 1;
        emit(NotificationState.loaded(notificationData, false));
      },
    );
  }

  /// A row left the server's list (deleted, or read under "Unread") after it
  /// was loaded: the rows behind it moved up, so the next page starts sooner.
  bool _rowsLeft = false;
  static const _perPage = 10;

  int _nextPage() {
    if (!_rowsLeft) return currentPage + 1;
    final kept = state.maybeWhen(
      loaded: (data, _) => (data.recentRecords?.data ?? const [])
          .where((n) => !unreadOnly || n.read == false)
          .length,
      orElse: () => 0,
    );
    return kept ~/ _perPage + 1;
  }

  bool isLoadingMoreForScroll = false;
  bool isLastPage = false;

  Future<void> loadMoreNotifications() async {
    isLoadingMoreForScroll = true;
    moreFailed = false;
    final page = _nextPage();
    _emitLoaded((data) => data, isSeeMore: true);
    final request = _request;
    final result = await _getAllNotificationUsecase.execute(_query(page));
    isLoadingMoreForScroll = false;
    if (isClosed) return;
    result.fold(
      (l) {
        moreFailed = request == _request;
        _emitLoaded((data) => data, isSeeMore: false);
      },
      (more) {
        // Refreshed meanwhile: the rows start from page 1 again.
        if (request != _request) {
          _emitLoaded((data) => data, isSeeMore: false);
          return;
        }
        currentPage = page;
        _rowsLeft = false;
        _emitLoaded(
          (data) {
            final last =
                more.recentRecords?.lastPage ?? data.recentRecords?.lastPage;
            isLastPage = currentPage >= (last ?? 1);
            final rows = [...?data.recentRecords?.data];
            final shown = {for (final n in rows) n.id};
            return data.copyWith(
              recentRecords: data.recentRecords?.copyWith(
                lastPage: last,
                data: [
                  ...rows,
                  for (final n in more.recentRecords?.data ?? const [])
                    if (!shown.contains(n.id)) n,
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
    bool? isSeeMore,
  }) {
    state.maybeWhen(
      orElse: () {},
      loaded: (data, more) =>
          emit(NotificationState.loaded(change(data), isSeeMore ?? more)),
    );
  }
}
