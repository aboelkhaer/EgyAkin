import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_attention_list.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

DesktopHomeActions _actions(ValueChanged<PatientHomeDataModel> onResume) =>
    DesktopHomeActions(
      onSearch: () {},
      onNotifications: () {},
      onResumeDraft: onResume,
      onAddOutcome: (_) {},
      onOpenConsultation: (_) {},
      onViewAllDrafts: () {},
      onViewAllOutcomes: () {},
      onViewAllConsultations: () {},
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

  testWidgets('v4 follow-up rows open the case', (tester) async {
    PatientHomeDataModel? opened;
    await pumpDesktop(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: DesktopAttentionList(
            drafts: const [],
            outcomes: const [],
            consultations: const [],
            followUpDue: const [
              PatientHomeDataModel(
                id: 9,
                name: 'Case A',
                followUpDate: '2027-01-05',
              ),
            ],
            actions: _actions((p) => opened = p),
          ),
        ),
      ),
    );
    expect(find.text('Case A'), findsOneWidget);
    expect(find.text('5 Jan'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('desktop-follow-up-9')));
    expect(opened?.id, 9);
  }, variant: desktopWidths);
}
