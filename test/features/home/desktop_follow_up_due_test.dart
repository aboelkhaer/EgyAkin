import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_attention_list.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

String _day(int fromToday) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + fromToday).toIso8601String();
}

DesktopHomeActions _actions(
  ValueChanged<String> onOpenCase, {
  VoidCallback? onFollowUps,
}) =>
    DesktopHomeActions(
      onSearch: () {},
      onNotifications: () {},
      onResumeDraft: (_) {},
      onOpenCase: onOpenCase,
      onAddOutcome: (_) {},
      onOpenConsultation: (_) {},
      onViewAllDrafts: () {},
      onViewAllOutcomes: () {},
      onViewAllConsultations: () {},
      onViewAllFollowUps: onFollowUps ?? () {},
      onScore: () {},
      onSeeAllPatients: () {},
      onPatientTap: (_, {required isAllDataOpen}) {},
      onOutcomeTap: (_, {required isAllDataOpen}) {},
      onCommentTap: (_, {required isAllDataOpen}) {},
    );

void main() {
  testWidgets('v3 (no follow-up list): no follow-up filter or rows', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: DesktopAttentionList(
            drafts: const [],
            outcomes: const [],
            consultations: const [],
            actions: _actions((_) {}),
          ),
        ),
      ),
    );
    expect(find.textContaining('3-month follow-up'), findsNothing);
  }, variant: desktopWidths);

  testWidgets('what waits, in the order a doctor should see it', (
    tester,
  ) async {
    final opened = <String>[];
    var allFollowUps = 0;
    await pumpDesktop(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: DesktopAttentionList(
            criticalCases: const [
              CriticalCaseModel(
                patientId: 7,
                name: 'Critical',
                title: 'Potassium 6.6 yesterday. No repeat recorded.',
                more: 1,
              ),
            ],
            consultations: const [
              GetCurrentDoctorConsultationModelResponse(
                id: '1',
                doctorFirstName: 'Consult',
              ),
            ],
            followUpDue: [
              PatientHomeDataModel(
                id: 9,
                name: 'Late',
                followUpDate: _day(-3),
              ),
              PatientHomeDataModel(id: 10, name: 'Now', followUpDate: _day(0)),
            ],
            followUpCount: 5,
            outcomes: const [PatientHomeDataModel(id: 11, name: 'Outcome P')],
            drafts: const [
              PatientHomeDataModel(
                id: 12,
                name: 'Draft P',
                completenessPercent: 10,
                missingCount: 52,
                minimumComplete: false,
              ),
              PatientHomeDataModel(id: 13, name: 'Hidden draft'),
            ],
            draftCount: 30,
            actions: _actions(opened.add, onFollowUps: () => allFollowUps++),
          ),
        ),
      ),
    );

    final rows = tester.widgetList<AppListRow>(find.byType(AppListRow));
    expect(rows.map((r) => r.title).toList(), [
      'Critical',
      contains('Consult'),
      'Late',
      'Now',
      'Outcome P',
      'Draft P',
    ]);
    // The server's numbers, not the length of the short lists.
    expect(find.text('All  38'), findsOneWidget);
    expect(find.text('Drafts  30'), findsOneWidget);

    final danger = tester.element(find.byType(DesktopAttentionList)).tokens.danger;
    final byTitle = {for (final r in rows) r.title: r};
    expect(byTitle['Critical']!.subtitle, contains('More alerts: 1'));
    expect(byTitle['Critical']!.subtitleColor, danger);
    expect(byTitle['Late']!.subtitle, contains('Overdue by 3 days'));
    expect(byTitle['Late']!.subtitleColor, danger);
    expect(byTitle['Now']!.subtitle, contains('Due today'));
    expect(byTitle['Draft P']!.subtitle, contains('10% complete · 52 missing'));
    expect(find.textContaining('Below minimum case'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('desktop-critical-7')));
    await tester.tap(find.byKey(const ValueKey('desktop-follow-up-9')));
    expect(opened, ['7', '9']);

    await tester.ensureVisible(find.byKey(const ValueKey('attention-more')));
    await tester.tap(find.byKey(const ValueKey('attention-more')));
    await tester.pump();
    expect(find.text('Hidden draft'), findsOneWidget);
    expect(find.byKey(const ValueKey('attention-more')), findsNothing);

    // What was only counted opens from the whole list too.
    final whole = find.byKey(const ValueKey('attention-view-all'));
    await tester.ensureVisible(whole);
    await tester.tap(
      find.descendant(of: whole, matching: find.text('3-month follow-up  5')),
    );
    expect(allFollowUps, 1);

    await tester.ensureVisible(find.text('3-month follow-up  5').first);
    await tester.tap(find.text('3-month follow-up  5').first);
    await tester.pump();
    await tester.tap(find.text(AppStrings.viewAll));
    expect(allFollowUps, 2);
  }, variant: desktopWidths);
}
