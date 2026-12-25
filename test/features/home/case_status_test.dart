import 'package:egy_akin/app/shared/widgets/case_status_view.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

void main() {
  test('the server decides the status; an older one sends only the submit', () {
    CaseStatus of(Map<String, dynamic> json) =>
        CaseStatus.of(SectionHomeDataModel.fromJson(json));
    expect(of({'case_status': 'follow_up_due'}), CaseStatus.followUpDue);
    expect(
      of({'case_status': 'draft', 'submit_status': true}),
      CaseStatus.draft,
    );
    expect(of({'submit_status': true}), CaseStatus.submitted);
    expect(of({'submit_status': false}), CaseStatus.draft);
    expect(CaseStatus.of(null), CaseStatus.draft);
  });

  testWidgets('a submitted case without its outcome says so', (tester) async {
    Future<void> pump(bool missing) => pumpDesktop(
      tester,
      CaseStatusPill(
        sections: SectionHomeDataModel(
          caseStatus: 'submitted',
          outcomeMissing: missing,
        ),
      ),
    );
    final note = find.byKey(const ValueKey('case-outcome-missing'));
    await pump(true);
    expect(find.text('Submitted'), findsOneWidget);
    expect(note, findsOneWidget);
    await pump(false);
    expect(note, findsNothing);
  }, variant: desktopWidths);
}
