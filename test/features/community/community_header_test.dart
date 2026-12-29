import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/presentation/widgets/community_header.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (width, dark, rtl, back) in [
    (390.0, false, false, false),
    (320.0, true, true, true),
  ]) {
    testWidgets('Community header on a $width phone', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = TabController(length: 3, vsync: tester);
      addTearDown(controller.dispose);
      final taps = <Object>[];
      await tester.pumpWidget(
        BlocProvider<LocalizationBloc>(
          create: (_) => LocalizationBloc(),
          child: MaterialApp(
            builder: (context, child) => Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: child!,
            ),
            home: Scaffold(
              body: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: CommunityHeader(
                      isDark: dark,
                      controller: controller,
                      onSearch: () => taps.add('search'),
                      onTabTap: taps.add,
                      onBack: back ? () => taps.add('back') : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('community-search')));
      await tester.tap(find.byType(Tab).at(1));
      if (back) await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      expect(controller.index, 1);
      expect(taps, ['search', 1, if (back) 'back']);
    });
  }
}
