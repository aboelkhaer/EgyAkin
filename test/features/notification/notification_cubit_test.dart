import 'package:dartz/dartz.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements NotificationRepository {
  bool offline = false;
  bool markFails = false;
  final pages = <int>[];
  Completer<void>? hold;

  @override
  Future<Either<Failure, GetAllNotificationsModelResponse>> getAllNotifications(
    int page,
  ) async {
    pages.add(page);
    final fails = offline;
    if (page > 1) await hold?.future;
    if (fails) return Left(Failure(500, 'Down'));
    return Right(
      GetAllNotificationsModelResponse(
        recentRecords: RecentNotificationForPagenationModel(
          data: [NotificationsModel(id: page, content: 'row $page')],
          lastPage: 3,
        ),
      ),
    );
  }

  @override
  Future<Either<Failure, UpdateNotificationModelResponse>>
  updateNotification() async => markFails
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

  test('marking as read fails: the rows stay', () async {
    repo.markFails = true;
    await cubit.getAllNotifications();
    expect(rows(), [1]);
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
