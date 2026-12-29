import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/models/trending_topic_ui.dart';
import 'package:egy_akin/features/community/presentation/widgets/community_tabs/widgets/trending_list.dart';
import 'package:flutter_test/flutter_test.dart';

List<TrendingTopicUi> _topics(int count) => [
  for (var i = 1; i <= count; i++)
    TrendingTopicUi(
      rank: i,
      tag: i == 3 ? '#صحة_الكلى' : '#Diabetic_Kidney_Disease_$i',
      postsCount: count - i,
    ),
];

void main() {
  for (final (width, dark, rtl) in [
    (390.0, false, false),
    (320.0, true, true),
  ]) {
    for (final count in [1, 2, 3, 8]) {
      testWidgets('$count trending topics on a $width phone', (tester) async {
        tester.view.physicalSize = Size(width, 1400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final controller = ScrollController();
        addTearDown(controller.dispose);
        final topics = _topics(count);
        final opened = <String>[];
        await tester.pumpWidget(
          BlocProvider<LocalizationBloc>(
            create: (_) => LocalizationBloc(),
            child: MaterialApp(
              builder: (context, child) => Directionality(
                textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                child: child!,
              ),
              home: NewLookTheme(
                isDark: dark,
                child: Scaffold(
                  body: TrendingList(
                    topics: topics,
                    onOpen: opened.add,
                    controller: controller,
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(controller.hasClients, isTrue);
        for (final topic in topics) {
          await tester.tap(find.byKey(ValueKey('trend-${topic.rank}')));
        }
        expect(opened, [for (final topic in topics) topic.tag]);
      });
    }
  }
}
