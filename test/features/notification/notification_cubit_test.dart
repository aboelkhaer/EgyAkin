import 'package:dartz/dartz.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/notification/presentation/widgets/notification_category.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements NotificationRepository {
  bool offline = false;
  bool markFails = false;
  final pages = <int>[];
  final queries = <NoticesQuery>[];
  final read = <int>[];
  final deleted = <int>[];
  int allRead = 0;
  Completer<void>? hold;

  @override
  Future<Either<Failure, GetAllNotificationsModelResponse>> getAllNotifications(
    NoticesQuery query,
  ) async {
    final page = query.page;
    pages.add(page);
    queries.add(query);
    final fails = offline;
    if (page > 1) await hold?.future;
    if (fails) return Left(Failure(500, 'Down'));
    return Right(
      GetAllNotificationsModelResponse(
        unreadCount: '3',
        recentRecords: RecentNotificationForPagenationModel(
          data: [NotificationsModel(id: page, read: false, content: 'row $page')],
          lastPage: 3,
        ),
      ),
    );
  }

  @override
  Future<Either<Failure, UpdateNotificationModelResponse>>
  updateNotification() async {
    allRead++;
    return _done();
  }

  @override
  Future<Either<Failure, UpdateNotificationModelResponse>> readNotification(
    int id,
  ) async {
    read.add(id);
    return _done();
  }

  @override
  Future<Either<Failure, UpdateNotificationModelResponse>> deleteNotification(
    int id,
  ) async {
    deleted.add(id);
    return _done();
  }

  Either<Failure, UpdateNotificationModelResponse> _done() => markFails
      ? Left(Failure(500, 'Not marked'))
      : const Right(UpdateNotificationModelResponse(value: true));
}

void main() {
  late _Repo repo;
  late NotificationCubit cubit;

  setUp(() {
    repo = _Repo();
    cubit = NotificationCubit(
      UpdateNotificationUsecase(repo),
      GetAllNotificationUsecase(repo),
    );
  });
  tearDown(() => cubit.close());

  List<int?>? rows() => cubit.state.maybeWhen(
    loaded: (data, _) => [...?data.recentRecords?.data?.map((n) => n.id)],
    orElse: () => null,
  );

  test('a first load that fails says so', () async {
    repo.offline = true;
    await cubit.getAllNotifications();
    expect(cubit.state.maybeWhen(error: (m) => m, orElse: () => null), 'Down');
  });

  NotificationsModel first() => cubit.state.maybeWhen(
    loaded: (data, _) => data.recentRecords!.data!.first,
    orElse: () => const NotificationsModel(),
  );

  test('showing the list marks nothing as read', () async {
    await cubit.getAllNotifications();
    expect(repo.allRead, 0);
    expect(first().read, isFalse);
    expect(cubit.unreadCount, 3);
  });

  test('a notice is read when it is opened, once', () async {
    await cubit.getAllNotifications();
    await cubit.readNotice(first());
    await cubit.readNotice(first());
    expect(repo.read, [1]);
    expect(first().read, isTrue);
    expect(cubit.unreadCount, 2);
  });

  test('it stays unread when the server was not told', () async {
    await cubit.getAllNotifications();
    repo.markFails = true;
    await cubit.readNotice(first());
    expect(first().read, isFalse);
    expect(cubit.unreadCount, 3);
    expect(await cubit.markAllRead(), 'Not marked');
    expect(await cubit.deleteNotice(first()), 'Not marked');
    expect(rows(), [1]);
  });

  test('mark all as read, and delete one', () async {
    await cubit.getAllNotifications();
    expect(await cubit.deleteNotice(first()), isNull);
    expect(repo.deleted, [1]);
    expect(rows(), isEmpty);
    expect(cubit.unreadCount, 2);
    await cubit.getAllNotifications();
    expect(await cubit.markAllRead(), isNull);
    expect(first().read, isTrue);
    expect(cubit.unreadCount, 0);
  });

  test('the server filters', () async {
    await cubit.showOnly(category: NotificationCategory.account);
    expect(repo.queries.last.category, NotificationCategory.account);
    await cubit.showOnly(unreadOnly: true);
    expect(repo.queries.last.category, isNull);
    expect(repo.queries.last.unreadOnly, isTrue);
    await cubit.showOnly(unreadOnly: true);
    expect(repo.queries.length, 2);
  });

  test('after a read row left "Unread", the next page starts sooner', () async {
    await cubit.showOnly(unreadOnly: true);
    await cubit.readNotice(first());
    await cubit.loadMoreNotifications();
    expect(repo.pages, [1, 1]);
  });

  test('a refresh that fails keeps the rows and tells why', () async {
    await cubit.getAllNotifications();
    repo.offline = true;
    await cubit.ensureNotificationsLoaded(force: true);
    expect(rows(), [1]);
    expect(cubit.refreshError, 'Down');
    repo.offline = false;
    await cubit.ensureNotificationsLoaded(force: true);
    expect(cubit.refreshError, isNull);
  });

  test('the next page fails, then loads on a second try', () async {
    await cubit.getAllNotifications();
    repo.offline = true;
    await cubit.loadMoreNotifications();
    expect(rows(), [1]);
    expect(cubit.moreFailed, isTrue);
    expect(cubit.isLoadingMoreForScroll, isFalse);

    repo.offline = false;
    await cubit.loadMoreNotifications();
    expect(rows(), [1, 2]);
    expect(repo.pages, [1, 2, 2]);
    await cubit.loadMoreNotifications();
    expect(rows(), [1, 2, 3]);
    expect(cubit.isLastPage, isTrue);
  });

  test(
    'refreshed while the next page loads: page 2 is not added twice',
    () async {
      await cubit.getAllNotifications();
      await cubit.loadMoreNotifications();
      repo.hold = Completer<void>();
      final more = cubit.loadMoreNotifications();
      await cubit.getAllNotifications(showLoading: false);
      repo.hold!.complete();
      await more;
      expect(rows(), [1]);
      repo.hold = null;
      await cubit.loadMoreNotifications();
      expect(rows(), [1, 2]);
    },
  );
}
