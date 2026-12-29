import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/all_groups_in_community/data/models/get_all_groups_in_community_model_response.dart';
import 'package:egy_akin/features/all_groups_in_community/presentation/cubit/my_groups_cubit/my_groups_in_community_state.dart';
import 'package:egy_akin/features/community/presentation/cubit/trending_cubit/trending_state.dart';
import 'package:egy_akin/features/community/presentation/widgets/community_chrome_scope.dart';
import 'package:egy_akin/features/community/presentation/widgets/desktop/desktop_community.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTrending extends Fake implements TrendingCubit {
  _FakeTrending(this.state);

  @override
  final TrendingState state;
  @override
  int callTrendsTabTimes = 0;
  int loads = 0;

  @override
  Stream<TrendingState> get stream => const Stream.empty();
  @override
  Future<void> getTrendingPostsInCommunity() async => loads++;
}

class _FakeMyGroups extends Fake implements MyGroupsInCommunityCubit {
  _FakeMyGroups(this.state);

  @override
  final MyGroupsInCommunityState state;
  @override
  int callMyGroups = 0;
  int loads = 0;

  @override
  Stream<MyGroupsInCommunityState> get stream => const Stream.empty();
  @override
  Future<void> getMyGroups({bool showLoading = true}) async => loads++;
}

Future<void> _pump(WidgetTester tester, Widget child, {double width = 1300}) {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    BlocProvider<LocalizationBloc>(
      create: (_) => LocalizationBloc(),
      child: MaterialApp(home: Scaffold(body: child)),
    ),
  );
}

void main() {
  testWidgets('layout routes tabs, search and back; side column needs room', (
    tester,
  ) async {
    final calls = <String>[];
    Widget layout() => DesktopCommunityLayout(
      tabIndex: 0,
      onTab: (i) => calls.add('tab $i'),
      onSearch: () => calls.add('search'),
      onBack: () => calls.add('back'),
      body: const Text('body'),
      side: const Text('side'),
    );
    await _pump(tester, layout());
    expect(find.text('side'), findsOneWidget);
    await tester.tap(find.text('Trending'));
    await tester.tap(find.text('Groups'));
    expect(find.text('Saved'), findsNothing);
    await tester.tap(find.text('Search posts, people, hashtags...'));
    await tester.tap(find.text('Back'));
    expect(calls, ['tab 1', 'tab 2', 'search', 'back']);

    await _pump(tester, layout(), width: 1000);
    expect(find.text('side'), findsNothing);
    expect(find.text('body'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('side column lists trends and groups and opens them', (
    tester,
  ) async {
    final trending = _FakeTrending(
      const TrendingState.loaded(
        '',
        '',
        GetTrendingTabInCommunityModelResponse(
          data: [
            TrendModel(id: 1, tag: 'AKI', usageCount: 12),
            TrendModel(id: 2, tag: ' ', usageCount: 3),
            TrendModel(id: 3, tag: '#Dialysis', usageCount: 7),
          ],
        ),
        false,
      ),
    );
    final groups = _FakeMyGroups(
      const MyGroupsInCommunityState.loaded(
        GetAllGroupsInCommunityModelResponse(
          data: GetAllGroupsInCommunityDataModelResponse(
            data: [
              GroupModel(id: 4, name: 'Nephrology Cairo', memberCount: 40),
            ],
          ),
        ),
        '',
        '',
        false,
      ),
    );
    final calls = <String>[];
    await _pump(
      tester,
      BlocProvider<TrendingCubit>.value(
        value: trending,
        child: SizedBox(
          width: 300,
          child: DesktopCommunitySideColumn(
            myGroups: groups,
            savedCount: '2',
            onOpenTrend: (q) => calls.add('trend $q'),
            onOpenGroup: (g) => calls.add('group ${g.id}'),
            onBrowseGroups: () => calls.add('browse'),
            onOpenSaved: () => calls.add('saved'),
          ),
        ),
      ),
    );
    // Already loaded / first visit: both lists are fetched once.
    expect(trending.loads, 1);
    expect(groups.loads, 0);

    expect(find.text('#AKI'), findsOneWidget);
    expect(find.text('#Dialysis'), findsOneWidget);
    expect(find.text('#'), findsNothing);
    expect(find.text('40 members'), findsOneWidget);
    expect(find.text('2 Saved'), findsOneWidget);

    await tester.tap(find.text('#AKI'));
    await tester.tap(find.text('Nephrology Cairo'));
    await tester.tap(find.text('Browse'));
    await tester.tap(find.text('Open'));
    expect(calls, ['trend #AKI', 'group 4', 'browse', 'saved']);
  });

  testWidgets('feed list end inset is desktop only', (tester) async {
    late double phone;
    late double desktop;
    await tester.pumpWidget(
      Column(
        children: [
          Builder(
            builder: (context) {
              phone = CommunityChromeScope.endInsetOf(context);
              return const SizedBox();
            },
          ),
          CommunityChromeScope(
            scrollTopInset: 0,
            scrollEndInset: DesktopCommunityLayout.scrollbarGutter,
            child: Builder(
              builder: (context) {
                desktop = CommunityChromeScope.endInsetOf(context);
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
    expect(phone, 0);
    expect(desktop, DesktopCommunityLayout.scrollbarGutter);
    expect(DesktopCommunityLayout.scrollbarGutter, greaterThan(0));
  });
}
