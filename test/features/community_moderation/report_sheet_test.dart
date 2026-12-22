import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community_moderation/data/community_report_api.dart';
import 'package:egy_akin/features/community_moderation/presentation/community_moderation.dart';
import 'package:egy_akin/features/community_moderation/presentation/report_sheet.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';
import 'moderation_harness.dart';

const _post = ModerationTarget(
  type: ReportItemType.post,
  id: 340,
  authorId: 57,
  authorName: 'Sara Adel',
);

final _send = find.byKey(const ValueKey('report-send'));

Widget _opener(ModerationTarget target) => Scaffold(
  body: Builder(
    builder: (context) => TextButton(
      onPressed: () => onModerationSelected(context, kReportMenuValue, target),
      child: const Text('open'),
    ),
  ),
);

void main() {
  late FakeReportApi reports;
  late FakeBlockApi blocks;

  setUp(() => (reports, blocks) = registerModerationFakes());
  tearDown(() => sl.reset());

  Future<void> open(
    WidgetTester tester, [
    ModerationTarget target = _post,
  ]) async {
    await pumpPhone(tester, _opener(target));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('reasons are in the server order; send needs a reason', (
    tester,
  ) async {
    await open(tester);
    expect(find.text(AppStrings.reportPost), findsOneWidget);
    final tops = [
      for (final r in FakeReportApi.list)
        tester.getTopLeft(find.text(r.label)).dy,
    ];
    expect(tops, [...tops]..sort());
    await tester.tap(_send);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.reportReasonMissing), findsOneWidget);
    expect(reports.sent, isEmpty);
    await tester.tap(find.text('Spam or advertising'));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.reportReasonMissing), findsNothing);
  });

  testWidgets('a report shows the server message and closes', (tester) async {
    await open(tester);
    await tester.tap(find.text('Spam or advertising'));
    await tester.pump();
    await tester.ensureVisible(_send);
    await tester.tap(_send);
    await tester.pumpAndSettle();
    expect(reports.sent, [(ReportItemType.post, 340, 'spam', '')]);
    expect(find.text(FakeReportApi.thanks), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('report-done')));
    await tester.pumpAndSettle();
    expect(find.byType(ReportSheet), findsNothing);
    expect(blocks.blocked, isEmpty);
  });

  testWidgets('"Something else" asks for a note first', (tester) async {
    await open(tester);
    await tester.tap(find.text('Something else'));
    await tester.pump();
    await tester.ensureVisible(_send);
    await tester.tap(_send);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.reportNoteMissing), findsOneWidget);
    expect(reports.sent, isEmpty);

    await tester.enterText(find.byKey(const ValueKey('report-note')), 'why');
    await tester.pump();
    expect(find.text(AppStrings.reportNoteMissing), findsNothing);
    await tester.ensureVisible(_send);
    await tester.tap(_send);
    await tester.pumpAndSettle();
    expect(reports.sent.single.$4, 'why');
  });

  testWidgets('after a report the doctor can block the author', (tester) async {
    await open(tester);
    await tester.tap(find.text('Spam or advertising'));
    await tester.pump();
    await tester.ensureVisible(_send);
    await tester.tap(_send);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('report-block')));
    await tester.pumpAndSettle();
    expect(find.text('${AppStrings.block} Sara Adel?'), findsOneWidget);
    expect(find.text(AppStrings.blockDoctorDescription), findsOneWidget);
    await confirmBlock(tester);
    expect(blocks.blocked, [57]);
    expect(find.text(AppStrings.doctorBlocked), findsOneWidget);
  });

  testWidgets('no author: report only, no block offered', (tester) async {
    await open(
      tester,
      const ModerationTarget(type: ReportItemType.comment, id: 9),
    );
    expect(find.text(AppStrings.reportComment), findsOneWidget);
    await tester.tap(find.text('Spam or advertising'));
    await tester.pump();
    await tester.ensureVisible(_send);
    await tester.tap(_send);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('report-block')), findsNothing);
  });

  testWidgets('errors stay in the sheet and sending works again', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Spam or advertising'));
    await tester.pump();
    for (final (error, text) in [
      (
        const PatientApiException(
          PatientApiFailure.notFound,
          message: 'Post not found',
        ),
        'Post not found',
      ),
      (
        const PatientApiException(PatientApiFailure.throttled, message: 'x'),
        AppStrings.reportTooMany,
      ),
      (
        const PatientApiException(PatientApiFailure.offline),
        AppStrings.noInternetConnection,
      ),
      (
        const PatientApiException(
          PatientApiFailure.failed,
          message: 'SQLSTATE',
        ),
        'Something went wrong. Try again.',
      ),
    ]) {
      reports.reportError = error;
      await tester.ensureVisible(_send);
      await tester.tap(_send);
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
    }
    reports.reportError = null;
    await tester.ensureVisible(_send);
    await tester.tap(_send);
    await tester.pumpAndSettle();
    expect(find.text(FakeReportApi.thanks), findsOneWidget);
  });

  testWidgets('reasons that fail to load can be tried again', (tester) async {
    reports.reasonsError = const PatientApiException(
      PatientApiFailure.notFound,
      message: 'The route could not be found.',
    );
    await open(tester);
    expect(find.text('Something went wrong. Try again.'), findsOneWidget);
    expect(_send, findsNothing);
    reports.reasonsError = null;
    await tester.tap(find.byKey(const ValueKey('report-retry')));
    await tester.pumpAndSettle();
    expect(find.text('Spam or advertising'), findsOneWidget);
  });

  testWidgets('a failed block says so', (tester) async {
    blocks.fails = true;
    await pumpPhone(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => blockDoctor(context, _post),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await confirmBlock(tester);
    expect(blocks.blocked, isEmpty);
    expect(find.byType(ReportSheet), findsNothing);
  });

  testWidgets('desktop, dark and right to left: the sheet is a window', (
    tester,
  ) async {
    await pumpDesktop(tester, _opener(_post), dark: true, rtl: true);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('nl-window')), findsOneWidget);
    expect(find.text('Spam or advertising'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);
}
