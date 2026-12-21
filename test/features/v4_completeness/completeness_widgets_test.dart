import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_completeness/domain/all_normal.dart';
import 'package:egy_akin/features/v4_completeness/domain/completeness.dart';
import 'package:egy_akin/features/v4_completeness/presentation/pages/review_screen.dart';
import 'package:egy_akin/features/v4_completeness/presentation/widgets/all_normal_button.dart';
import 'package:egy_akin/features/v4_completeness/presentation/widgets/completeness_ring.dart';
import 'package:egy_akin/features/v4_completeness/presentation/widgets/home_follow_up_due_section.dart';
import 'package:egy_akin/features/v4_completeness/presentation/widgets/submitted_sections_card.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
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
  testWidgets('draft pills show only with v4 values', (tester) async {
    await pumpDesktop(tester, const DraftCompletenessPills());
    expect(find.byKey(const ValueKey('draft-missing-pill')), findsNothing);
    expect(find.byKey(const ValueKey('draft-minimum-pill')), findsNothing);

    await pumpDesktop(
      tester,
      const DraftCompletenessPills(missingCount: 3, minimumComplete: false),
    );
    expect(find.byKey(const ValueKey('draft-missing-pill')), findsOneWidget);
    expect(find.byKey(const ValueKey('draft-minimum-pill')), findsOneWidget);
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
    expect(submittedWithMissing, isTrue);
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
    expect(find.text('All required answers are filled in.'), findsOneWidget);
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
    expect(submittedWithMissing, isFalse);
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
    await pumpDesktop(
      tester,
      SingleChildScrollView(
        child: HomeFollowUpDueSection(
          isDark: false,
          patients: const [
            PatientHomeDataModel(
              id: 9,
              name: 'Case A',
              followUpDate: '2027-01-05',
            ),
          ],
          onOpen: (p) => opened = p,
          totalCount: 5,
        ),
      ),
    );
    expect(find.text('Case A'), findsOneWidget);
    expect(find.text('5 Jan'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    await tester.tap(find.text('Case A'));
    expect(opened?.id, 9);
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
