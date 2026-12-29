import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_api.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_models.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/follow_changes.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/doctor_profile_links.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/doctor_profile_route.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/pages/doctor_follow_list_page.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/pages/doctor_profile_page.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/widgets/following_feed.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/widgets/my_profile_card.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:flutter_test/flutter_test.dart';

import 'profile_harness.dart';

DoctorCard _doctor(int id, {bool following = false, bool isMe = false}) =>
    DoctorCard(
      id: id,
      fullName: 'Doctor $id',
      headline: 'Headline $id',
      isFollowing: following,
      isMe: isMe,
    );

class _AllFeeds extends Fake implements GetAllFeedsUsecase {
  final pages = <int>[];
  Completer<void>? hold;

  @override
  Future<Either<Failure, GetPostsCommunityModelResponse>> execute(
    int page,
  ) async {
    pages.add(page);
    await hold?.future;
    return Right(_feed('all $page', lastPage: 3));
  }
}

class _Like extends Fake implements AddLikeOnPostUsecase {}

class _Save extends Fake implements SaveOrUnsavePostUsecase {}

class _Delete extends Fake implements DeletePostInFeedsUsecase {}

GetPostsCommunityModelResponse _feed(String text, {int lastPage = 1}) =>
    GetPostsCommunityModelResponse(
      data: GetPostsCommunityDataModelResponse(
        data: [PostCommunityModel(id: 1, content: text)],
        lastPage: lastPage,
      ),
    );

CommunityCubit _community(_AllFeeds all, FollowingFeed? following) =>
    CommunityCubit(all, _Like(), _Save(), _Delete(), followingFeed: following);

List<String?> _texts(CommunityCubit cubit) => cubit.state.maybeWhen(
  loaded: (response, _, __, ___, ____, _____) => [
    for (final post in response.data!.data!) post.content,
  ],
  orElse: () => const [],
);

void main() {
  late FakeDoctorProfileApi api;
  setUp(() => api = FakeDoctorProfileApi());

  group('followers and following', () {
    Widget page({
      FollowList list = FollowList.followers,
      bool mine = false,
      ValueChanged<int>? onOpen,
    }) => onNewLookPage(
      DoctorFollowListPage(
        api: api,
        doctorId: '71',
        list: list,
        isMine: mine,
        onOpenDoctor: onOpen ?? (_) {},
      ),
    );

    for (final (name, size, dark, rtl) in [
      ('phone', const Size(390, 844), false, false),
      ('small phone, dark, Arabic', const Size(320, 640), true, true),
      ('desktop', const Size(1200, 900), false, true),
    ]) {
      testWidgets('list on a $name', (tester) async {
        int? opened;
        api.pages[FollowList.followers] = [
          [_doctor(1), _doctor(2, following: true), _doctor(7, isMe: true)],
        ];
        await pumpProfile(
          tester,
          page(onOpen: (id) => opened = id),
          size: size,
          dark: dark,
          rtl: rtl,
        );
        expect(tester.takeException(), isNull);
        // I cannot follow myself.
        expect(byKey('follow-1'), findsOneWidget);
        expect(byKey('follow-7'), findsNothing);
        await tester.tap(find.text('Doctor 2'));
        expect(opened, 2);
      });
    }

    testWidgets('doctors are side by side on a wide window', (tester) async {
      api.pages[FollowList.followers] = [
        [_doctor(1), _doctor(2)],
      ];
      await pumpProfile(tester, page(), size: const Size(1440, 900));
      final (first, second) = (
        tester.getTopLeft(byKey('doctor-1')),
        tester.getTopLeft(byKey('doctor-2')),
      );
      expect(second.dy, first.dy);
      expect(second.dx, greaterThan(first.dx));
    });

    testWidgets('more pages join without repeating anyone', (tester) async {
      api.pages[FollowList.followers] = [
        [_doctor(1), _doctor(2)],
        [_doctor(2), _doctor(3)],
      ];
      await pumpProfile(tester, page());
      await tapKey(tester, 'follow-list-more');
      for (final id in [1, 2, 3]) {
        expect(byKey('doctor-$id'), findsOneWidget);
      }
      expect(byKey('follow-list-more'), findsNothing);
      expect(api.calls, ['followers 71 1', 'followers 71 2']);
    });

    testWidgets('a failed next page keeps the list and can be retried', (
      tester,
    ) async {
      api.pages[FollowList.followers] = [
        [_doctor(1)],
        [_doctor(3)],
      ];
      await pumpProfile(tester, page());
      api.readError = httpError(500);
      await tapKey(tester, 'follow-list-more');
      expect(byKey('doctor-1'), findsOneWidget);
      api.readError = null;
      await tapKey(tester, 'profile-retry');
      expect(byKey('doctor-3'), findsOneWidget);
    });

    testWidgets('my empty list suggests doctors; another’s does not', (
      tester,
    ) async {
      await pumpProfile(tester, page(list: FollowList.following, mine: true));
      expect(byKey('follow-list-empty'), findsOneWidget);
      expect(byKey('suggested-71'), findsOneWidget);
      await tapKey(tester, 'follow-71');
      expect(api.calls.last, 'follow 71');
      // Stays, so it can be undone.
      expect(byKey('following-button'), findsOneWidget);

      await pumpProfile(
        tester,
        KeyedSubtree(
          key: UniqueKey(),
          child: page(list: FollowList.following),
        ),
      );
      expect(byKey('follow-list-empty'), findsOneWidget);
      expect(byKey('suggested-doctors'), findsNothing);
    });

    testWidgets('the tabs switch lists and follows agree', (tester) async {
      api.pages[FollowList.following] = [
        [_doctor(4, following: true)],
      ];
      await pumpProfile(tester, page());
      await tester.tap(find.text('Following').last);
      await tester.pumpAndSettle();
      expect(byKey('doctor-4'), findsOneWidget);
      expect(byKey('doctor-71'), findsNothing);
      FollowChanges.add(4, following: false);
      await tester.pumpAndSettle();
      expect(byKey('follow-button'), findsOneWidget);
    });
  });

  group('my card on the Profile tab', () {
    testWidgets('shows the next step and reads again after coming back', (
      tester,
    ) async {
      var opened = 0;
      await pumpProfile(
        tester,
        onNewLook(
          MyProfileCard(
            api: api,
            padding: const EdgeInsets.all(16),
            onOpen: () async => opened++,
          ),
        ),
      );
      expect(find.text('18 followers · 6 following'), findsOneWidget);
      expect(find.text('88% · Add your photo'), findsOneWidget);
      await tapKey(tester, 'my-profile-card');
      expect(opened, 1);
      expect(api.calls, ['mine', 'mine']);
    });

    testWidgets('reads again when my photo changed', (tester) async {
      Future<void> show(int revision) => pumpProfile(
        tester,
        onNewLook(
          MyProfileCard(
            api: api,
            photoRevision: revision,
            onOpen: () async {},
          ),
        ),
      );
      await show(0);
      expect(api.calls, ['mine']);
      await show(1);
      expect(api.calls, ['mine', 'mine']);
    });

    testWidgets('leaves no trace on a server without profiles', (tester) async {
      api.readError = unknownAddress;
      await pumpProfile(
        tester,
        onNewLook(
          MyProfileCard(
            api: api,
            padding: const EdgeInsets.all(16),
            onOpen: () async {},
          ),
        ),
      );
      expect(byKey('my-profile-card'), findsNothing);
      expect(tester.getSize(find.byType(MyProfileCard)).height, 0);
    });
  });

  group('feed of the doctors I follow', () {
    test('switches, pages and goes back to everyone', () async {
      final all = _AllFeeds();
      final asked = <int>[];
      final cubit = _community(all, (page) async {
        asked.add(page);
        return _feed('followed $page', lastPage: 2);
      });
      addTearDown(cubit.close);
      await cubit.getAllFeeds();
      expect(_texts(cubit), ['all 1']);
      await cubit.showFollowing(true);
      expect(cubit.followingOnly, isTrue);
      expect(_texts(cubit), ['followed 1']);
      cubit.loadMoreFeeds();
      await pumpEventQueue();
      expect(_texts(cubit), ['followed 1', 'followed 2']);
      await cubit.showFollowing(false);
      expect(_texts(cubit), ['all 1']);
      expect(asked, [1, 2]);
      expect(all.pages, [1, 1]);
    });

    test('a late answer for the other feed is dropped', () async {
      final all = _AllFeeds()..hold = Completer<void>();
      final cubit = _community(all, (_) async => _feed('followed'));
      addTearDown(cubit.close);
      unawaited(Future<void>.value(cubit.getAllFeeds()));
      await cubit.showFollowing(true);
      all.hold!.complete();
      await pumpEventQueue();
      expect(_texts(cubit), ['followed']);
    });

    test('a next page that arrives after a refresh is dropped', () async {
      final all = _AllFeeds();
      final cubit = _community(all, null);
      addTearDown(cubit.close);
      await cubit.getAllFeeds();
      final slow = all.hold = Completer<void>();
      cubit.loadMoreFeeds();
      all.hold = null;
      await cubit.getAllFeeds();
      slow.complete();
      await pumpEventQueue();
      expect(_texts(cubit), ['all 1']);
    });

    test('without the feed nothing changes', () async {
      final all = _AllFeeds();
      final cubit = _community(all, null);
      addTearDown(cubit.close);
      await cubit.showFollowing(true);
      expect(cubit.canShowFollowing, isFalse);
      expect(cubit.followingOnly, isFalse);
      expect(all.pages, isEmpty);
    });

    test('offline and server failures say so', () async {
      Object error = const PatientApiException(PatientApiFailure.offline);
      final cubit = _community(_AllFeeds(), (_) async => throw error);
      addTearDown(cubit.close);
      String message() =>
          cubit.state.maybeWhen(error: (m) => m, orElse: () => '');
      await cubit.showFollowing(true);
      expect(message(), DataSource.noInternetConnection.getFailure().message);
      error = httpError(500);
      await cubit.getAllFeeds();
      expect(message(), DataSource.defaultError.getFailure().message);
    });

    for (final (name, size, dark, rtl) in [
      ('phone', const Size(320, 640), false, false),
      ('desktop, dark, Arabic', const Size(1000, 900), true, true),
    ]) {
      testWidgets('the switch and the empty feed on a $name', (tester) async {
        final cubit = _community(_AllFeeds(), (_) async => _feed('followed'));
        addTearDown(cubit.close);
        int? opened;
        var refreshed = 0;
        await pumpProfile(
          tester,
          Scaffold(
            body: BlocProvider<CommunityCubit>.value(
              value: cubit,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const FeedScopeSwitch(padding: EdgeInsets.all(16)),
                    FollowingFeedEmpty(
                      api: api,
                      onOpenDoctor: (id) => opened = id,
                      onRefresh: () => refreshed++,
                    ),
                  ],
                ),
              ),
            ),
          ),
          size: size,
          dark: dark,
          rtl: rtl,
        );
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Doctors I follow'));
        await tester.pumpAndSettle();
        expect(cubit.followingOnly, isTrue);
        await tester.tap(find.text('Dr. Mona Fathy'));
        expect(opened, 71);
        await tapKey(tester, 'following-refresh');
        expect(refreshed, 1);
      });
    }
  });

  group('which profile screen opens', () {
    const me = DoctorModel(id: 7);
    Map<String, dynamic> args(
      String doctorId, {
      bool toCardReview = false,
      int tab = 0,
    }) => AppRoutesArgs.doctorInfoViewRouteArgs(
      doctorId: doctorId,
      currentDoctorModel: me,
      accountVerification: true,
      isSyndicateCardRequired: 'Verified',
      currentDoctorRole: 'User',
      currentDoctorPoints: 0,
      homeDataModel: const HomeModelResponse(verified: true),
      initialIndex: tab,
      isNavigateToTheButtonOfInformationTab: toCardReview,
    );
    Widget? page(Map<String, dynamic> args) =>
        professionalProfileFor(args, olderScreen: (_) => const SizedBox());

    setUp(() {
      PatientApiSwitch.apply(4);
      sl.registerSingleton<DoctorProfileApi>(api);
    });
    tearDown(() async {
      PatientApiSwitch.apply(3);
      await sl.reset();
    });

    test('mine, another doctor’s, and the achievements', () {
      expect((page(args('71'))! as DoctorProfilePage).doctorId, '71');
      final mine = page(args('7', tab: 1))! as DoctorProfilePage;
      expect(mine.doctorId, isNull);
      expect(mine.openAt, ProfileSection.achievements);
    });

    test('the older screen for API v3; account details share the page', () {
      expect(
        page({...args('71'), 'accountDetails': true}),
        isA<DoctorProfilePage>(),
      );
      expect(page(args('x')), isNull);
      PatientApiSwitch.apply(3);
      expect(page(args('71')), isNull);
    });

    test('a doctor without admin rights never lands on the card review', () {
      expect(page(args('71', toCardReview: true)), isA<DoctorProfilePage>());
    });

    testWidgets('a profile has its own address', (tester) async {
      expect(
        WebAddress.forSettings(
          RouteSettings(name: AppRoutes.doctorInfoView, arguments: args('71')),
        ),
        '/doctor/71',
      );
      RouteSettings? opened;
      await pumpProfile(
        tester,
        const SizedBox(),
        navigator: navigatorKey,
        onGenerateRoute: (settings) {
          opened = settings;
          return MaterialPageRoute<void>(builder: (_) => const Text('opened'));
        },
      );
      const links = DoctorProfileLinks(
        doctor: me,
        homeData: HomeModelResponse(verified: true, scoreValue: '12'),
      );
      unawaited(links.openDoctor(71));
      await tester.pumpAndSettle();
      expect(opened!.name, AppRoutes.doctorInfoView);
      expect(page(opened!.arguments! as Map<String, dynamic>), isNotNull);
      unawaited(links.openDoctor(71, accountDetails: true));
      await tester.pumpAndSettle();
      expect(page(opened!.arguments! as Map<String, dynamic>), isNotNull);
    });
  });
}
