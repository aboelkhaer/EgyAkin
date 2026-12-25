import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

final _widths = ValueVariant<double>({652, 1000, 1440});

class _F1 extends Fake implements CreatePostWithImageInCommunityUsecase {}

class _F2 extends Fake implements CreatePostWithTextInCommunityUsecase {}

class _F3 extends Fake implements EditPostWithImageInCommunityUsecase {}

class _F4 extends Fake implements EditPostWithTextInCommunityUsecase {}

void main() {
  Future<CreatePostInCommunityCubit> pump(WidgetTester tester) async {
    tester.view.physicalSize = Size(_widths.currentValue!, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = CreatePostInCommunityCubit(_F1(), _F2(), _F3(), _F4());
    addTearDown(cubit.close);
    await tester.pumpWidget(
      DesktopShellScope(
        active: true,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
            BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
            BlocProvider<CreatePostInCommunityCubit>.value(value: cubit),
          ],
          child: ScreenUtilInit(
            designSize: responsiveDesignSize(Size(_widths.currentValue!, 1000)),
            builder: (_, __) => const MaterialApp(
              home: CreatePostInCommunityScreen(
                currentDoctorModel: DoctorModel(
                  id: 7,
                  firstName: 'Sara',
                  lastName: 'Elhosary',
                ),
                homeDataModel: HomeModelResponse(verified: true),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    return cubit;
  }

  testWidgets('composer: text reaches the cubit and is counted', (
    tester,
  ) async {
    final cubit = await pump(tester);
    expect(find.textContaining('Sara'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('composer-text')),
      'AKI case',
    );
    await tester.pump();
    expect(cubit.postContent, 'AKI case');
    expect(find.text('8 / 3000'), findsOneWidget);

    // Publish follows the words, a blank of the same length included.
    AppButton publish() => tester.widget<AppButton>(
      find.byKey(const ValueKey('composer-submit')),
    );
    expect(publish().onPressed, isNotNull);
    await tester.enterText(find.byKey(const ValueKey('composer-text')), 'a');
    await tester.pump();
    await tester.enterText(find.byKey(const ValueKey('composer-text')), ' ');
    await tester.pump();
    expect(publish().onPressed, isNull);
    expect(find.text('Still needed: Text or a photo'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('composer-text')), 'b');
    await tester.pump();
    expect(publish().onPressed, isNotNull);
  }, variant: _widths);

  testWidgets('a poll is made in a dialog and replaces the photo tools', (
    tester,
  ) async {
    await pump(tester);
    expect(find.byKey(const ValueKey('composer-gallery')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('composer-poll')));
    await tester.pumpAndSettle();

    // Two options to start; one more can be added.
    expect(find.byKey(const ValueKey('poll-option-1')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('poll-add-option')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('poll-option-2')), findsOneWidget);

    // Empty options don't submit; the question is optional.
    expect(
      find.text('Still needed: Option 1, Option 2, Option 3'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('poll-submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('poll-submit')), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('poll-question')),
      'Which diuretic?',
    );
    for (var i = 0; i < 3; i++) {
      await tester.enterText(
        find.byKey(ValueKey('poll-option-$i')),
        'Choice $i',
      );
    }
    await tester.pump();
    expect(find.textContaining('Still needed: Option'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('poll-submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('poll-submit')), findsNothing);
    expect(find.text('Which diuretic?'), findsOneWidget);
    expect(find.text('Choice 2'), findsOneWidget);
    // The photo button stays in its place, switched off.
    expect(
      tester
          .widget<AppButton>(find.byKey(const ValueKey('composer-gallery')))
          .onPressed,
      isNull,
    );
  }, variant: _widths);
}
