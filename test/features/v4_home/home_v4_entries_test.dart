import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/data/models/home_dashboard_fake_data.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_tools_section.dart';
import 'package:egy_akin/features/v4_home/home_v4_entries.dart';
import 'package:flutter_test/flutter_test.dart';

class _Look {
  const _Look(this.width, {this.dark = false, this.rtl = false});
  final double width;
  final bool dark;
  final bool rtl;

  @override
  String toString() =>
      '${width.toInt()}${dark ? ' dark' : ''}${rtl ? ' rtl' : ''}';
}

final _looks = ValueVariant<_Look>({
  const _Look(390),
  const _Look(390, dark: true, rtl: true),
  const _Look(1280),
  const _Look(1280, dark: true),
});

Future<void> _pump(
  WidgetTester tester,
  Widget Function(BuildContext) child,
) async {
  final look = _looks.currentValue!;
  tester.view.physicalSize = Size(look.width, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          theme: ThemeData(
            brightness: look.dark ? Brightness.dark : Brightness.light,
          ),
          builder: (context, c) => Directionality(
            textDirection: look.rtl ? TextDirection.rtl : TextDirection.ltr,
            child: c!,
          ),
          home: Scaffold(
            body: NewLookTheme(
              isDark: look.dark,
              child: SingleChildScrollView(child: Builder(builder: child)),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

const _home = HomeModelResponse(scoreValue: '1');

void main() {
  testWidgets('v3: Tools section unchanged, no v4 entries', (tester) async {
    await _pump(
      tester,
      (_) => const HomeToolsSection(
        isDark: false,
        tools: HomeDashboardFakeData.tools,
        currentDoctorModel: DoctorModel(),
        homeDataModel: _home,
      ),
    );
    expect(find.byType(Row).evaluate().length, greaterThanOrEqualTo(1));
    expect(
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('home-entry-'),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  }, variant: _looks);

  testWidgets(
    'v4: entries added under Tools, count badge, tap tracks and opens',
    (tester) async {
      final opened = <String>[];
      await _pump(
        tester,
        (context) => HomeToolsSection(
          isDark: _looks.currentValue!.dark,
          tools: HomeDashboardFakeData.tools,
          currentDoctorModel: const DoctorModel(),
          homeDataModel: _home,
          extraEntries: homeV4Entries(
            context,
            onFindPatient: () => opened.add('find'),
            onFollowUpDue: () => opened.add('follow'),
            followUpDueCount: 3,
            onMyRegistries: () => opened.add('registries'),
            onResearch: () => opened.add('research'),
            researchHint: 'Join first',
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      for (final k in [
        'find_patient',
        'my_registries',
        'follow_up_due',
        'research',
      ]) {
        expect(find.byKey(ValueKey('home-entry-$k')), findsOneWidget);
      }
      expect(find.text('3'), findsOneWidget);
      expect(find.text('Join first'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('home-entry-find_patient')));
      await tester.tap(find.byKey(const ValueKey('home-entry-follow_up_due')));
      expect(opened, ['find', 'follow']);
    },
    variant: _looks,
  );

  testWidgets('entries without a screen yet are left out', (tester) async {
    await _pump(
      tester,
      (context) => DesktopHomeToolsRow(
        entries: homeV4Entries(context, onFindPatient: () {}),
      ),
    );
    expect(
      find.byKey(const ValueKey('home-entry-find_patient')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('home-entry-research')), findsNothing);
    expect(
      find.byKey(const ValueKey('home-entry-my_registries')),
      findsNothing,
    );
  }, variant: _looks);

  testWidgets('desktop row shows count and opens', (tester) async {
    var follow = 0;
    await _pump(
      tester,
      (context) => DesktopHomeToolsRow(
        entries: homeV4Entries(
          context,
          onFindPatient: () {},
          onFollowUpDue: () => follow++,
          followUpDueCount: 120,
        ),
      ),
    );
    expect(find.text('99+'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('home-entry-follow_up_due')));
    expect(follow, 1);
    expect(tester.takeException(), isNull);
  }, variant: _looks);

  testWidgets('desktop row: four entries share one row when they fit', (
    tester,
  ) async {
    await _pump(
      tester,
      (context) => DesktopHomeToolsRow(
        entries: homeV4Entries(
          context,
          onFindPatient: () {},
          onMyRegistries: () {},
          onFollowUpDue: () {},
          onResearch: () {},
        ),
      ),
    );
    final tops = {
      for (final k in const [
        'find_patient',
        'my_registries',
        'follow_up_due',
        'research',
      ])
        tester.getRect(find.byKey(ValueKey('home-entry-$k'))).top,
    };
    final wide = _looks.currentValue!.width >= 900;
    // 1280: one row. 390: each would be under 170px, so they wrap.
    expect(tops.length, wide ? 1 : greaterThan(1));
    expect(tester.takeException(), isNull);
  }, variant: _looks);
}
