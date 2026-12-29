import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/features/doctor_profile_view/presentation/cubit/doctor_profile_view_state.dart';
import 'package:egy_akin/features/doctor_profile_view/presentation/widgets/edit_profile_parts.dart';
import 'package:flutter_test/flutter_test.dart';

class _Update extends Fake implements UpdateDoctorProfileUsecase {}

class _Theme extends ThemeBloc {
  _Theme(bool dark) {
    emit(
      ThemeLoaded(
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        isDarkMode: dark,
      ),
    );
  }
}

const _doctor = DoctorModel(
  id: 7,
  firstName: 'Mohamed',
  lastName: 'Ibrahim',
  email: 'mohamed.ibrahim@example.com',
);

const _fields = [
  RegistrationFieldModel(
    key: 'name',
    question: 'First name',
    type: 'string',
    required: true,
    editable: true,
  ),
  RegistrationFieldModel(
    key: 'lname',
    question: 'Last name',
    type: 'string',
    required: true,
    editable: true,
  ),
  RegistrationFieldModel(
    key: 'email',
    question: 'Email',
    type: 'string',
    required: true,
    editable: true,
  ),
  RegistrationFieldModel(
    key: 'phone',
    question: 'Phone',
    type: 'string',
    editable: true,
  ),
  RegistrationFieldModel(
    key: 'age',
    question: 'Age',
    type: 'string',
    editable: true,
  ),
  RegistrationFieldModel(
    key: 'country',
    question: 'Country',
    type: 'select',
    values: ['Egypt', 'KSA'],
    editable: true,
  ),
  RegistrationFieldModel(
    key: 'job',
    question: 'Job',
    type: 'string',
    required: true,
    userTypes: ['medical_statistics'],
    editable: true,
  ),
];

class _Cubit extends DoctorProfileViewCubit {
  _Cubit(List<RegistrationFieldModel> fields) : super(_Update()) {
    firstName = originalFirstName = _doctor.firstName!;
    lastName = originalLastName = _doctor.lastName!;
    email = originalEmail = _doctor.email!;
    profileFields = fields;
    for (final (key, value) in [
      ('name', 'Mohamed'),
      ('lname', 'Ibrahim'),
      ('email', _doctor.email!),
      ('phone', '01012345678'),
      ('age', '34'),
      ('country', 'Egypt'),
      ('job', 'Consultant'),
    ]) {
      profileValues[key] = value;
      originalProfileValues[key] = value;
    }
    emit(
      const DoctorProfileViewState.loaded(
        _doctor,
        false,
        '',
        false,
        false,
        false,
      ),
    );
  }

  int saves = 0;

  @override
  updateDoctorProfile() async => saves++;
}

Future<_Cubit> _pump(
  WidgetTester tester, {
  List<RegistrationFieldModel> fields = _fields,
  Size size = const Size(390, 844),
  bool dark = false,
  bool rtl = false,
}) async {
  final cubit = _Cubit(fields);
  addTearDown(cubit.close);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => _Theme(dark)),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        BlocProvider<DoctorProfileViewCubit>.value(value: cubit),
      ],
      child: ScreenUtilInit(
        designSize: responsiveDesignSize(size),
        builder: (_, __) => MaterialApp(
          builder: (context, child) => Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: child!,
          ),
          home: const DoctorProfileViewScreen(),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  return cubit;
}

Finder _key(String key) => find.byKey(ValueKey(key));

void main() {
  for (final fields in [_fields, const <RegistrationFieldModel>[]]) {
    for (final (width, dark, rtl) in [
      (390.0, false, false),
      (320.0, true, true),
    ]) {
      testWidgets(
        'edit profile on a $width phone with ${fields.length} server fields',
        (tester) async {
          final cubit = await _pump(
            tester,
            fields: fields,
            size: Size(width, 800),
            dark: dark,
            rtl: rtl,
          );
          expect(tester.takeException(), isNull);
          expect(_key('edit-profile-basic'), findsOneWidget);
          expect(_key('edit-profile-research'), findsNothing);
          expect(_key('change-email'), findsOneWidget);
          NLPrimaryButton save() =>
              tester.widget<NLPrimaryButton>(_key('edit-profile-save'));
          expect(save().enabled, isFalse);

          await tester.enterText(find.byType(TextFormField).first, 'Ahmed');
          await tester.pump();
          expect(save().enabled, isTrue);
          await tester.tap(_key('edit-profile-save'));
          await tester.pump();
          expect(cubit.saves, 1);

          await tester.tap(find.text(AppStrings.researchMember));
          await tester.pumpAndSettle();
          expect(_key('edit-profile-research'), findsOneWidget);
          expect(find.text('Ahmed'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  for (final (width, dark, rtl) in [
    (390.0, false, false),
    (320.0, true, true),
  ]) {
    testWidgets('a choice opens in a card on a $width phone', (tester) async {
      final cubit = await _pump(
        tester,
        size: Size(width, 700),
        dark: dark,
        rtl: rtl,
      );
      final select = find.byType(EditProfileSelect);
      await tester.ensureVisible(select);
      await tester.pumpAndSettle();
      await tester.tap(select);
      await tester.pumpAndSettle();
      final card = tester.getRect(_key('edit-profile-options'));
      expect(card.left, greaterThanOrEqualTo(0));
      expect(card.right, lessThanOrEqualTo(width));
      expect(card.top, greaterThanOrEqualTo(0));
      expect(card.bottom, lessThanOrEqualTo(700));
      expect(card.overlaps(tester.getRect(select)), isFalse);
      await tester.tap(_key('edit-profile-option-KSA'));
      await tester.pumpAndSettle();
      expect(_key('edit-profile-options'), findsNothing);
      expect(cubit.profileValues['country'], 'KSA');
      expect(find.text('KSA'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a choice stays shown when its parent keeps the old value', (
    tester,
  ) async {
    final form = GlobalKey<FormState>();
    String? picked;
    await tester.pumpWidget(
      BlocProvider<LocalizationBloc>(
        create: (_) => LocalizationBloc(),
        child: MaterialApp(
          home: Scaffold(
            body: NewLookTheme(
              isDark: false,
              child: Form(
                key: form,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: EditProfileSelect(
                    fieldKey: 'highestdegree',
                    value: null,
                    options: const [
                      'MBBCH',
                      'Master Degree',
                      'Fellowship',
                      'MD',
                      'Other',
                    ],
                    onChanged: (v) => picked = v,
                    validator: (v) => v == null ? 'Required' : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(form.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsOneWidget);

    await tester.tap(find.byType(EditProfileSelect));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(_key('edit-profile-options')).bottom,
      lessThanOrEqualTo(tester.getRect(find.byType(EditProfileSelect)).top),
    );
    await tester.tap(_key('edit-profile-option-MD'));
    await tester.pumpAndSettle();
    expect(picked, 'MD');
    expect(find.text('MD'), findsOneWidget);
    expect(form.currentState!.validate(), isTrue);
  });
}
