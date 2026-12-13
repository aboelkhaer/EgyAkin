import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/all_groups_in_community/presentation/widgets/desktop_groups_grid.dart';
import 'package:flutter_test/flutter_test.dart';

final _widths = ValueVariant<double>({652, 1000, 1440});

void main() {
  testWidgets('desktop groups grid: cards, open and join', (tester) async {
    tester.view.physicalSize = Size(_widths.currentValue!, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final opened = <int?>[];
    final joined = <int?>[];
    final groups = [
      for (var i = 1; i <= 7; i++)
        GroupModel(
          id: i,
          name: 'Group $i',
          memberCount: i * 3,
          description: 'Renal cases and journal club',
          privacy: i.isEven ? 'private' : 'public',
          userStatus: i == 1 ? 'joined' : null,
        ),
    ];

    await tester.pumpWidget(
      BlocProvider<LocalizationBloc>(
        create: (_) => LocalizationBloc(),
        child: MaterialApp(
          home: Scaffold(
            body: DesktopGroupsGrid(
              groups: groups,
              isLoadingMore: false,
              scrollController: null,
              accentFor: (_) => Colors.teal,
              joinLabel: (g) => g.userStatus == 'joined' ? 'Joined' : 'Join',
              canJoin: (g) => g.userStatus != 'joined',
              onOpen: (g) => opened.add(g.id),
              onJoin: (g) => joined.add(g.id),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // More than one card per row.
    final first = tester.getTopLeft(find.byKey(const ValueKey('group-card-1')));
    final second =
        tester.getTopLeft(find.byKey(const ValueKey('group-card-2')));
    expect(second.dy, first.dy);
    expect(find.text('Joined'), findsOneWidget);
    expect(find.byKey(const ValueKey('group-join-1')), findsNothing);

    await tester.tap(find.text('Group 1'));
    expect(opened, [1]);
    await tester.tap(find.byKey(const ValueKey('group-join-2')));
    expect(joined, [2]);
  }, variant: _widths);
}
