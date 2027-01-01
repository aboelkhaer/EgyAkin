import 'package:dartz/dartz.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/authentication/presentation/widgets/new_look/nl_register_fields.dart';
import 'package:flutter_test/flutter_test.dart';

class _NoRepo implements ResetPasswordRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _ok = ResetPasswordModelResponse(success: true);

class _Send extends SendEmailForResetPasswordUsecase {
  _Send() : super(_NoRepo());
  final sent = <String>[];
  String? fail;

  @override
  Future<Either<Failure, ResetPasswordModelResponse>> execute(
    String email,
  ) async {
    sent.add(email);
    if (fail != null) return Left(Failure(422, fail!));
    return const Right(_ok);
  }
}

class _Verify extends VerifyOTPForResetPasswordUsecase {
  _Verify() : super(_NoRepo());
  final otps = <String>[];

  @override
  Future<Either<Failure, ResetPasswordModelResponse>> execute(
    VerifyOTPForResetPasswordUseCaseInput input,
  ) async {
    otps.add(input.otp);
    return const Right(
      ResetPasswordModelResponse(success: true, resetToken: 'proof'),
    );
  }
}

class _Change extends ChangePasswordForResetPasswordUsecase {
  _Change() : super(_NoRepo());
  static String? sentToken;

  @override
  Future<Either<Failure, ResetPasswordModelResponse>> execute(
    ChangePasswordForResetPasswordUseCaseInput input,
  ) async {
    sentToken = input.resetToken;
    return const Right(_ok);
  }
}

Finder _input(String key) => find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.byType(EditableText),
    );

Future<(ResetPasswordCubit, _Send, _Verify)> _pump(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  bool dark = false,
  bool rtl = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final send = _Send();
  final verify = _Verify();
  final cubit = ResetPasswordCubit(send, verify, _Change());
  final theme = ThemeBloc();
  if (dark) theme.emit(ThemeLoaded(themeMode: ThemeMode.dark, isDarkMode: true));
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>.value(value: theme),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        BlocProvider<ResetPasswordCubit>.value(value: cubit),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          home: Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: const ResetPasswordScreen(),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return (cubit, send, verify);
}

/// Stops the resend countdown so no timer outlives the test.
Future<void> _close(WidgetTester tester, ResetPasswordCubit cubit) async {
  await tester.pumpWidget(const SizedBox());
  await cubit.close();
}

void main() {
  testWidgets('the new password goes with the proof of the code', (
    tester,
  ) async {
    _Change.sentToken = null;
    final cubit = ResetPasswordCubit(_Send(), _Verify(), _Change());
    await tester.pumpWidget(
      MaterialApp(
        home: Column(
          children: [
            Form(key: cubit.secondStepFormKey, child: const SizedBox()),
            Form(key: cubit.thirdStepFormKey, child: const SizedBox()),
          ],
        ),
      ),
    );
    await cubit.verifyOTP();
    await cubit.changePassword(null);
    expect(_Change.sentToken, 'proof');
    // Another e-mail starts over.
    cubit.backToSetEmail();
    await cubit.changePassword(null);
    expect(_Change.sentToken, isNull);
    await _close(tester, cubit);
  });

  for (final (name, size) in const [
    ('phone', Size(390, 844)),
    ('tablet', Size(768, 1024)),
    ('web', Size(1280, 800)),
  ]) {
    for (final dark in [false, true]) {
      testWidgets('step 1 builds on $name, ${dark ? 'dark' : 'light'}', (
        tester,
      ) async {
        final (cubit, _, _) = await _pump(
          tester,
          size: size,
          dark: dark,
          rtl: dark,
        );
        expect(find.byType(NLStepIndicator), findsOneWidget);
        expect(find.text(AppStrings.nlStep1Of3Email), findsOneWidget);
        expect(find.byKey(const ValueKey('nl-reset-email')), findsOneWidget);
        expect(find.byType(NLGridPanel), findsOneWidget);
        expect(tester.takeException(), isNull);
        await _close(tester, cubit);
      });
    }
  }

  testWidgets('a bad email is not sent', (tester) async {
    final (cubit, send, _) = await _pump(tester);
    // Empty: off, and it names what it waits for.
    expect(find.text('Still needed: Email'), findsOneWidget);
    await tester.enterText(_input('nl-reset-email'), 'not-an-email');
    await tester.pump();
    expect(find.textContaining('Still needed'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('nl-reset-button')));
    await tester.pump();
    expect(send.sent, isEmpty);
    expect(cubit.currentStep, 0);
    await _close(tester, cubit);
  });

  testWidgets('email, then code, then the new password with live rules', (
    tester,
  ) async {
    final (cubit, send, verify) = await _pump(tester);
    await tester.enterText(_input('nl-reset-email'), 'doc@example.com');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('nl-reset-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(send.sent, ['doc@example.com']);
    expect(find.text(AppStrings.nlStep2Of3Code), findsOneWidget);
    expect(find.text('doc@example.com'), findsOneWidget);
    expect(find.textContaining(AppStrings.nlResendCodeIn), findsOneWidget);

    // Until the four digits are in, Confirm is off.
    expect(find.text('Still needed: Code'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nl-reset-button')));
    await tester.pump();
    expect(verify.otps, isEmpty);

    final boxes = find.descendant(
      of: find.byType(OTPRow),
      matching: find.byType(EditableText),
    );
    expect(boxes, findsNWidgets(4));
    for (var i = 0; i < 4; i++) {
      await tester.enterText(boxes.at(i), '​${i + 1}');
      await tester.pump();
    }
    // The fourth digit goes on by itself.
    await tester.pump(const Duration(milliseconds: 400));
    expect(verify.otps, ['1234']);
    expect(find.text(AppStrings.nlStep3Of3Password), findsOneWidget);
    expect(find.text('Still needed: New password'), findsOneWidget);

    await tester.enterText(_input('nl-reset-new-password'), 'Abcdefg1!');
    await tester.pump();
    // The four rules, and the icon of the button.
    expect(find.byIcon(Icons.check_rounded), findsNWidgets(5));
    expect(find.textContaining('Still needed'), findsNothing);
    await _close(tester, cubit);
  });

  testWidgets('change email goes back to step 1', (tester) async {
    final (cubit, _, _) = await _pump(tester);
    await tester.enterText(_input('nl-reset-email'), 'doc@example.com');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('nl-reset-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const ValueKey('nl-reset-change-email')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(cubit.currentStep, 0);
    expect(find.text(AppStrings.nlStep1Of3Email), findsOneWidget);
    await _close(tester, cubit);
  });

  testWidgets('a server error shows under the form, not in a snackbar', (
    tester,
  ) async {
    final (cubit, send, _) = await _pump(tester);
    send.fail = 'No account with this email';
    await tester.enterText(_input('nl-reset-email'), 'doc@example.com');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('nl-reset-button')));
    await tester.pump();
    expect(find.byKey(const ValueKey('nl-reset-error')), findsOneWidget);
    expect(find.text('No account with this email'), findsOneWidget);
    expect(cubit.currentStep, 0);
    await _close(tester, cubit);
  });

  group('account password rules', () {
    testWidgets('8 characters, uppercase, number, special', (tester) async {
      late List<NLRule> weak;
      late List<NLRule> seven;
      late List<NLRule> strong;
      await tester.pumpWidget(
        BlocProvider<LocalizationBloc>(
          create: (_) => LocalizationBloc(),
          child: MaterialApp(
          home: Builder(
            builder: (context) {
              weak = nlAccountPasswordRules(context, 'abc');
              seven = nlAccountPasswordRules(context, 'Abcd1!x');
              strong = nlAccountPasswordRules(context, 'Abcde1!x');
              return const SizedBox();
            },
          ),
        ),
        ),
      );
      expect(weak, hasLength(4));
      expect(weak.map((r) => r.met), everyElement(isFalse));
      expect(seven.first.met, isFalse);
      expect(seven.skip(1).map((r) => r.met), everyElement(isTrue));
      expect(strong.map((r) => r.met), everyElement(isTrue));
      expect(strong.first.label, contains('8'));
    });
  });
}
