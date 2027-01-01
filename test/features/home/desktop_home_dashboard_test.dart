import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_attention_list.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_dashboard.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_patients_table.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_week_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

const _draft = PatientHomeDataModel(
  id: 1,
  name: 'Draft Patient',
  sectionsCompleted: 2,
  sectionsTotal: 5,
  sections: SectionHomeDataModel(submitStatus: false),
);
const _pending = PatientHomeDataModel(
  id: 2,
  name: 'Outcome Patient',
  hospital: 'Cairo Uni',
  egfr: 25,
  egfrDelta: -3,
  bmi: 24.2,
  age: 61,
  sections: SectionHomeDataModel(submitStatus: true, outcomeStatus: false),
);
const _consult = GetCurrentDoctorConsultationModelResponse(
  id: '9',
  doctorFirstName: 'Sara',
  doctorLastName: 'Ali',
  patientName: 'Consult Patient',
);

const _home = HomeModelResponse(
  doctorPatientCount: '12',
  allPatientCount: '340',
  pendingOutcomeCount: '4',
  scoreValue: '150',
  data: HomeDataModelResponse(
    currentPatients: [_draft, _pending],
    allPatients: [_pending],
    pendingOutcomes: [_pending],
    pendingConsultations: [_consult],
    weekRecap: WeekRecapModel(
      patientsAdded: 3,
      allPatientsAdded: 20,
      outcomesSubmitted: 2,
      pointsEarned: 15,
    ),
  ),
);

class _Log {
  final calls = <String>[];
  DesktopHomeActions get actions => DesktopHomeActions(
        onSearch: () => calls.add('search'),
        onNotifications: () => calls.add('notifications'),
        onResumeDraft: (p) => calls.add('resume ${p.id}'),
        onAddOutcome: (p) => calls.add('addOutcome ${p.id}'),
        onOpenCase: (id) => calls.add('case $id'),
        onOpenConsultation: (c) => calls.add('consult ${c.id}'),
        onViewAllDrafts: () => calls.add('allDrafts'),
        onViewAllOutcomes: () => calls.add('allOutcomes'),
        onViewAllConsultations: () => calls.add('allConsults'),
        onViewAllFollowUps: () => calls.add('allFollowUps'),
        onScore: () => calls.add('score'),
        onSeeAllPatients: () => calls.add('allPatients'),
        onPatientTap: (p, {required isAllDataOpen}) =>
            calls.add('patient ${p.id} $isAllDataOpen'),
        onOutcomeTap: (p, {required isAllDataOpen}) =>
            calls.add('outcome ${p.id} $isAllDataOpen'),
        onCommentTap: (p, {required isAllDataOpen}) =>
            calls.add('comment ${p.id} $isAllDataOpen'),
      );
}

Future<_Log> _pump(
  WidgetTester tester, {
  double width = 1440,
  Widget? ownHome,
  HomeModelResponse home = _home,
}) async {
  tester.view.physicalSize = Size(width, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final log = _Log();
  await tester.pumpWidget(
    BlocProvider<LocalizationBloc>(
      create: (_) => LocalizationBloc(),
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: DesktopHomeDashboard(
              homeData: home,
              doctor: const DoctorModel(firstName: 'Mona'),
              drafts: const [_draft],
              hasUnreadNotifications: true,
              banners: const SizedBox(),
              adminSection: const SizedBox(),
              actions: log.actions,
              ownHome: ownHome,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return log;
}

void main() {
  setUpAll(() => initializeDateFormatting());
  setUp(
    () => PermissionHelper.setGrantedForTest({AppPermissions.viewAllPatients}),
  );
  tearDown(PermissionHelper.clearCache);

  testWidgets('without view-all-patients nothing shows the platform total', (
    tester,
  ) async {
    PermissionHelper.setGrantedForTest({});
    await _pump(tester);
    expect(find.byType(AppKpiTile), findsNWidgets(3));
    expect(find.text('340'), findsNothing);
    expect(find.textContaining('All patients'), findsNothing);
    expect(find.textContaining('340'), findsNothing);
  });

  testWidgets('a data assistant gets their own Home, not a doctor’s zeros', (
    tester,
  ) async {
    await _pump(tester, ownHome: const Text('cases to enter'));
    expect(find.text('cases to enter'), findsOneWidget);
    expect(find.byType(AppKpiTile), findsNothing);
    expect(find.byType(DesktopPatientsTable), findsNothing);
    expect(find.byType(DesktopWeekCard), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('KPI tiles show the home counts and weekly gains', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.byType(AppKpiTile), findsNWidgets(4));
    expect(find.text('12'), findsOneWidget);
    expect(find.text('340'), findsOneWidget);
    expect(find.text('+3'), findsOneWidget);
    expect(find.text('+20'), findsOneWidget);
    expect(find.text('+15'), findsOneWidget);
  });

  testWidgets('KPI tiles open their lists and the points', (tester) async {
    final log = await _pump(tester);
    for (final label in [
      AppStrings.myPatients,
      AppStrings.pendingOutcomesLabel,
      AppStrings.score,
    ]) {
      await tester.tap(
        find.descendant(
          of: find.byType(AppKpiTile),
          matching: find.text(label),
        ),
      );
    }
    expect(log.calls, ['allPatients', 'allOutcomes', 'score']);
  });

  testWidgets('attention rows run the phone handlers', (tester) async {
    final log = await _pump(tester);
    await tester.tap(find.widgetWithText(AppButton, AppStrings.resumeLabel));
    await tester.tap(
      find.widgetWithText(AppButton, AppStrings.addOutcomeLabel),
    );
    await tester.tap(find.widgetWithText(AppButton, AppStrings.reply));
    expect(log.calls, ['resume 1', 'addOutcome 2', 'consult 9']);
  });

  testWidgets('filters narrow the attention list', (tester) async {
    final log = await _pump(tester);
    await tester.tap(find.textContaining(AppStrings.draftsLabel).first);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppButton, AppStrings.reply), findsNothing);
    expect(
      find.widgetWithText(AppButton, AppStrings.resumeLabel),
      findsOneWidget,
    );
    await tester.tap(find.text(AppStrings.viewAll).first);
    expect(log.calls, ['allDrafts']);
  });

  testWidgets('patients table switches to All and passes isAllDataOpen', (
    tester,
  ) async {
    final log = await _pump(tester);
    expect(find.text('Draft Patient'), findsWidgets);
    // Tab labels carry the patient totals; the card says how many it shows.
    expect(find.text('${AppStrings.myPatients}  12'), findsOneWidget);
    expect(find.text('${AppStrings.allPatients}  340'), findsOneWidget);
    expect(find.textContaining('of 12'), findsOneWidget);
    await tester.tap(find.textContaining(AppStrings.allPatients).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.commentLabel));
    expect(log.calls, ['comment 2 true']);
  });

  testWidgets('header buttons open search and notifications', (tester) async {
    final log = await _pump(tester);
    await tester.tap(find.text(AppStrings.searchPatientsDoctorsAndDoses));
    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    expect(log.calls, ['search', 'notifications']);
  });

  testWidgets('side column stacks below on narrow content', (tester) async {
    await _pump(tester, width: 900);
    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.thisWeek), findsWidgets);
  });

  testWidgets('one column keeps This week above the patients table', (
    tester,
  ) async {
    // 1280 window minus the sidebar is too narrow for the side column.
    await _pump(tester, width: 1000);
    final week = tester.getTopLeft(find.byType(DesktopWeekCard)).dy;
    final table = tester.getTopLeft(find.byType(DesktopPatientsTable)).dy;
    final kpis = tester.getTopLeft(find.byType(AppKpiTile).first).dy;
    expect(week, greaterThan(kpis));
    expect(week, lessThan(table));
  });

  testWidgets('two columns put This week beside the main column', (
    tester,
  ) async {
    await _pump(tester);
    final week = tester.getTopLeft(find.byType(DesktopWeekCard));
    final table = tester.getTopLeft(find.byType(DesktopPatientsTable));
    expect(week.dx, greaterThan(table.dx));
  });

  testWidgets('two columns: the patients follow the attention list, beside '
      'the side column', (tester) async {
    await _pump(tester);
    expect(tester.takeException(), isNull);
    final attention = tester.getRect(find.byType(DesktopAttentionList));
    final table = tester.getRect(find.byType(DesktopPatientsTable));
    final week = tester.getRect(find.byType(DesktopWeekCard));
    expect(table.top, greaterThanOrEqualTo(attention.bottom));
    expect(table.top - attention.bottom, lessThan(40));
    expect(table.left, attention.left);
    expect(table.right, lessThan(week.left));
  });

  testWidgets('beside the side cards five patients, in one column eight', (
    tester,
  ) async {
    final home = _home.copyWith(
      data: _home.data!.copyWith(
        currentPatients: [
          for (var i = 0; i < 9; i++)
            _draft.copyWith(id: 50 + i, name: 'Row $i'),
        ],
      ),
    );
    Finder rows() => find.descendant(
      of: find.byType(DesktopPatientsTable),
      matching: find.textContaining(RegExp(r'^Row \d')),
    );
    await _pump(tester, home: home);
    expect(rows(), findsNWidgets(5));
    // The window gets narrower: the same page, now one column.
    await _pump(tester, width: 1000, home: home);
    expect(rows(), findsNWidgets(8));
  });

  test('eGFR colours', () {
    final t = AppPalette.light;
    expect(egfrColor(t, 25), t.danger);
    expect(egfrColor(t, 45), t.warningText);
    expect(egfrColor(t, 60), t.successText);
  });
}
