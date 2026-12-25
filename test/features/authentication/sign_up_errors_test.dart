import 'package:dartz/dartz.dart';
import 'package:egy_akin/app/services/localization_service.dart';
import 'package:egy_akin/app/shared/functions/registration_field_validation.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/features/authentication/domain/usecases/sign_in_with_apple_usecase.dart';
import 'package:egy_akin/features/authentication/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoRepo implements AuthenticationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Answers every sign-up with the server's 422.
class _RefusingRegister extends RegisterUsecase {
  _RefusingRegister(this.errors) : super(_NoRepo());

  Map<String, dynamic> errors;

  @override
  Future<Either<Failure, AuthenticationModelResponse>> execute(
    RegisterUsecaseInput input,
  ) async => Left(Failure(422, 'First of them', data: {'errors': errors}));
}

class _Api implements ApiServices {
  bool emailIsFree = true;
  final asked = <String>[];

  @override
  Future<Map<String, dynamic>> checkEmail(String email) async {
    asked.add(email);
    return {
      'value': true,
      'data': {'available': emailIsFree},
    };
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

RegistrationFieldModel _field(String key) => RegistrationFieldModel(
  key: key,
  type: 'string',
  required: true,
  labels: {'en': key},
  userTypes: const ['normal', 'medical_statistics'],
);

Finder _input(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(EditableText),
);

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Api api;
  late _RefusingRegister register;
  late AuthenticationCubit cubit;
  final opened = <RouteSettings>[];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (call) async => null,
        );
    opened.clear();
    api = _Api();
    sl.registerSingleton<ApiServices>(api);
    register = _RefusingRegister({});
    cubit = AuthenticationCubit(
      SignInUsecase(_NoRepo()),
      register,
      SignInWithGoogleUsecase(_NoRepo()),
      SignInWithAppleUsecase(_NoRepo()),
    );
    cubit.registrationFields = [
      _field('name'),
      _field('email'),
      _field('password'),
      _field('registration_number'),
    ];
  });

  tearDown(() async {
    await cubit.close();
    await sl.unregister<ApiServices>();
  });

  Future<void> pump(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
            home: page,
            onGenerateRoute: (settings) {
              opened.add(settings);
              return MaterialPageRoute(builder: (_) => const Text('other'));
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> fillStep1(WidgetTester tester) async {
    await tester.enterText(_input('nl-field-name'), 'Mona');
    await tester.enterText(_input('nl-field-email'), 'mona@example.com');
    await tester.enterText(_input('nl-register-password'), 'Abcd12!x');
    await tester.enterText(_input('nl-register-confirm'), 'Abcd12!x');
    await tester.pump();
  }

  testWidgets('a used e-mail is told on leaving step 1, with the ways in', (
    tester,
  ) async {
    api.emailIsFree = false;
    await pump(tester, const RegisterScreen());
    await fillStep1(tester);
    await _tap(tester, 'nl-register-next');

    expect(api.asked, ['mona@example.com']);
    expect(find.byKey(const ValueKey('nl-step-1')), findsOneWidget);
    expect(find.text(AppStrings.emailHasAccount), findsOneWidget);
    expect(find.byKey(const ValueKey('nl-register-forgot')), findsOneWidget);

    // It goes as the address is corrected.
    await tester.enterText(_input('nl-field-email'), 'mona2@example.com');
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.emailHasAccount), findsNothing);
    expect(find.byKey(const ValueKey('nl-register-forgot')), findsNothing);

    await tester.enterText(_input('nl-field-email'), 'mona@example.com');
    await _tap(tester, 'nl-register-next');
    await _tap(tester, 'nl-register-sign-in-instead');
    expect(opened.last.name, AppRoutes.signIn);
    expect(opened.last.arguments, 'mona@example.com');
  });

  testWidgets("the server's errors go under their fields, on the right step", (
    tester,
  ) async {
    register.errors = {
      'email': ['Used by another account.'],
      'registration_number': ['Used by another doctor.'],
    };
    await pump(tester, const RegisterScreen());
    await fillStep1(tester);
    await _tap(tester, 'nl-register-next');
    await _tap(tester, 'nl-account-type-doctor');
    // Digits only, and no more than ten.
    await tester.enterText(
      _input('nl-field-registration_number'),
      '١٢٣-abc-456789012',
    );
    expect(cubit.registerValues['registration_number'], '1234567890');
    cubit.isConfirmationChecked = true;
    cubit.refreshScreen();
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('nl-register-button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nl-register-button')));
    for (
      var i = 0;
      i < 30 && cubit.registerFieldErrors.isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('nl-step-1')), findsOneWidget);
    expect(find.text('Used by another account.'), findsOneWidget);
    expect(cubit.registerFieldErrors.keys, {'email', 'registration_number'});
  });

  testWidgets('the tabs stay when the form can not load', (tester) async {
    cubit
      ..registrationFields = []
      ..registrationFormFailed = true;
    // Loading the form again fails: this API has no such answer.
    await pump(tester, const RegisterScreen());
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.somethingWentWrong), findsOneWidget);
    await tester.tap(find.text(AppStrings.nlSignInTab));
    await tester.pumpAndSettle();
    expect(opened.last.name, AppRoutes.signIn);
  });

  testWidgets('sign in: a corrected e-mail loses its error', (tester) async {
    await pump(tester, const SignInScreen());
    await tester.enterText(_input('nl-signin-email'), 'mona');
    await tester.enterText(_input('nl-signin-password'), 'x');
    await tester.pump();
    await _tap(tester, 'nl-signin-button');
    expect(find.text(AppStrings.pleaseEnterAVlidEmail), findsOneWidget);
    await tester.enterText(_input('nl-signin-email'), 'mona@example.com');
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.pleaseEnterAVlidEmail), findsNothing);
  });

  testWidgets('sign in: a failed Google sign-in is said under its button', (
    tester,
  ) async {
    await pump(tester, const SignInScreen());
    // The plugin does not exist here, so the sign-in fails.
    await tester.runAsync(() async {
      await _tap(tester, 'nl-google');
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    final line = find.byKey(const ValueKey('nl-social-error'));
    expect(line, findsOneWidget);
    expect(
      find.descendant(of: line, matching: find.textContaining('Google: ')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('nl-signin-error')), findsNothing);
  });

  testWidgets('the language can be changed before sign-in', (tester) async {
    await tester.runAsync(LocalizationService.instance.initialize);
    addTearDown(
      () => tester.runAsync(
        () => LocalizationService.instance.changeLanguage('en'),
      ),
    );
    await pump(tester, const SignInScreen());
    expect(find.text('العربية'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nl-language')));
    // The Arabic texts are read from disk between the frames.
    for (var i = 0; i < 6; i++) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
    }
    await tester.pumpAndSettle();
    expect(find.text('English'), findsOneWidget);
    expect(find.text('حساب جديد'), findsWidgets);
    expect(LocalizationService.instance.pickedSignedOut, isTrue);
    LocalizationService.instance.pickedSignedOut = false;
  });

  test('syndicate number: digits only, ten at most, an old one is kept', () {
    const field = RegistrationFieldModel(key: 'registration_number');
    expect(validateRegistrationField(field, '7'), isNull);
    expect(validateRegistrationField(field, '1234567890'), isNull);
    expect(validateRegistrationField(field, '12345678901'), isNotNull);
    expect(validateRegistrationField(field, 'A-12'), isNotNull);
    expect(validateRegistrationField(field, 'A-12', saved: 'A-12'), isNull);
    expect(syndicateNumberError(''), isNotNull);
    expect(syndicateNumberError('A-12', saved: 'A-12'), isNull);
  });
}
