import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/email_verification/presentation/widgets/desktop/desktop_email_verification.dart';
import 'package:egy_akin/features/email_verification/presentation/widgets/nl_email_verification_form.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

Future<List<String>> _pump(
  WidgetTester tester, {
  bool canResend = false,
  bool darkRtl = false,
  String? error,
  bool codeNotSent = false,
}) async {
  final calls = <String>[];
  await pumpDesktop(
    tester,
    DesktopEmailVerification(
      child: NLEmailVerificationForm(
        email: 'doctor@example.com',
        codeField: const SizedBox(key: ValueKey('code'), height: 48),
        isSendingCode: false,
        isConfirming: false,
        canResend: canResend,
        isBusy: false,
        formattedTime: '00:42',
        error: error,
        codeNotSent: codeNotSent,
        onSaveEmail: (email) async {
          calls.add('save $email');
          return null;
        },
        onConfirm: () => calls.add('confirm'),
        onResend: () => calls.add('resend'),
      ),
    ),
    dark: darkRtl,
    rtl: darkRtl,
  );
  return calls;
}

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

void main() {
  testWidgets('a code that could not be sent is not called sent', (
    tester,
  ) async {
    await _pump(tester, canResend: true, codeNotSent: true, error: 'No code');
    expect(find.text('We send the code to'), findsOneWidget);
    expect(find.text(AppStrings.nlCodeSentTo), findsNothing);
    expect(find.byType(NLCodeHint), findsNothing);
    expect(find.text('No code'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('the screen shows the desktop card and keeps the phone flow', (
    tester,
  ) async {
    final cubit = _Cubit();
    addTearDown(cubit.close);
    await pumpDesktop(
      tester,
      const EmailVerifciationScreen(
        currentDoctorModel: DoctorModel(email: 'doctor@example.com'),
      ),
      providers: [BlocProvider<EmailVerificationCubit>.value(value: cubit)],
    );
    expect(find.byType(DesktopEmailVerification), findsOneWidget);
    expect(find.byType(OTPRow), findsOneWidget);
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
  }, variant: desktopWidths);

  testWidgets('one card with the email, code, Confirm and the countdown', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.byType(AppBar), findsNothing);
    expect(find.text(AppStrings.settingsAndMore), findsNothing);
    expect(find.text('doctor@example.com'), findsOneWidget);
    expect(find.byKey(const ValueKey('code')), findsOneWidget);
    expect(find.textContaining('00:42', findRichText: true), findsOneWidget);
    expect(
      find.byKey(const ValueKey('email-verification-resend')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('buttons call the phone actions', (tester) async {
    final calls = await _pump(tester, canResend: true);
    await tester.tap(find.byKey(const ValueKey('email-verification-confirm')));
    await tester.tap(find.byKey(const ValueKey('email-verification-resend')));
    expect(calls, ['confirm', 'resend']);

    // A mistyped address is put right in place.
    await tester.tap(find.byKey(const ValueKey('change-email')));
    await tester.pump();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('verify-new-email')),
        matching: find.byType(EditableText),
      ),
      'right@example.com',
    );
    await tester.tap(find.byKey(const ValueKey('verify-save-email')));
    await tester.pumpAndSettle();
    expect(calls.last, 'save right@example.com');
    expect(find.byKey(const ValueKey('verify-new-email')), findsNothing);
  }, variant: desktopWidths);

  testWidgets('a server error shows above Confirm', (tester) async {
    await _pump(tester, error: 'Wrong code');
    expect(
      find.byKey(const ValueKey('email-verification-error')),
      findsOneWidget,
    );
    expect(find.text('Wrong code'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('dark RTL builds', (tester) async {
    await _pump(tester, darkRtl: true);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);
}
