import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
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
    ScreenUtilInit(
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
  );
}

Widget _header(String title, List<String> actions, [VoidCallback? onTap]) =>
    PatientsListHeader(
      title: title,
      isDark: false,
      actions: [
        for (final a in actions)
          PatientsListAction(
            label: a,
            icon: Icons.sort_rounded,
            color: Colors.red,
            onTap: onTap ?? () {},
          ),
      ],
    );

final _title = find.byKey(const ValueKey('patients-list-title'));

void main() {
  for (final (name, title, actions, rtl) in [
    (
      'English',
      'Filtered · My patients (128)',
      ['Clear', 'Download', 'SPSS', 'Sort', 'Filter'],
      false,
    ),
    (
      'Arabic',
      'تمت التصفية · مرضاي (128)',
      ['مسح', 'تحميل', 'SPSS', 'ترتيب', 'تصفية'],
      true,
    ),
  ]) {
    for (final (width, text) in [(390.0, 1.0), (320.0, 1.0), (320.0, 1.6)]) {
      testWidgets('$name with a filter on, $width wide, text x$text', (
        tester,
      ) async {
        await _pump(
          tester,
          _header(title, actions),
          width: width,
          text: text,
          rtl: rtl,
        );
        expect(tester.takeException(), isNull);
        final heading = tester.getRect(_title);
        final line = tester.renderObject<RenderParagraph>(
          find.descendant(of: _title, matching: find.byType(RichText)),
        );
        // One line where it fits, never a narrow column beside the actions.
        expect(
          line.getMaxIntrinsicWidth(double.infinity) <= width - 32
              ? heading.height
              : heading.height / 2,
          lessThan(12 * text * 2),
        );
        for (final a in actions) {
          final action = tester.getRect(find.text(a));
          expect(action.top, greaterThanOrEqualTo(heading.bottom), reason: a);
          expect(action.left, greaterThanOrEqualTo(0));
          expect(action.right, lessThanOrEqualTo(width));
        }
      });
    }
  }

  testWidgets('without a filter the actions stay beside the title', (
    tester,
  ) async {
    var taps = 0;
    await _pump(
      tester,
      _header('Mine (12)', ['Sort', 'Filter'], () => taps++),
      width: 390,
    );
    expect(
      tester.getCenter(find.text('Filter')).dy,
      closeTo(tester.getCenter(_title).dy, 1),
    );
    await tester.tap(find.text('Filter'));
    expect(taps, 1);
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
    expect(
      tester.getRect(find.text('View all')).right,
      lessThanOrEqualTo(320),
    );
  });
}
