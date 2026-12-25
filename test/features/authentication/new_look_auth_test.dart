import 'package:dartz/dartz.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/features/authentication/presentation/widgets/new_look/nl_auth_parts.dart';
import 'package:egy_akin/features/authentication/presentation/widgets/new_look/nl_register_fields.dart';
import 'package:egy_akin/features/authentication/domain/usecases/sign_in_with_apple_usecase.dart';
import 'package:egy_akin/features/authentication/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:egy_akin/features/onboarding/presentation/widgets/nl_onboarding_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pumps [child] at [size] with the blocs the new-look screens read.
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(390, 844),
  AuthenticationCubit? cubit,
  Map<String, WidgetBuilder> routes = const {},
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        if (cubit != null)
          BlocProvider<AuthenticationCubit>.value(value: cubit),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          routes: routes,
          home: NewLookTheme(isDark: false, child: Scaffold(body: child)),
        ),
      ),
    ),
  );
  await tester.pump();
}

class _NoRepo implements AuthenticationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Records the register body and never answers, so the screen stays put.
class _CapturingRegister extends RegisterUsecase {
  _CapturingRegister() : super(_NoRepo());

  final bodies = <Map<String, dynamic>>[];

  @override
  Future<Either<Failure, AuthenticationModelResponse>> execute(
    RegisterUsecaseInput input,
  ) {
    bodies.add(Map.of(input.body));
    return Completer<Either<Failure, AuthenticationModelResponse>>().future;
  }
}

RegistrationFieldModel _field(String key, {String type = 'string'}) =>
    RegistrationFieldModel(
      key: key,
      type: type,
      required: true,
      labels: {'en': key},
      userTypes: const ['normal', 'medical_statistics'],
    );

Finder _input(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(EditableText),
);

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // Device id falls back to secure storage in tests: answer with nothing.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (call) async => null,
        );
  });

  group('password rules', () {
    testWidgets('tick one by one as the password grows', (tester) async {
      late List<NLRule> weak;
      late List<NLRule> strong;
      await _pump(
        tester,
        Builder(
          builder: (context) {
            weak = nlPasswordRules(context, 'abc');
            strong = nlPasswordRules(context, 'Abcd12!x');
            return NLPasswordRules(rules: strong);
          },
        ),
      );
      expect(weak.map((r) => r.met), everyElement(isFalse));
      expect(strong.map((r) => r.met), everyElement(isTrue));
      expect(find.byIcon(Icons.check_rounded), findsNWidgets(strong.length));
    });

    testWidgets('only met rules show a check', (tester) async {
      await _pump(
        tester,
        const NLPasswordRules(
          rules: [NLRule('six characters', true), NLRule('one capital', false)],
        ),
      );
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    });
    testWidgets('follow the server rules when the form is dynamic', (
      tester,
    ) async {
      const field = RegistrationFieldModel(
        key: 'password',
        validation: {
          'min_length': 8,
          'regex':
              r'^(?=.*[A-Z])(?=.*[0-9])(?=.*[!@#$%^&*()\-_=+{}|:;<>,.?~]).+$',
        },
      );
      late List<NLRule> short;
      late List<NLRule> ok;
      await _pump(
        tester,
        Builder(
          builder: (context) {
            short = nlPasswordRules(context, 'Abc1!x', field: field);
            ok = nlPasswordRules(context, 'Abcd1!xy', field: field);
            return const SizedBox();
          },
        ),
      );
      expect(short, hasLength(4));
      expect(short.map((r) => r.met), [false, true, true, true]);
      expect(ok.map((r) => r.met), everyElement(isTrue));
      expect(RegExp(field.validation!['regex']).hasMatch('Abcd1!xy'), isTrue);
    });
  });

  group('step indicator', () {
    Color barColor(WidgetTester tester, int i) {
      final box = tester.widget<AnimatedContainer>(
        find.byKey(ValueKey('nl-step-bar-$i')),
      );
      return (box.decoration! as BoxDecoration).color!;
    }

    testWidgets('fills bars up to the current step', (tester) async {
      await _pump(
        tester,
        const NLStepIndicator(step: 1, total: 2, label: 'Step 1 of 2'),
      );
      expect(barColor(tester, 1), NewLookColors.light.accent);
      expect(barColor(tester, 2), NewLookColors.light.border);
      expect(find.text('Step 1 of 2'), findsOneWidget);

      await _pump(
        tester,
        const NLStepIndicator(step: 2, total: 2, label: 'Step 2 of 2'),
      );
      expect(barColor(tester, 2), NewLookColors.light.accent);
    });
  });

  group('last used badge', () {
    testWidgets('sits on the provider used last, nowhere else', (tester) async {
      await _pump(
        tester,
        NLSocialButtons(
          onStart: (_) {},
          isDark: false,
          enabled: true,
          lastUsed: NLSocialProvider.apple,
          showApple: true,
        ),
      );
      final badge = find.byType(NLBadge);
      expect(badge, findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('nl-apple')),
          matching: badge,
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('nl-google')),
          matching: badge,
        ),
        findsNothing,
      );
    });

    testWidgets('no badge before any social sign-in', (tester) async {
      await _pump(
        tester,
        NLSocialButtons(
          onStart: (_) {},
          isDark: false,
          enabled: true,
          lastUsed: null,
          showApple: true,
        ),
      );
      expect(find.byType(NLBadge), findsNothing);
    });
  });

  group('onboarding', () {
    testWidgets('skip jumps to the last slide, which marks welcomed', (
      tester,
    ) async {
      var welcomed = 0;
      var opened = '';
      await _pump(
        tester,
        NLOnboardingView(onWelcomed: () async => welcomed++),
        routes: {
          AppRoutes.register: (_) {
            opened = AppRoutes.register;
            return const SizedBox();
          },
        },
      );
      expect(
        find.byKey(const ValueKey('nl-onboarding-skip-0')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('nl-onboarding-create')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('nl-onboarding-skip-0')));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.nlOnboardingTitle3), findsOneWidget);
      expect(
        find.byKey(const ValueKey('nl-onboarding-create')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('nl-onboarding-signin')),
        findsOneWidget,
      );
      // No skip on the last slide.
      expect(find.byKey(const ValueKey('nl-onboarding-skip-2')), findsNothing);
      expect(welcomed, 0);

      await tester.tap(find.byKey(const ValueKey('nl-onboarding-create')));
      await tester.pumpAndSettle();
      expect(welcomed, 1);
      expect(opened, AppRoutes.register);
    });

    testWidgets('next walks the slides in order', (tester) async {
      await _pump(tester, NLOnboardingView(onWelcomed: () async {}));
      await tester.tap(find.byKey(const ValueKey('nl-onboarding-next-0')));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.nlOnboardingTitle2), findsOneWidget);
      expect(
        find.byKey(const ValueKey('nl-onboarding-skip-1')),
        findsOneWidget,
      );
    });

    testWidgets('web width uses the split layout', (tester) async {
      await _pump(
        tester,
        NLOnboardingView(onWelcomed: () async {}),
        size: const Size(1440, 900),
      );
      expect(find.byType(NLGridPanel), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('nl-onboarding-skip-0')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('nl-onboarding-create')),
        findsOneWidget,
      );
    });
  });

  group('register in two steps', () {
    late _CapturingRegister register;
    late AuthenticationCubit cubit;

    setUp(() {
      register = _CapturingRegister();
      cubit = AuthenticationCubit(
        SignInUsecase(_NoRepo()),
        register,
        SignInWithGoogleUsecase(_NoRepo()),
        SignInWithAppleUsecase(_NoRepo()),
      );
      cubit.registrationFields = [
        _field('name'),
        _field('lname'),
        _field('email'),
        _field('password'),
        _field('password_confirmation'),
        _field('specialty'),
      ];
    });

    tearDown(() => cubit.close());

    // The server decides the fields. One type read wrong would lock everyone
    // out of the form.
    testWidgets('every type of required field turns the button on', (
      tester,
    ) async {
      cubit.registrationFields = [
        _field('name'),
        const RegistrationFieldModel(
          key: 'country',
          type: 'select',
          required: true,
          labels: {'en': 'country'},
          values: ['Egypt', 'Sudan'],
        ),
        const RegistrationFieldModel(
          key: 'governorate',
          type: 'select',
          required: true,
          labels: {'en': 'governorate'},
          dependsOnKey: 'country',
          valuesByParent: {
            'Egypt': ['Cairo'],
            'Sudan': ['Khartoum'],
          },
        ),
        const RegistrationFieldModel(
          key: 'topics',
          type: 'multiple',
          required: true,
          labels: {'en': 'topics'},
          values: ['AKI', 'CKD'],
        ),
        _field('birth', type: 'date'),
        _field('age', type: 'number'),
        _field('phone', type: 'phone'),
        // Not drawn by the app: must not hold the button.
        _field('card', type: 'file'),
        const RegistrationFieldModel(
          key: 'gender',
          type: 'select',
          labels: {'en': 'gender'},
          values: ['Male', 'Female'],
        ),
      ];
      late BuildContext context;
      await _pump(
        tester,
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
        cubit: cubit,
      );
      List<String> missing() => nlRegisterMissing(context, cubit, step1: false);
      // Nothing is chosen for the person: the type is asked first.
      expect(missing(), [AppStrings.nlJoiningAs]);
      cubit.toggleMedicalStatistics(false);
      expect(missing(), [
        'country',
        'governorate',
        'topics',
        'birth',
        'age',
        'phone',
      ]);
      // The same call each kind of field makes.
      cubit
        ..setRegisterValue('country', 'Egypt')
        ..setRegisterValue('governorate', 'Cairo')
        ..setRegisterValue('topics', ['AKI'])
        ..setRegisterValue('birth', '1990-01-01')
        ..setRegisterValue('age', '36')
        ..setRegisterValue('phone', '01000000000');
      expect(missing(), isEmpty);
      // The last topic taken off is no answer.
      cubit.setRegisterValue('topics', <String>[]);
      expect(missing(), ['topics']);
    });

    testWidgets('next validates step 1; values survive and go in one call', (
      tester,
    ) async {
      await _pump(tester, const RegisterScreen(), cubit: cubit);
      await tester.pump(const Duration(milliseconds: 100));

      // Step 1 only.
      expect(find.byKey(const ValueKey('nl-step-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('nl-step-2')), findsNothing);

      await tester.enterText(_input('nl-register-password'), 'Abc12!x');

      // Mismatch shows while typing the confirmation.
      await tester.enterText(_input('nl-register-confirm'), 'Abd');
      await tester.pump();
      expect(
        find.byKey(const ValueKey('nl-register-mismatch')),
        findsOneWidget,
      );
      // A prefix of the password is still typing: no warning.
      await tester.enterText(_input('nl-register-confirm'), 'Abc1');
      await tester.pump();
      expect(find.byKey(const ValueKey('nl-register-mismatch')), findsNothing);
      await tester.enterText(_input('nl-register-confirm'), 'Abc12!x');
      await tester.pump();

      // Names and email still empty: Next does not move on.
      await _tapVisible(tester, find.byKey(const ValueKey('nl-register-next')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('nl-step-2')), findsNothing);
      expect(find.text('Still needed: name, lname, email'), findsOneWidget);

      await tester.enterText(_input('nl-field-name'), 'Mona');
      await tester.enterText(_input('nl-field-lname'), 'Adel');
      // A wrong format is told on the tap, not by a button that stays off.
      await tester.enterText(_input('nl-field-email'), 'mona');
      await tester.pump();
      expect(find.textContaining('Still needed'), findsNothing);
      await _tapVisible(tester, find.byKey(const ValueKey('nl-register-next')));
      await tester.pumpAndSettle();
      expect(find.text('Invalid email'), findsOneWidget);
      await tester.enterText(_input('nl-field-email'), 'mona@example.com');
      await tester.pump();

      await _tapVisible(tester, find.byKey(const ValueKey('nl-register-next')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('nl-step-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('nl-step-1')), findsNothing);

      // Back and forth keeps what was typed.
      await tester.tap(find.byKey(const ValueKey('nl-register-back')));
      await tester.pumpAndSettle();
      expect(find.text('Mona'), findsOneWidget);
      expect(find.text('mona@example.com'), findsOneWidget);
      await _tapVisible(tester, find.byKey(const ValueKey('nl-register-next')));
      await tester.pumpAndSettle();

      // Neither type is chosen, and the rest of the form waits for it.
      expect(
        find.text('Still needed: ${AppStrings.nlJoiningAs}, Privacy Policy'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('nl-field-specialty')), findsNothing);
      expect(
        find.byKey(const ValueKey('nl-account-type-doctor')),
        findsOneWidget,
      );
      await _tapVisible(
        tester,
        find.byKey(const ValueKey('nl-account-type-member')),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Still needed: specialty, Privacy Policy'),
        findsOneWidget,
      );
      await tester.enterText(_input('nl-field-specialty'), 'Nephrology');
      await _tapVisible(
        tester,
        find
            .descendant(
              of: find.byKey(const ValueKey('nl-register-privacy')),
              matching: find.byType(InkWell),
            )
            .first,
      );
      await tester.pump();
      expect(cubit.isConfirmationChecked, isTrue);

      await _tapVisible(
        tester,
        find.byKey(const ValueKey('nl-register-button')),
      );
      await tester.pump(const Duration(seconds: 1));

      // The device id comes from a plugin (real time); the request delay
      // runs on the test clock. Advance both.
      for (var i = 0; i < 20 && register.bodies.isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(register.bodies, hasLength(1));
      final body = register.bodies.single;
      expect(body['name'], 'Mona');
      expect(body['lname'], 'Adel');
      expect(body['email'], 'mona@example.com');
      expect(body['password'], 'Abc12!x');
      expect(body['password_confirmation'], 'Abc12!x');
      expect(body['specialty'], 'Nephrology');
      expect(body['user_type'], 'normal');
      expect(body['dynamic_form'], isTrue);
    });
  });
}
