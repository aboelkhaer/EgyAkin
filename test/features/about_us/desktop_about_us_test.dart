import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/about_us/presentation/widgets/desktop/desktop_about_us.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

const _features = <AboutFeature>[
  (icon: Icons.folder_shared_outlined, title: 'Patient data', desc: 'Records'),
  (icon: Icons.calculate_outlined, title: 'GFR', desc: 'Every reading'),
  (icon: Icons.timeline_outlined, title: 'Readings', desc: 'Over time'),
  (icon: Icons.groups_outlined, title: 'Community', desc: 'Posts and groups'),
];

Future<List<String>> _pump(WidgetTester tester, {bool darkRtl = false}) async {
  final opened = <String>[];
  await pumpDesktop(
    tester,
    DesktopAboutUs(features: _features, onOpenUrl: opened.add),
    dark: darkRtl,
    rtl: darkRtl,
  );
  return opened;
}

void main() {
  testWidgets('features sit in a grid, several to a row', (tester) async {
    await _pump(tester);
    final first = tester.getTopLeft(find.text('Patient data'));
    final second = tester.getTopLeft(find.text('GFR'));
    expect(second.dy, first.dy);
    expect(second.dx, greaterThan(first.dx));
    expect(find.byType(AppBar), findsNothing);
    expect(find.text(AppStrings.settingsAndMore), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('links and developer emails open', (tester) async {
    final opened = await _pump(tester);
    for (final key in [
      'about-dev-1',
      'about-privacy',
      'about-email',
      'about-website',
    ]) {
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.tap(find.byKey(ValueKey(key)));
    }
    expect(opened, [
      'mailto:mohamedco215@gmail.com',
      'https://egyakin.com/policy',
      'mailto:${AppStrings.contactUsSupportEmail}',
      AppStrings.contactUsWebsiteUrl,
    ]);
  }, variant: desktopWidths);

  testWidgets('dark RTL builds', (tester) async {
    await _pump(tester, darkRtl: true);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);
}
