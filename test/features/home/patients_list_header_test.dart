import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/desktop/desktop_patients_list.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/patients_list_header.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  required double width,
  double text = 1,
  bool rtl = false,
}) async {
  final size = Size(width, 800);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    BlocProvider<LocalizationBloc>(
      create: (_) => LocalizationBloc(),
      child: ScreenUtilInit(
        designSize: responsiveDesignSize(size),
        builder: (_, __) => MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(text)),
            child: Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: child!,
            ),
          ),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(children: [child]),
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _header(
  String title,
  List<String> actions, {
  String sort = 'Sort',
  String by = 'Last Updated',
  String filter = 'Filter',
  VoidCallback? onTap,
  bool isDark = false,
}) => PatientsListHeader(
  title: title,
  isDark: isDark,
  count: 128,
  actions: [
    for (final a in actions)
      PatientsListAction(
        label: a,
        icon: Icons.download_rounded,
        onTap: onTap ?? () {},
      ),
  ],
  sort: PatientsListAction(
    key: const ValueKey('sort'),
    label: sort,
    value: by,
    icon: Icons.swap_vert_rounded,
    look: PatientsActionLook.select,
    onTap: onTap ?? () {},
  ),
  filter: PatientsListAction(
    key: const ValueKey('filter'),
    label: filter,
    icon: Icons.tune_rounded,
    look: PatientsActionLook.primary,
    badge: 3,
    onTap: onTap ?? () {},
  ),
);

final _title = find.byKey(const ValueKey('patients-list-title'));
final _sort = find.byKey(const ValueKey('sort'));
final _filter = find.byKey(const ValueKey('filter'));

void main() {
  for (final (name, title, actions, sort, by, filter, rtl) in [
    (
      'English',
      'Filtered · My patients',
      ['Clear', 'Download', 'SPSS'],
      'Sort',
      'Last Updated',
      'Filter',
      false,
    ),
    (
      'Arabic',
      'تمت التصفية · مرضاي',
      ['مسح', 'تحميل', 'SPSS'],
      'ترتيب',
      'آخر تحديث',
      'تصفية',
      true,
    ),
  ]) {
    for (final (width, text) in [(390.0, 1.0), (320.0, 1.0), (320.0, 1.6)]) {
      testWidgets('$name with a filter on, $width wide, text x$text', (
        tester,
      ) async {
        await _pump(
          tester,
          _header(title, actions, sort: sort, by: by, filter: filter),
          width: width,
          text: text,
          rtl: rtl,
        );
        expect(tester.takeException(), isNull);
        final heading = tester.getRect(_title);
        final line = tester.renderObject<RenderParagraph>(
          find.descendant(of: _title, matching: find.byType(RichText)),
        );
        // Never a narrow column beside the actions.
        if (line.didExceedMaxLines) {
          final count = tester.getRect(find.text('128'));
          expect(heading.width + count.width, greaterThan((width - 32) * .8));
        }
        final sortBox = tester.getRect(_sort);
        final filterBox = tester.getRect(_filter);
        expect(sortBox.top, filterBox.top);
        expect(sortBox.height, filterBox.height);
        expect(sortBox.left < filterBox.left, !rtl);
        for (final a in actions) {
          final action = tester.getRect(find.text(a));
          expect(action.bottom, lessThanOrEqualTo(sortBox.top), reason: a);
          expect(action.left, greaterThanOrEqualTo(0));
          expect(action.right, lessThanOrEqualTo(width));
        }
        expect(sortBox.top, greaterThanOrEqualTo(heading.bottom));
      });
    }
  }

  testWidgets('without a filter download stays beside the title', (
    tester,
  ) async {
    var taps = 0;
    await _pump(
      tester,
      _header('Mine', ['Download'], onTap: () => taps++),
      width: 390,
    );
    expect(find.text('128'), findsOneWidget);
    expect(
      tester.getCenter(find.text('Download')).dy,
      closeTo(tester.getCenter(_title).dy, 2),
    );
    await tester.tap(find.text('Download'));
    await tester.tap(_sort);
    await tester.tap(_filter);
    expect(taps, 3);
  });

  testWidgets('a dark header with nothing to sort shows only the title', (
    tester,
  ) async {
    await _pump(
      tester,
      const PatientsListHeader(title: 'My patients', isDark: true, count: 0),
      width: 320,
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(PatientsListAction), findsNothing);
  });

  testWidgets('filter chips keep Clear on screen', (tester) async {
    var cleared = 0;
    var removed = 0;
    await _pump(
      tester,
      PatientsFilterChips(
        isDark: true,
        clearLabel: 'Clear',
        onClear: () => cleared++,
        chips: [
          for (var i = 0; i < 4; i++)
            DesktopFilterChipData(
              label: 'Outcome $i: Pending',
              onRemove: () => removed++,
            ),
        ],
      ),
      width: 320,
      text: 1.6,
    );
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.text('Clear')).right, lessThanOrEqualTo(320));
    await tester.tap(find.text('Clear'));
    await tester.tap(find.text('Outcome 0: Pending'));
    expect(cleared, 1);
    expect(removed, 1);
  });

  testWidgets('a long section title leaves its action on the screen', (
    tester,
  ) async {
    await _pump(
      tester,
      HomeSectionHeader(
        title: 'Patients waiting for their outcome this week',
        badgeCount: 128,
        actionLabel: 'View all',
        onAction: () {},
        isDark: false,
      ),
      width: 320,
      text: 1.6,
    );
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.text('View all')).right, lessThanOrEqualTo(320));
  });
}
