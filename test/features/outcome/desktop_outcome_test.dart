import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:dartz/dartz.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

/// Content widths: a 900px window minus the sidebar, a small laptop, and a
/// wide screen.
final _widths = ValueVariant<double>({652, 1000, 1440});

Future<void> _pumpDesktop(WidgetTester tester, Widget app) =>
    tester.pumpWidget(DesktopShellScope(active: true, child: app));

QuestionModel _q(
  int id,
  String question,
  String type, {
  bool mandatory = false,
  List<dynamic>? values,
  dynamic answer,
}) => QuestionModel(
  id: id,
  question: question,
  type: type,
  mandatory: mandatory,
  values: values,
  answer: answer,
);

class _FakeRepo implements OutcomeRepository {
  _FakeRepo(this.questions, {this.submitted = false});

  final List<QuestionModel> questions;
  final bool submitted;

  @override
  Future<Either<Failure, GetOutcomeModelResponse>> getOutcome(
    String sectionId,
    String patientId,
  ) async => Right(
    GetOutcomeModelResponse(
      value: true,
      data: questions,
      submitter: submitted
          ? const OutcomeSubmitterModel(id: '11', name: 'Sara')
          : const OutcomeSubmitterModel(),
    ),
  );

  @override
  Future<Either<Failure, SubmitOutcomeModelResponse>> submitOutcome(
    String patientId,
    String sectionId,
    Map<String, dynamic> map,
  ) async => const Right(SubmitOutcomeModelResponse());
}

Future<void> _pump(WidgetTester tester, _FakeRepo repo) async {
  tester.view.physicalSize = Size(_widths.currentValue!, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final cubit = OutcomeCubit(
    GetOutcomeUsecase(repo),
    SubmitOutcomeUsecase(repo),
  );
  addTearDown(cubit.close);
  await _pumpDesktop(tester, 
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        BlocProvider<OutcomeCubit>.value(value: cubit),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => MaterialApp(
          home: Scaffold(
            body: OutcomeScreen(
              outcomeStatus: repo.submitted,
              patientName: 'Ahmed Samir',
              patientId: '1040',
              accountVerification: true,
              doctorId: '7',
              currentDoctorModel: const DoctorModel(id: 7),
              isSyndicateCardRequired: 'Verified',
              currentDoctorRole: 'User',
              currentDoctorPoints: 0,
              homeDataModel: const HomeModelResponse(verified: true),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 2));
  await tester.pump();
}

void main() {
  testWidgets('desktop outcome: header, two columns, counter and footer', (
    tester,
  ) async {
    await _pump(
      tester,
      _FakeRepo([
        _q(
          1,
          'Outcome of the patient',
          'select',
          mandatory: true,
          values: ['Recovered', 'Dialysis dependent', 'Died'],
        ),
        _q(2, 'Creatinine at discharge', 'string', mandatory: true),
        _q(3, 'Notes', 'string'),
      ]),
    );

    // Breadcrumb, title and status.
    expect(find.text('Ahmed Samir'), findsOneWidget);
    expect(find.text(AppStrings.notSubmitted), findsOneWidget);
    expect(find.text(AppStrings.outcomeQuestions), findsOneWidget);

    // Two questions per row.
    final first = tester.getTopLeft(find.textContaining('Outcome of the patient', findRichText: true).first);
    final second = tester.getTopLeft(find.textContaining('Creatinine at discharge', findRichText: true).first);
    expect(first.dy, second.dy);
    expect(second.dx, greaterThan(first.dx));
    expect(
      tester.getTopLeft(find.text('Notes', findRichText: true)).dy,
      greaterThan(first.dy),
    );

    final counter = find.byKey(const ValueKey('outcome-required-counter'));
    expect(
      tester.widget<Text>(counter).data,
      '0 ${AppStrings.of} 2 ${AppStrings.requiredAnswered}',
    );

    // Three options: a segmented control.
    await tester.tap(find.text('Recovered'));
    await tester.pump();
    expect(
      tester.widget<Text>(counter).data,
      '1 ${AppStrings.of} 2 ${AppStrings.requiredAnswered}',
    );

    expect(find.byKey(const ValueKey('outcome-submit')), findsOneWidget);
    expect(find.text(AppStrings.cancel), findsOneWidget);
  }, variant: _widths);

  testWidgets('desktop outcome: submitted answers are read only', (
    tester,
  ) async {
    await _pump(
      tester,
      _FakeRepo([
        _q(1, 'Outcome of the patient', 'string', answer: 'Recovered'),
        _q(2, 'Creatinine at discharge', 'string', answer: '1.4'),
      ], submitted: true),
    );

    expect(find.text(AppStrings.submittedLabel), findsOneWidget);
    expect(find.text('Recovered'), findsOneWidget);
    expect(find.text('1.4'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    expect(find.textContaining(AppStrings.submitBy), findsOneWidget);
    expect(find.byKey(const ValueKey('outcome-submit')), findsNothing);
  }, variant: _widths);
}
