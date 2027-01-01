import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_critical_section.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_resume_drafts_section.dart';
import 'package:egy_akin/features/v4_completeness/domain/all_normal.dart';
import 'package:egy_akin/features/v4_completeness/domain/completeness.dart';
import 'package:egy_akin/features/v4_completeness/presentation/pages/review_screen.dart';
import 'package:egy_akin/features/v4_completeness/presentation/widgets/all_normal_button.dart';
import 'package:egy_akin/features/v4_completeness/presentation/widgets/home_follow_up_due_section.dart';
import 'package:egy_akin/features/v4_completeness/presentation/widgets/submitted_sections_card.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

/// Phone width plus the desktop widths.
final _widths = ValueVariant<double>({390, 1000});

Future<void> pumpDesktop(WidgetTester tester, Widget page) async {
  final size = Size(_widths.currentValue!, 1000);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DesktopShellScope(
      active: size.width >= 900,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: ScreenUtilInit(
          designSize: responsiveDesignSize(size),
          builder: (_, __) => MaterialApp(home: page),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

const _withIssues = CompletenessReport(
  percent: 72,
  sections: [
    SectionMissing(
      sectionId: '4',
      name: 'Labs',
      missing: [MissingQuestion(questionId: '71', question: 'Serum potassium')],
    ),
  ],
  warnings: [
    ReviewWarning(
      message: 'Dialysis is marked but no AKI stage is set.',
      questionIds: ['120'],
      sectionId: '5',
    ),
  ],
);

void main() {
  testWidgets('a draft says how far it is in one short line', (tester) async {
    Widget section(PatientHomeDataModel draft) => SingleChildScrollView(
      child: HomeResumeDraftsSection(isDark: false, drafts: [draft]),
    );
    await pumpDesktop(
      tester,
      section(
        const PatientHomeDataModel(
          id: 1,
          name: 'Case A',
          completenessPercent: 10,
          missingCount: 52,
          minimumComplete: false,
          sectionsCompleted: 1,
          sectionsTotal: 37,
        ),
      ),
    );
    expect(find.text('10% complete · 52 missing'), findsOneWidget);
    expect(find.text('10%'), findsOneWidget);
    expect(find.textContaining('Below minimum case'), findsNothing);
    expect(find.textContaining('1/37'), findsNothing);

    // A server without the v4 numbers still counts sections.
    await pumpDesktop(
      tester,
      section(
        const PatientHomeDataModel(
          id: 1,
          name: 'Case A',
          sectionsCompleted: 3,
          sectionsTotal: 9,
        ),
      ),
    );
    expect(find.text('3/9'), findsOneWidget);
    expect(find.text('3 of 9 sections'), findsOneWidget);
  }, variant: _widths);

  testWidgets('critical cases come with their reason', (tester) async {
    CriticalCaseModel? opened;
    await pumpDesktop(
      tester,
      Scaffold(
        body: HomeCriticalSection(
          isDark: false,
          cases: const [
            CriticalCaseModel(patientId: 7, title: 'Potassium 6.6 yesterday.'),
          ],
          onOpen: (item) => opened = item,
        ),
      ),
    );
    expect(find.text('Patient #7'), findsOneWidget);
    await tester.tap(find.text('Potassium 6.6 yesterday.'));
    expect(opened?.patientId, 7);
  }, variant: _widths);

  testWidgets('review with issues: go to field first, submit anyway works', (
    tester,
  ) async {
    String? went;
    bool? submittedWithMissing;
    await pumpDesktop(
      tester,
      ReviewScreen(
        load: () async => _withIssues,
        onGoToField: (s, q) => went = '$s/$q',
        onSubmit: ({required withMissing}) async =>
            submittedWithMissing = withMissing,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Serum potassium'), findsOneWidget);
    expect(
      find.text('Dialysis is marked but no AKI stage is set.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('review-final-submit')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('review-go-to-field')));
    expect(went, '4/71');

    await tester.tap(find.byKey(const ValueKey('missing-71')));
    expect(went, '4/71');

    await tester.ensureVisible(
      find.byKey(const ValueKey('review-submit-anyway')),
    );
    await tester.tap(find.byKey(const ValueKey('review-submit-anyway')));
    await tester.pumpAndSettle();
    expect(submittedWithMissing, isNull);
    await tester.tap(find.byKey(const ValueKey('submit-confirm')));
    await tester.pumpAndSettle();
    expect(submittedWithMissing, isTrue);
  }, variant: _widths);

  testWidgets('a colleague on the team reviews, its doctor submits', (
    tester,
  ) async {
    for (final report in [
      _withIssues,
      const CompletenessReport(percent: 100),
    ]) {
      await pumpDesktop(
        tester,
        ReviewScreen(
          key: ValueKey(report.percent),
          load: () async => report,
          canSubmit: false,
          onGoToField: (_, __) {},
          onSubmit: ({required withMissing}) async => fail('not theirs'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('review-submit-anyway')), findsNothing);
      expect(find.byKey(const ValueKey('review-final-submit')), findsNothing);
      expect(
        find.byKey(const ValueKey('review-owner-submits')),
        findsOneWidget,
      );
    }
    expect(find.byKey(const ValueKey('review-go-to-field')), findsNothing);
  }, variant: _widths);

  testWidgets('review lists the sections being submitted on the desktop only', (
    tester,
  ) async {
    var asked = 0;
    await pumpDesktop(
      tester,
      ReviewScreen(
        load: () async => const CompletenessReport(percent: 100),
        loadSections: () async {
          asked++;
          return const [
            SubmittedSection(id: '4', name: 'Labs', answered: 3, total: 5),
            SubmittedSection(id: '5', name: 'History', answered: 1, total: 2),
          ];
        },
        onGoToField: (_, __) {},
        onSubmit: ({required withMissing}) async {},
      ),
    );
    await tester.pumpAndSettle();
    final desktop = _widths.currentValue! >= 900;
    expect(asked, desktop ? 1 : 0);
    expect(
      find.byKey(const ValueKey('submitted-section-4')),
      desktop ? findsOneWidget : findsNothing,
    );
    expect(find.text('All required answers are in.'), findsOneWidget);
    if (desktop) {
      expect(find.text('3 of 5 answered'), findsOneWidget);
      // Only optional questions are empty: no section looks unfinished.
      expect(find.byIcon(Icons.circle_outlined), findsNothing);
    }
    expect(find.byKey(const ValueKey('review-final-submit')), findsOneWidget);
  }, variant: _widths);

  testWidgets('review still works when the sections cannot load', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      ReviewScreen(
        load: () async => const CompletenessReport(percent: 100),
        loadSections: () async => throw Exception('offline'),
        onGoToField: (_, __) {},
        onSubmit: ({required withMissing}) async {},
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('submitted-sections')), findsNothing);
    expect(find.byKey(const ValueKey('review-final-submit')), findsOneWidget);
  }, variant: _widths);

  test('submitted sections come from the form, without empty ones', () {
    final form = PatientForm.fromResponse(
      jsonDecode(
        File(
          'test/fixtures/api/v4/contract/patient-form.json',
        ).readAsStringSync(),
      ),
    );
    final sections = SubmittedSection.of(form);
    expect(sections, isNotEmpty);
    for (final s in sections) {
      expect(s.total, greaterThan(0), reason: s.name);
      expect(s.answered, lessThanOrEqualTo(s.total), reason: s.name);
    }
  });

  testWidgets('review with nothing missing offers final submit', (
    tester,
  ) async {
    bool? submittedWithMissing;
    await pumpDesktop(
      tester,
      ReviewScreen(
        load: () async => const CompletenessReport(percent: 100),
        onGoToField: (_, __) {},
        onSubmit: ({required withMissing}) async =>
            submittedWithMissing = withMissing,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(find.byKey(const ValueKey('review-submit-anyway')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('review-final-submit')));
    await tester.pumpAndSettle();
    expect(submittedWithMissing, isNull);
    expect(find.text('Nothing missing'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('submit-confirm')));
    await tester.pumpAndSettle();
    expect(submittedWithMissing, isFalse);
  }, variant: _widths);

  testWidgets('a submit refused for a missing answer shows which one', (
    tester,
  ) async {
    var report = const CompletenessReport(percent: 100);
    await pumpDesktop(
      tester,
      ReviewScreen(
        patientLine: 'Ahmed Ali',
        load: () async => report,
        onGoToField: (_, __) {},
        onSubmit: ({required withMissing}) async {
          report = _withIssues;
          throw const PatientApiException(
            PatientApiFailure.invalid,
            message: 'Answer these first.',
            code: 'minimum_case_missing',
          );
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Go to Serum potassium'), findsNothing);
    final submit = find.byKey(const ValueKey('review-final-submit'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('submit-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Answer these first.'), findsOneWidget);
    expect(find.text('Go to Serum potassium'), findsOneWidget);
  }, variant: _widths);

  testWidgets('the submit asks first: who, which registry, how many missing', (
    tester,
  ) async {
    var submits = 0;
    await pumpDesktop(
      tester,
      ReviewScreen(
        patientLine: 'Ahmed Ali · 58 y · AKI · Dec 2026',
        patientName: 'Ahmed Ali',
        registryName: 'AKI · Dec 2026',
        load: () async => _withIssues,
        onGoToField: (_, __) {},
        onSubmit: ({required withMissing}) async => submits++,
      ),
    );
    await tester.pumpAndSettle();
    // Under the title on the phone too.
    expect(find.text('Ahmed Ali · 58 y · AKI · Dec 2026'), findsOneWidget);
    expect(find.text('Go to Serum potassium'), findsOneWidget);

    final submit = find.byKey(const ValueKey('review-submit-anyway'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Submit AKI · Dec 2026?'), findsOneWidget);
    expect(find.text('Ahmed Ali'), findsOneWidget);
    expect(find.text('Missing answers: 1'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('submit-back')));
    await tester.pumpAndSettle();
    expect(submits, 0);

    // Outside the question is "no" as well.
    await tester.tap(submit);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(submits, 0);

    await tester.tap(submit);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('submit-confirm')));
    await tester.pumpAndSettle();
    expect(submits, 1);
    expect(tester.takeException(), isNull);
  }, variant: _widths);

  testWidgets('critical alerts come before the missing answers, the others after'
      ' them; missing ones start folded', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      ReviewScreen(
        load: () async => CompletenessReport(
          percent: 40,
          sections: [
            for (final s in ['4', '6'])
              SectionMissing(
                sectionId: s,
                name: 'Section $s',
                missing: [
                  for (var i = 0; i < 4; i++)
                    MissingQuestion(questionId: '$s$i', question: 'Q$s$i'),
                ],
              ),
          ],
          insights: const [
            ReviewWarning(message: 'No urine ACR this year', severity: 'info'),
            ReviewWarning(message: 'Potassium is high', severity: 'critical'),
          ],
        ),
        onGoToField: (_, __) {},
        onSubmit: ({required withMissing}) async {},
      ),
    );
    await tester.pumpAndSettle();
    final section = find.byKey(const ValueKey('missing-section-4'));
    expect(
      tester.getTopLeft(find.text('Potassium is high')).dy,
      lessThan(tester.getTopLeft(section).dy),
    );
    expect(
      tester.getTopLeft(find.text('No urine ACR this year')).dy,
      greaterThan(tester.getTopLeft(section).dy),
    );
    expect(
      find.text('Required answers missing: 8. Points to look at: 2.'),
      findsOneWidget,
    );
    expect(find.text('Q40'), findsNothing);
    await tester.ensureVisible(section);
    await tester.tap(section);
    await tester.pumpAndSettle();
    expect(find.text('Q40'), findsOneWidget);
    expect(find.text('Q60'), findsNothing);
  }, variant: _widths);

  testWidgets('what waits for the discharge is listed apart and never '
      'counted as missing', (tester) async {
    String? went;
    await pumpDesktop(
      tester,
      ReviewScreen(
        load: () async => CompletenessReport.fromResponse({
          'data': {
            'percent': 100,
            'missing_count': 0,
            'sections': <Object>[],
            'after_discharge': [
              {
                'section_id': 8,
                'name': 'Outcome',
                'missing': [
                  {'question_id': 79, 'question': 'Outcome of the patient'},
                ],
              },
            ],
            'discharge_points': [
              {'label': 'AKI stage', 'value': 'Stage 2', 'done': true},
              {
                'label': 'Follow-up plan',
                'done': false,
                'question_id': 12,
                'section_id': 8,
              },
            ],
          },
        }),
        onGoToField: (s, q) => went = '$s/$q',
        onSubmit: ({required withMissing}) async {},
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('All required answers are in.'), findsOneWidget);
    expect(find.byKey(const ValueKey('review-final-submit')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('review-after-discharge')),
      findsOneWidget,
    );
    expect(find.text('1 of 2'), findsOneWidget);
    expect(find.text('Stage 2'), findsOneWidget);
    final plan = find.byKey(const ValueKey('discharge-point-1'));
    await tester.ensureVisible(plan);
    await tester.tap(plan);
    expect(went, '8/12');
  }, variant: _widths);

  testWidgets('a long question is not squeezed into the button', (
    tester,
  ) async {
    late BuildContext context;
    await pumpDesktop(
      tester,
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox.shrink();
        },
      ),
    );
    expect(goToQuestionLabel(context, 'Weight'), 'Go to Weight');
    expect(
      goToQuestionLabel(context, 'Did the patient take any of these drugs?'),
      'Go to the first missing answer',
    );
  }, variant: _widths);

  testWidgets('after the submit nothing locked is offered', (tester) async {
    await pumpDesktop(
      tester,
      SubmitSummaryScreen(
        report: _withIssues.onlyOpen({'99'}),
        lockedMissing: 1,
        onAddMissing: (_, __) {},
        onDone: () {},
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Serum potassium'), findsNothing);
    expect(find.text('Add missing now'), findsNothing);
    expect(find.byKey(const ValueKey('summary-locked-missing')), findsOneWidget);
    expect(find.text('1 missing'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
  }, variant: _widths);

  testWidgets('submit summary shows the follow-up date', (tester) async {
    var done = false;
    await pumpDesktop(
      tester,
      SubmitSummaryScreen(
        report: CompletenessReport(
          percent: 72,
          followUpDate: DateTime(2027, 3, 18),
          sections: _withIssues.sections,
        ),
        onAddMissing: (_, __) {},
        onDone: () => done = true,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('18 Mar 2027'), findsOneWidget);
    expect(find.text('Serum potassium'), findsOneWidget);
    await tester.tap(find.text('Done').last);
    expect(done, isTrue);
  }, variant: _widths);

  testWidgets('all normal fills empty answers and undo clears them', (
    tester,
  ) async {
    final answers = <String, dynamic>{'1': 'Yes', '2': null};
    Set<String>? undone;
    await pumpDesktop(
      tester,
      Scaffold(
        body: AllNormalButton(
          sectionId: '3',
          questions: const [
            NormalValueQuestion(questionId: '1', normalValue: 'No'),
            NormalValueQuestion(questionId: '2', normalValue: 'Normal'),
          ],
          currentAnswers: () => answers,
          onFill: answers.addAll,
          onUndo: (ids) {
            undone = ids;
            ids.forEach(answers.remove);
          },
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('all-normal-3')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(answers, {'1': 'Yes', '2': 'Normal'});
    expect(find.text('Undo'), findsOneWidget);
    tester.widget<SnackBarAction>(find.byType(SnackBarAction)).onPressed();
    await tester.pump();
    expect(undone, {'2'});
    expect(answers, {'1': 'Yes'});
  }, variant: _widths);

  testWidgets('follow-up due section is hidden when empty', (tester) async {
    await pumpDesktop(
      tester,
      HomeFollowUpDueSection(isDark: false, patients: const [], onOpen: (_) {}),
    );
    expect(find.byKey(const ValueKey('home-follow-up-due')), findsNothing);

    PatientHomeDataModel? opened;
    var viewedAll = false;
    await pumpDesktop(
      tester,
      SingleChildScrollView(
        child: HomeFollowUpDueSection(
          isDark: false,
          patients: [
            PatientHomeDataModel(
              id: 9,
              name: 'Case A',
              followUpDate: DateTime.now()
                  .subtract(const Duration(days: 1))
                  .toIso8601String(),
            ),
          ],
          onOpen: (p) => opened = p,
          totalCount: 5,
          onViewAll: () => viewedAll = true,
        ),
      ),
    );
    expect(find.text('Case A'), findsOneWidget);
    expect(find.text('Overdue by 1 day'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    await tester.tap(find.text('Case A'));
    expect(opened?.id, 9);
    await tester.tap(find.text(AppStrings.viewAll));
    expect(viewedAll, isTrue);
  }, variant: _widths);

  testWidgets('follow-up due section opens the weekly list', (tester) async {
    Widget section({VoidCallback? weekly}) => SingleChildScrollView(
      child: HomeFollowUpDueSection(
        isDark: false,
        patients: const [PatientHomeDataModel(id: 9, name: 'Case A')],
        onOpen: (_) {},
        onOpenWeeklyList: weekly,
      ),
    );
    await pumpDesktop(tester, section());
    expect(find.byKey(const ValueKey('home-weekly-list')), findsNothing);

    var opened = 0;
    await pumpDesktop(tester, section(weekly: () => opened++));
    await tester.tap(find.byKey(const ValueKey('home-weekly-list')));
    expect(opened, 1);
  }, variant: _widths);
}
