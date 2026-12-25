import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/email_verification/presentation/widgets/verify_email_dialog.dart';
import 'package:flutter_test/flutter_test.dart';

class _Usecase implements SendEmailForVerificationUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _OtpUsecase implements SendOTPForEmailVerificationUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Sends nothing; counts what the page asks for.
class _Cubit extends EmailVerificationCubit {
  _Cubit() : super(_Usecase(), _OtpUsecase());

  int sends = 0;
  int confirms = 0;

  @override
  void initializeLifecycleObserver() {}

  @override
  Future<void> sendEmailForVerification() async => sends++;

  @override
  Future<void> sendOTPForEmailVerification() async => confirms++;
}

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  Size size = const Size(390, 844),
  List<BlocProvider> providers = const [],
  bool dark = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final theme = ThemeBloc();
  if (dark) {
    theme.emit(ThemeLoaded(themeMode: ThemeMode.dark, isDarkMode: true));
  }
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>.value(value: theme),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ...providers,
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(home: home),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  for (final (name, size) in const [
    ('phone', Size(390, 844)),
    ('tablet', Size(768, 1024)),
  ]) {
    for (final dark in [false, true]) {
      testWidgets(
        'phone page on $name, ${dark ? 'dark' : 'light'}: '
        'code, Confirm and the countdown',
        (tester) async {
          final cubit = _Cubit();
          addTearDown(cubit.close);
          await _pump(
            tester,
            const EmailVerifciationScreen(
              currentDoctorModel: DoctorModel(email: 'doctor@example.com'),
            ),
            size: size,
            dark: dark,
            providers: [
              BlocProvider<EmailVerificationCubit>.value(value: cubit),
            ],
          );
          expect(find.byType(NLPageScaffold), findsOneWidget);
          expect(find.byType(AppBar), findsNothing);
          expect(find.byType(OTPRow), findsOneWidget);
          expect(find.text('doctor@example.com'), findsOneWidget);
          expect(cubit.sends, 1);
          final confirm = find.byKey(const ValueKey('email-verification-confirm'));
          await tester.tap(confirm);
          expect(cubit.confirms, 0);
          expect(find.text('Still needed: Code'), findsOneWidget);
          final boxes = find.descendant(
            of: find.byType(OTPRow),
            matching: find.byType(EditableText),
          );
          for (var i = 0; i < 4; i++) {
            await tester.enterText(boxes.at(i), '\u200b${i + 1}');
            await tester.pump();
          }
          // The fourth digit confirms by itself.
          expect(cubit.confirms, 1);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  group('verify your email dialog', () {
    Future<List<String>> open(WidgetTester tester) async {
      final calls = <String>[];
      await _pump(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showVerifyEmailDialog(
                context: context,
                onVerify: () => calls.add('verify'),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(NLDialog), findsOneWidget);
      expect(find.text(AppStrings.nlVerifyEmailHint), findsOneWidget);
      return calls;
    }

    testWidgets('Verify now closes it and opens verification', (
      tester,
    ) async {
      final calls = await open(tester);
      await tester.tap(find.byKey(const ValueKey('verify-email-now')));
      await tester.pumpAndSettle();
      expect(find.byType(NLDialog), findsNothing);
      expect(calls, ['verify']);
    });

    testWidgets('Not now only closes it', (tester) async {
      final calls = await open(tester);
      await tester.tap(find.byKey(const ValueKey('verify-email-later')));
      await tester.pumpAndSettle();
      expect(find.byType(NLDialog), findsNothing);
      expect(calls, isEmpty);
    });
  });
}
