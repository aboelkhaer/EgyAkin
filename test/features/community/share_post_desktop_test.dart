import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/responsive/responsive_design_size.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/presentation/widgets/share_post_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('share opens a centred dialog on desktop', (tester) async {
    tester.view.physicalSize = const Size(1300, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      DesktopShellScope(
        active: true,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
            BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          ],
          child: ScreenUtilInit(
            designSize: responsiveDesignSize(const Size(1300, 900)),
            builder: (_, __) => MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: TextButton(
                    onPressed: () => showSharePostSheet(
                      context: context,
                      feed: const PostCommunityModel(id: 3, content: 'Case'),
                    ),
                    child: const Text('share'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('share'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    final dialog = tester.getRect(
      find.byWidgetPredicate((w) => w is Material && w.elevation == 12),
    );
    expect(dialog.width, lessThanOrEqualTo(460));
    expect(dialog.center.dx, closeTo(650, 1));
  });
}
