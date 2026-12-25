import 'package:dartz/dartz.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/notification/presentation/widgets/desktop/desktop_notifications_view.dart';
import 'package:egy_akin/features/notification/presentation/widgets/notification_category.dart';
import 'package:flutter_test/flutter_test.dart';

/// Only the number on the bell.
class _Home extends Cubit<HomeState> implements HomeCubit {
  _Home() : super(const HomeState.initial());

  int? unread;

  @override
  void setUnreadNotifications(int count) => unread = count;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeRepo implements NotificationRepository {
  _FakeRepo(this.data);

  final GetAllNotificationsModelResponse data;

  @override
  Future<Either<Failure, GetAllNotificationsModelResponse>> getAllNotifications(
    NoticesQuery query,
  ) async {
    bool shown(NotificationsModel n) =>
        (query.category == null ||
            NotificationCategory.ofNotice(n) == query.category) &&
        (!query.unreadOnly || n.read == false);
    return Right(
      data.copyWith(
        todayRecords: data.todayRecords?.where(shown).toList(),
        recentRecords: data.recentRecords?.copyWith(
          data: data.recentRecords?.data?.where(shown).toList(),
        ),
      ),
    );
  }

  @override
  Future<Either<Failure, UpdateNotificationModelResponse>> readNotification(
    int id,
  ) => updateNotification();

  @override
  Future<Either<Failure, UpdateNotificationModelResponse>> deleteNotification(
    int id,
  ) => updateNotification();

  @override
  Future<Either<Failure, UpdateNotificationModelResponse>>
  updateNotification() async =>
      const Right(UpdateNotificationModelResponse(value: true));
}

NotificationsModel _n(
  int id,
  String type,
  String content, {
  bool read = true,
}) => NotificationsModel(
  id: id,
  type: type,
  content: content,
  read: read,
  typeId: id,
  createdAt: DateTime.now().toIso8601String(),
  typeDoctor: const TypeDoctorForNotificationModel(id: 11, firstName: 'Sara'),
);

final _data = GetAllNotificationsModelResponse(
  value: true,
  unreadCount: '2',
  todayRecords: [
    _n(1, 'Consultation', 'Dr. Ahmed asked you about Mona', read: false),
    _n(2, 'group_invitation', 'Dr. Khaled invited you to a group', read: false),
  ],
  recentRecords: RecentNotificationForPagenationModel(
    data: [
      _n(3, 'PostLike', 'Dr. Mariam liked your post'),
      _n(4, 'unknown_type', 'A message for you'),
    ],
    lastPage: 2,
  ),
);

void main() {
  test('categories and tags cover the known types', () {
    expect(
      NotificationCategory.of('Consultation'),
      NotificationCategory.consultations,
    );
    expect(NotificationCategory.of('PostLike'), NotificationCategory.community);
    expect(
      NotificationCategory.of('group_join_declined'),
      NotificationCategory.groups,
    );
    expect(
      NotificationCategory.of(AppStrings.outcome),
      NotificationCategory.patients,
    );
    expect(NotificationCategory.of('nope'), isNull);
    expect(NotificationTypeTag.of('CommentLike')?.label, AppStrings.likeTag);
    expect(
      NotificationTypeTag.of('group_invitation')?.label,
      AppStrings.chatTypeGroup,
    );
  });

  for (final (width, column) in const [(1300.0, true), (1000.0, false)]) {
    testWidgets('pills filter the loaded list and rows show dots and tags '
        '(${width.toInt()}: filters ${column ? 'beside' : 'above'} the list)', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final repo = _FakeRepo(_data);
      final cubit = NotificationCubit(
        UpdateNotificationUsecase(repo),
        GetAllNotificationUsecase(repo),
      );
      await cubit.getAllNotifications();
      final home = _Home();

      await tester.pumpWidget(
        BlocProvider<LocalizationBloc>(
          create: (_) => LocalizationBloc(),
          child: MultiBlocProvider(
            providers: [
              BlocProvider<NotificationCubit>.value(value: cubit),
              BlocProvider<HomeCubit>.value(value: home),
            ],
            child: const MaterialApp(
              home: Scaffold(
                body: DesktopNotificationsView(
                  currentDoctorModel: DoctorModel(id: 7),
                  accountVerification: true,
                  isSyndicateCardRequired: 'Verified',
                  currentDoctorRole: 'User',
                  currentDoctorPoints: 10,
                  homeDataModel: HomeModelResponse(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(
        find.byKey(const ValueKey('notifications-filters')),
        column ? findsOneWidget : findsNothing,
      );
      expect(find.text('Dr. Ahmed asked you about Mona'), findsOneWidget);
      expect(find.text('Dr. Mariam liked your post'), findsOneWidget);
      expect(find.text('A message for you'), findsOneWidget);
      // Every notice has a tag, and the row that opens nothing has no arrow.
      expect(find.text('Other'), findsNWidgets(2));
      expect(
        find.byKey(const ValueKey('notification-arrow')),
        findsNWidgets(3),
      );
      expect(
        find.byKey(const ValueKey('notification-unread-dot')),
        findsNWidgets(2),
      );
      expect(find.text(AppStrings.likeTag), findsOneWidget);
      expect(find.text(AppStrings.loadMore), findsOneWidget);

      await tester.tap(find.text('${AppStrings.markAsUnread} 2'));
      await tester.pumpAndSettle();
      expect(find.text('Dr. Mariam liked your post'), findsNothing);
      expect(find.text('Dr. Khaled invited you to a group'), findsOneWidget);

      await tester.tap(find.text(AppStrings.groups));
      await tester.pumpAndSettle();
      expect(find.text('Dr. Ahmed asked you about Mona'), findsNothing);
      expect(find.text('Dr. Khaled invited you to a group'), findsOneWidget);

      await tester.tap(find.text(AppStrings.achievements));
      await tester.pumpAndSettle();
      expect(find.text('No notifications here yet.'), findsOneWidget);

      await tester.tap(find.text(AppStrings.all));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('notices-mark-all')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('notification-unread-dot')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('notices-mark-all')), findsNothing);
      expect(home.unread, 0);

      await cubit.close();
    });
  }
}
