import 'package:egy_akin/app/shared/functions/hightest_degree_list.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/features/doctor_profile_view/presentation/cubit/doctor_profile_view_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

class _Update extends Fake implements UpdateDoctorProfileUsecase {}

class _Cubit extends DoctorProfileViewCubit {
  _Cubit(DoctorModel doctor, {List<RegistrationFieldModel> fields = const []})
    : super(_Update()) {
    firstName = originalFirstName = doctor.firstName ?? '';
    lastName = originalLastName = doctor.lastName ?? '';
    email = originalEmail = doctor.email ?? '';
    profileFields = fields;
    emit(DoctorProfileViewState.loaded(doctor, false, '', false, false, false));
  }

  int saves = 0;

  void fail(DoctorModel doctor) => emit(
    DoctorProfileViewState.loaded(doctor, false, 'No', false, false, false),
  );

  @override
  updateDoctorProfile() async => saves++;
}

const _doctor = DoctorModel(
  id: 7,
  firstName: 'Mohamed',
  lastName: 'Ibrahim',
  email: 'm@example.com',
);

Finder _save() => find.byKey(const ValueKey('profile-save'));
bool _canSave(WidgetTester tester) =>
    tester.widget<AppButton>(_save()).onPressed != null;

Future<_Cubit> _pump(
  WidgetTester tester, {
  List<RegistrationFieldModel> fields = const [],
}) async {
  final cubit = _Cubit(_doctor, fields: fields);
  addTearDown(cubit.close);
  await pumpDesktop(
    tester,
    const DoctorProfileViewScreen(),
    providers: [BlocProvider<DoctorProfileViewCubit>.value(value: cubit)],
  );
  return cubit;
}

void main() {
  testWidgets('fixed fields: save follows changes and the role adds a card', (
    tester,
  ) async {
    final cubit = await _pump(tester);
    expect(find.text(AppStrings.researchDetails), findsNothing);
    expect(find.text(AppStrings.deleteAccount), findsOneWidget);
    expect(_canSave(tester), isFalse);

    await tester.enterText(find.byType(TextFormField).first, 'Ahmed');
    await tester.pump();
    expect(_canSave(tester), isTrue);
    await tester.ensureVisible(_save());
    await tester.tap(_save());
    await tester.pump();
    expect(cubit.saves, 1);

    // A failed save keeps the typed name and can be retried.
    cubit.fail(_doctor);
    await tester.pump();
    await tester.pump();
    expect(find.text('Ahmed'), findsOneWidget);
    expect(_canSave(tester), isTrue);
    await tester.pump(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 1));

    await tester.ensureVisible(find.text(AppStrings.researchMember));
    await tester.tap(find.text(AppStrings.researchMember));
    await tester.pump();
    expect(find.text(AppStrings.researchDetails), findsOneWidget);
    expect(find.text('Ahmed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('server fields: dependent options refresh', (tester) async {
    final cubit = await _pump(
      tester,
      fields: const [
        RegistrationFieldModel(
          key: 'name',
          question: 'Name',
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
          key: 'city',
          question: 'City',
          type: 'select',
          dependsOnKey: 'country',
          dependsOnQuestionId: 2,
          valuesByParent: {
            'Egypt': ['Cairo', 'Giza', 'Tanta', 'Luxor'],
            'KSA': ['Riyadh', 'Jeddah', 'Makkah', 'Abha'],
          },
          editable: true,
        ),
        RegistrationFieldModel(
          key: 'job',
          question: 'Job',
          type: 'string',
          userTypes: ['medical_statistics'],
          editable: true,
        ),
      ],
    );
    expect(find.text('Job'), findsNothing);
    for (final (country, city) in [('Egypt', 'Tanta'), ('KSA', 'Jeddah')]) {
      await tester.ensureVisible(find.text(country));
      await tester.tap(find.text(country));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(AppSelectField<String>));
      await tester.tap(find.byType(AppSelectField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(city).last);
      await tester.pumpAndSettle();
      expect(cubit.profileValues['country'], country);
      expect(cubit.profileValues['city'], city);
    }
    expect(_canSave(tester), isTrue);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('server fields with no research questions: fixed ones show', (
    tester,
  ) async {
    final cubit = _Cubit(
      _doctor,
      fields: const [
        RegistrationFieldModel(
          key: 'name',
          question: 'Name',
          type: 'string',
          editable: true,
        ),
      ],
    )..isMedicalStatistics = true;
    addTearDown(cubit.close);
    await pumpDesktop(
      tester,
      const DoctorProfileViewScreen(),
      providers: [BlocProvider<DoctorProfileViewCubit>.value(value: cubit)],
    );
    expect(find.text(AppStrings.researchDetails), findsOneWidget);
    expect(_canSave(tester), isFalse);

    final job = find.byWidgetPredicate(
      (widget) =>
          widget is AppFieldLabel &&
          widget.key == const ValueKey(AppStrings.job),
    );
    await tester.ensureVisible(job);
    await tester.enterText(
      find.descendant(of: job, matching: find.byType(TextFormField)),
      'Resident',
    );
    await tester.pump();
    expect(cubit.profileValues['job'], 'Resident');
    expect(_canSave(tester), isTrue);

    // The only select on this form.
    final degree = find.byType(AppSelectField<String>);
    await tester.ensureVisible(degree);
    await tester.tap(degree);
    await tester.pumpAndSettle();
    final choice = highestDegreeList.first;
    await tester.tap(find.text(choice).last);
    await tester.pumpAndSettle();
    expect(cubit.profileValues['highestdegree'], choice);
    expect(
      find.descendant(of: degree, matching: find.text(choice)),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);
}
