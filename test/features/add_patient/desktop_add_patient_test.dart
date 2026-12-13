import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/add_patient/presentation/widgets/desktop/desktop_add_patient.dart';
import 'package:flutter_test/flutter_test.dart';

const _questions = [
  QuestionModel(id: 1, question: 'Name', mandatory: true),
  QuestionModel(id: 2, question: 'Hospital', mandatory: true),
  QuestionModel(id: 3, question: 'Occupation', mandatory: false),
  QuestionModel(id: 4, question: 'Gender', mandatory: true),
];

Future<void> _pump(WidgetTester tester, Widget child, {double width = 1300}) {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    BlocProvider<LocalizationBloc>(
      create: (_) => LocalizationBloc(),
      child: MaterialApp(home: Scaffold(body: child)),
    ),
  );
}

void main() {
  test('answers count as filled the way the cubit checks them', () {
    expect(addPatientAnswerIsFilled(null), isFalse);
    expect(addPatientAnswerIsFilled('  '), isFalse);
    expect(addPatientAnswerIsFilled('Mona'), isTrue);
    expect(
      addPatientAnswerIsFilled({'answers': '', 'other_field': ''}),
      isFalse,
    );
    expect(addPatientAnswerIsFilled({'answers': 'Male'}), isTrue);
    expect(addPatientAnswerIsFilled({'answers': <String>[]}), isFalse);
    expect(
      addPatientAnswerIsFilled({
        'answers': ['DM'],
      }),
      isTrue,
    );
  });

  testWidgets('required card counts, updates and jumps to the first missing', (
    tester,
  ) async {
    final formData = <String, dynamic>{'1': 'Mona', '3': 'Teacher'};
    final changes = ValueNotifier<int>(0);
    final jumps = <String>[];
    await _pump(
      tester,
      DesktopRequiredFieldsCard(
        questions: _questions,
        formData: formData,
        changes: changes,
        onJump: (q, i) => jumps.add('${q.id}@$i'),
      ),
    );
    expect(find.text('1 of 3 filled', findRichText: true), findsOneWidget);
    await tester.tap(find.text('Missing: Hospital'));
    expect(jumps, ['2@1']);

    formData['2'] = {'answers': 'Cairo', 'other_field': ''};
    changes.value++;
    await tester.pump();
    expect(find.text('2 of 3 filled', findRichText: true), findsOneWidget);
    expect(find.text('Missing: Gender'), findsOneWidget);

    formData['4'] = {'answers': 'Female'};
    changes.value++;
    await tester.pump();
    expect(find.textContaining('Missing'), findsNothing);
  });

  testWidgets('header and footer call their handlers', (tester) async {
    final calls = <String>[];
    await _pump(
      tester,
      Column(
        children: [
          DesktopAddPatientHeader(
            onBack: () => calls.add('back'),
            onVoice: () => calls.add('voice'),
          ),
          const Spacer(),
          DesktopAddPatientFooter(
            isLoading: false,
            onCancel: () => calls.add('cancel'),
            onSubmit: () => calls.add('submit'),
          ),
        ],
      ),
    );
    await tester.tap(find.text('Patients'));
    await tester.tap(find.text('Fill by voice'));
    await tester.tap(find.text('Cancel'));
    await tester.tap(find.text('Create patient and continue'));
    expect(calls, ['back', 'voice', 'cancel', 'submit']);
  });

  testWidgets('frame moves the required card under the steps when narrow', (
    tester,
  ) async {
    Widget frame() => const DesktopAddPatientFrame(
      form: SizedBox.expand(),
      requiredCard: Text('required'),
    );
    await _pump(tester, frame(), width: 1300);
    final wideX = tester.getTopLeft(find.text('required')).dx;
    await _pump(tester, frame(), width: 900);
    final narrow = tester.getTopLeft(find.text('required'));
    expect(narrow.dx, lessThan(wideX));
    expect(narrow.dx, lessThan(60));
    expect(tester.takeException(), isNull);
  });
}
