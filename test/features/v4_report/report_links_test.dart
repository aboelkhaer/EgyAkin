import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_report/data/report_links_api.dart';
import 'package:egy_akin/features/v4_report/domain/report_link.dart';
import 'package:egy_akin/features/v4_report/presentation/report_links_card.dart';
import 'package:egy_akin/features/v4_report/presentation/report_links_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import '../own_order.dart';

Object? _data(String name) =>
    (jsonDecode(
          File('test/fixtures/api/v4/contract/$name.json').readAsStringSync(),
        )
        as Map)['data'];

List<ReportLink> _shares() => [
  for (final item in _data('report-shares')! as List)
    ReportLink.fromJson(item)!,
];

class _Api implements ReportLinksApi {
  List<ReportLink> answer = _shares();
  PatientApiException? error;
  PatientApiException? stopError;
  Completer<void>? hold;
  final calls = <String>[];

  @override
  Future<List<ReportLink>> links(String patientId) async {
    calls.add('links $patientId');
    if (error case final error?) throw error;
    return answer;
  }

  @override
  Future<ReportLink> stop(String patientId, int linkId) async {
    calls.add('stop $patientId $linkId');
    await hold?.future;
    if (stopError case final error?) throw error;
    return ReportLink(
      id: linkId,
      status: ReportLinkStatus.revoked,
      revokedAt: DateTime(2026, 12, 19),
    );
  }

  @override
  Future<List<ReportLink>> stopAll(String patientId) async {
    calls.add('stop all $patientId');
    if (stopError case final error?) throw error;
    return [
      for (final item in _data('report-shares-all-revoked')! as List)
        ReportLink.fromJson(item)!,
    ];
  }
}

void main() {
  test('the answers are read, an unknown status can not be stopped', () {
    final links = _shares();
    expect(links.map((l) => l.status), [
      ReportLinkStatus.active,
      ReportLinkStatus.revoked,
      ReportLinkStatus.expired,
      ReportLinkStatus.stopped,
    ]);
    expect(links.first.episodeName, 'AKI');
    expect(links.first.sharedBy, 'Mona Adel');
    expect(links[2].byEmail, isTrue);
    final stopped = ReportLink.fromJson(_data('report-share-revoked'))!;
    expect(stopped.isActive, isFalse);
    expect(stopped.revokedAt, isNotNull);
    expect(
      ReportLink.fromJson({'id': 1, 'status': 'paused'})!.isActive,
      isFalse,
    );
    expect(ReportLink.fromJson({'status': 'active'}), isNull);
  });

  group('the card', () {
    late _Api api;
    late ReportLinksCubit cubit;

    Future<void> pump(WidgetTester tester, {bool rtl = false}) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      cubit = ReportLinksCubit(api, '7');
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => ThemeBloc()),
            BlocProvider(create: (_) => LocalizationBloc()),
          ],
          child: MaterialApp(
            home: Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: NewLookTheme(
                child: Scaffold(
                  body: SingleChildScrollView(
                    child: BlocProvider.value(
                      value: cubit,
                      child: const ReportLinksCard(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    Finder key(String value) => find.byKey(ValueKey(value));

    setUp(() => api = _Api());

    testWidgets('three links first, then all; Stop only on the working one', (
      tester,
    ) async {
      await pump(tester);
      expect(key('report-link-142'), findsOneWidget);
      expect(key('report-link-118'), findsNothing);
      await tester.tap(key('report-links-all'));
      await tester.pumpAndSettle();
      expect(key('report-link-118'), findsOneWidget);
      expect(find.text('Stop'), findsOneWidget);
      expect(key('report-link-stop-142'), findsOneWidget);
      expect(find.textContaining('142-7F3KQ9ZD'), findsOneWidget);
      expect(findDated('Open until 25 Dec'), findsOneWidget);
    });

    testWidgets('stopping asks first and says what it can not take back', (
      tester,
    ) async {
      await pump(tester, rtl: true);
      await tester.tap(key('report-link-stop-142'));
      await tester.pumpAndSettle();
      expect(find.textContaining('PDF'), findsOneWidget);
      await tester.tap(key('nl-question-no'));
      await tester.pumpAndSettle();
      expect(api.calls, ['links 7']);

      api.hold = Completer();
      await tester.tap(key('report-link-stop-142'));
      await tester.pumpAndSettle();
      await tester.tap(key('nl-question-yes'));
      await tester.pump(const Duration(milliseconds: 400));
      // On its way: it can't be asked twice.
      expect(key('report-link-stop-142'), findsNothing);
      api.hold!.complete();
      await tester.pumpAndSettle();
      expect(api.calls.last, 'stop 7 142');
      expect(find.text('Stop'), findsNothing);
      expect(find.text('The link no longer opens the report.'), findsOneWidget);
    });

    testWidgets('all the working links stop at once', (tester) async {
      await pump(tester);
      // One working link has its own Stop.
      expect(key('report-links-stop-all'), findsNothing);
      api.answer = [
        ..._shares(),
        ReportLink.fromJson({'id': 150, 'status': 'active', 'channel': 'copy'})!,
      ];
      await tester.pumpWidget(const SizedBox());
      await pump(tester);
      await tester.tap(key('report-links-stop-all'));
      await tester.pumpAndSettle();
      expect(find.textContaining('2 links still open'), findsOneWidget);
      await tester.tap(key('nl-question-yes'));
      await tester.pumpAndSettle();
      expect(api.calls.last, 'stop all 7');
      expect(find.text('Stop'), findsNothing);
      expect(
        find.text('None of the links opens the report now.'),
        findsOneWidget,
      );
    });

    testWidgets('a link that could not be stopped still offers Stop', (
      tester,
    ) async {
      api.stopError = const PatientApiException(PatientApiFailure.offline);
      await pump(tester);
      await tester.tap(key('report-link-stop-142'));
      await tester.pumpAndSettle();
      await tester.tap(key('nl-question-yes'));
      await tester.pumpAndSettle();
      expect(find.text("Couldn't stop the link. Try again."), findsOneWidget);
      expect(key('report-link-stop-142'), findsOneWidget);
    });

    testWidgets('a link that is gone reads the list again', (tester) async {
      await pump(tester);
      api
        ..stopError = const PatientApiException(
          PatientApiFailure.notFound,
          message: 'This report link was not found.',
        )
        ..answer = _shares().sublist(1);
      await tester.tap(key('report-link-stop-142'));
      await tester.pumpAndSettle();
      await tester.tap(key('nl-question-yes'));
      await tester.pumpAndSettle();
      expect(find.text('This report link was not found.'), findsOneWidget);
      expect(key('report-link-142'), findsNothing);
    });

    testWidgets('nothing for a doctor who does not own the patient, an older '
        'server, or no links', (tester) async {
      for (final failure in [
        PatientApiFailure.forbidden,
        PatientApiFailure.notFound,
        null,
      ]) {
        api
          ..error = failure == null ? null : PatientApiException(failure)
          ..answer = [];
        await pump(tester);
        expect(key('report-links'), findsNothing);
      }
    });

    testWidgets('a failed list offers another try', (tester) async {
      api.error = const PatientApiException(PatientApiFailure.offline);
      await pump(tester);
      expect(find.text("Couldn't load the links."), findsOneWidget);
      api.error = null;
      await tester.tap(key('report-links-retry'));
      await tester.pumpAndSettle();
      expect(key('report-link-142'), findsOneWidget);
      expect(key('report-links-retry'), findsNothing);
    });
  });
}
