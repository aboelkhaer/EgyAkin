import 'package:dartz/dartz.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

class _ChangePassword implements ChangePasswordUsecase {
  final sent = <(String, String)>[];
  String? fail;

  @override
  Future<Either<Failure, ChangePasswordModelResponse>> execute(
    ChangePasswordUsecaseInput input,
  ) async {
    sent.add((input.oldPassword, input.newPassword));
    if (fail != null) return Left(Failure(422, fail!));
    return const Right(ChangePasswordModelResponse(message: 'Changed'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Finder _input(String key) => find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.byType(EditableText),
    );

Future<_ChangePassword> _pump(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  bool dark = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final usecase = _ChangePassword();
  final cubit = ChangePasswordCubit(usecase);
  addTearDown(cubit.close);
  final theme = ThemeBloc();
  if (dark) {
    theme.emit(ThemeLoaded(themeMode: ThemeMode.dark, isDarkMode: true));
  }
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>.value(value: theme),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        BlocProvider<ChangePasswordCubit>.value(value: cubit),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          navigatorKey: navigatorKey,
          home: const ChangePasswordScreen(),
        ),
      ),
    ),
  );
  await tester.pump();
  return usecase;
}

void main() {
  for (final (name, size) in const [
    ('phone', Size(390, 844)),
    ('tablet', Size(768, 1024)),
  ]) {
    for (final dark in [false, true]) {
      testWidgets('builds on $name, ${dark ? 'dark' : 'light'}', (
        tester,
      ) async {
        await _pump(tester, size: size, dark: dark);
        expect(find.byType(NLPageScaffold), findsOneWidget);
        expect(find.byKey(const ValueKey('old-password')), findsOneWidget);
        expect(find.byKey(const ValueKey('new-password')), findsOneWidget);
        expect(find.byType(NLPasswordRules), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('rules tick as the new password grows; Save sends both', (
    tester,
  ) async {
    final usecase = await _pump(tester);
    expect(
      find.text('Still needed: Current password, New password'),
      findsOneWidget,
    );
    await tester.enterText(_input('old-password'), 'Old@pass12');
    await tester.pump();
    expect(find.text('Still needed: New password'), findsOneWidget);
    await tester.enterText(_input('new-password'), 'New@pass34');
    await tester.pump();
    expect(find.textContaining('Still needed'), findsNothing);
    // Four ticked rules; the fifth tick is the icon of the Save button.
    final save = find.byKey(const ValueKey('change-password-save'));
    expect(find.byIcon(Icons.check_rounded), findsNWidgets(5));
    expect(
      find.descendant(of: save, matching: find.byIcon(Icons.check_rounded)),
      findsOneWidget,
    );
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pump();
    expect(usecase.sent, [('Old@pass12', 'New@pass34')]);
  });

  testWidgets('an old weak password can be changed, a new weak one is refused', (
    tester,
  ) async {
    final usecase = await _pump(tester);
    await tester.enterText(_input('old-password'), 'abc123');
    await tester.enterText(_input('new-password'), 'Abc12!');
    await tester.pump();
    final save = find.byKey(const ValueKey('change-password-save'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(usecase.sent, isEmpty);
    expect(find.textContaining('at least 8 characters'), findsOneWidget);
    await tester.enterText(_input('new-password'), 'Abcdef1!');
    await tester.pump();
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pump();
    expect(usecase.sent, [('abc123', 'Abcdef1!')]);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('a server error shows under the form', (tester) async {
    final usecase = await _pump(tester);
    usecase.fail = 'The current password is wrong';
    await tester.enterText(_input('old-password'), 'Old@pass12');
    await tester.enterText(_input('new-password'), 'New@pass34');
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(const ValueKey('change-password-save')),
    );
    await tester.tap(find.byKey(const ValueKey('change-password-save')));
    await tester.pump();
    await tester.pump();
    expect(
      find.byKey(const ValueKey('change-password-error')),
      findsOneWidget,
    );
    expect(find.text('The current password is wrong'), findsOneWidget);
  });
}
