import 'package:dartz/dartz.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/authentication/domain/usecases/sign_in_with_apple_usecase.dart';
import 'package:egy_akin/features/authentication/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoRepo implements AuthenticationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Finder _input(String key) => find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.byType(EditableText),
    );

String _text(WidgetTester tester, String key) =>
    tester.widget<EditableText>(_input(key)).controller.text;

void main() {
  /// The sign-in page over a stand-in reset page that answers with [answer].
  Future<(AuthenticationCubit, List<Object?>)> pump(
    WidgetTester tester,
    Object? answer,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = AuthenticationCubit(
      SignInUsecase(_NoRepo()),
      RegisterUsecase(_NoRepo()),
      SignInWithGoogleUsecase(_NoRepo()),
      SignInWithAppleUsecase(_NoRepo()),
    );
    addTearDown(cubit.close);
    final sent = <Object?>[];
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          BlocProvider<AuthenticationCubit>.value(value: cubit),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            home: const SignInScreen(),
            onGenerateRoute: (settings) {
              sent.add(settings.arguments);
              return MaterialPageRoute(
                settings: settings,
                builder: (context) => TextButton(
                  onPressed: () => Navigator.of(context).pop(answer),
                  child: const Text('back'),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    return (cubit, sent);
  }

  Future<void> visitReset(WidgetTester tester) async {
    await tester.enterText(_input('nl-signin-email'), ' doc+a@example.com');
    await tester.enterText(_input('nl-signin-password'), 'wrong');
    await tester.tap(find.text(AppStrings.nlForgotIt));
    await tester.pumpAndSettle();
    await tester.tap(find.text('back'));
    await tester.pumpAndSettle();
  }

  testWidgets('the e-mail goes to reset and comes back with the new password',
      (tester) async {
    final (cubit, sent) = await pump(
      tester,
      const ResetPasswordResult('other@example.com', changed: true),
    );
    await visitReset(tester);
    expect(sent, ['doc+a@example.com']);
    expect(_text(tester, 'nl-signin-email'), 'other@example.com');
    expect(cubit.signInEmail, 'other@example.com');
    // The old, wrong password is not sent again.
    expect(_text(tester, 'nl-signin-password'), '');
    expect(cubit.signInPassword, '');
  });

  testWidgets('coming back without a new password keeps what was typed',
      (tester) async {
    final (cubit, _) = await pump(tester, null);
    await visitReset(tester);
    expect(cubit.signInEmail, ' doc+a@example.com');
    expect(cubit.signInPassword, 'wrong');
  });
}
