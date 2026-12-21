import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_labs/domain/lab_trends.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_report/data/report_api.dart';
import 'package:egy_akin/features/v4_report/domain/patient_report.dart';
import 'package:egy_akin/features/v4_report/domain/report_document.dart';
import 'package:egy_akin/features/v4_report/presentation/report_cubit.dart';
import 'package:egy_akin/features/v4_report/presentation/report_tab.dart';
import 'package:flutter_test/flutter_test.dart';
import '../own_order.dart';

Map<String, dynamic> _report({bool masked = false, bool canShare = true}) => {
      'value': true,
      'data': {
        'masked': masked,
        'can_share': canShare,
        'diagnosis': 'Lupus nephritis class IV',
        'episode': {
          'name': 'AKI',
          'admitted_at': '2026-12-03',
          'discharged_at': '2026-12-10',
        },
        'trend_code': 'creatinine',
        'medications': [
          {
            'name': 'Tacrolimus',
            'strength': '1 mg',
            'dose': 1,
            'dose_unit': 'capsule',
            'route': 'Oral',
            'frequency': 'Twice daily',
            'start_date': '2026-12-03',
            'end_date': '2026-12-10',
          },
          {'strength': 'no name'},
        ],
        'follow_up_date': '2026-12-24',
        'note': {
          'text': 'Check potassium.',
          'updated_at': '2026-12-10T09:00:00Z'
        },
        'doctor': {'name': 'Dr. Sara'},
      },
    };

class _Api implements ReportApi {
  final calls = <String>[];
  Map<String, dynamic> body = _report();
  bool failShare = false;
  bool failEmail = false;
  bool failNote = false;
  bool refuseNote = false;

  @override
  Future<PatientReport> report(
    String patientId, {
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
  }) async {
    calls.add('report $episodeId ${scope?.wire} ${lang?.wire}');
    return PatientReport.fromResponse(body);
  }

  @override
  Future<(String?, DateTime?)> saveNote(
    String patientId,
    String note, {
    String? episodeId,
  }) async {
    calls.add('note $note');
    if (failNote) throw const PatientApiException(PatientApiFailure.offline);
    if (refuseNote) {
      throw const PatientApiException(
        PatientApiFailure.invalid,
        message: 'Invalid.',
        errors: {
          'note': ['Write the hidden name again.'],
        },
      );
    }
    return (note.replaceAll('Ahmed', 'A****'), DateTime(2026, 12, 19));
  }

  @override
  Future<ReportShare> share(
    String patientId, {
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
  }) async {
    calls.add('share ${scope?.wire} ${lang?.wire}');
    if (failShare) throw const PatientApiException(PatientApiFailure.forbidden);
    return ReportShare.fromResponse({
      'data': {
        'url': 'https://egyakin.test/r/abc',
        'expires_at': '2026-12-25T00:00:00Z',
        'text': 'Medical report: https://egyakin.test/r/abc',
      },
    });
  }

  @override
  Future<DateTime?> email(
    String patientId,
    String to, {
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
  }) async {
    calls.add('email $to ${scope?.wire} ${lang?.wire}');
    if (failEmail) throw const PatientApiException(PatientApiFailure.offline);
    return DateTime(2026, 12, 25);
  }
}

void main() {
  group('models', () {
    test('report: episode, medicines, note, doctor', () {
      final r = PatientReport.fromResponse(_report());
      expect(r.canShare, true);
      expect(r.episodeName, 'AKI');
      expect(r.medications.length, 1);
      expect(r.medications.single.detail, '1 capsule · Oral · Twice daily');
      expect(r.note, 'Check potassium.');
      expect(r.doctorName, 'Dr. Sara');
      expect(r.trendCode, 'creatinine');
      expect(r.withNote('New', null).note, 'New');
      expect(() => PatientReport.fromResponse({}), throwsFormatException);
    });

    test('a masked report never offers sharing', () {
      final r = PatientReport.fromResponse(_report(masked: true));
      expect(r.masked, true);
      expect(r.canShare, false);
    });

    test('share link and email expiry', () {
      expect(
        () => ReportShare.fromResponse({'data': {}}),
        throwsFormatException,
      );
      expect(
        reportEmailExpiry({
          'data': {'expires_at': '2026-12-25'},
        }),
        DateTime(2026, 12, 25),
      );
    });
  });

  group('cubit', () {
    test('note saved only when changed; share and email tracked', () async {
      final api = _Api();
      final events = <String>[];
      final cubit = ReportCubit(
        api,
        '45',
        episodeId: '7',
        track: (e, p) => events.add('$e ${p['channel']}'),
      );
      addTearDown(cubit.close);
      await cubit.load();
      expect(api.calls, ['report 7 episode en']);
      await cubit.saveNote(' Check potassium. ');
      expect(api.calls.length, 1);
      await cubit.saveNote('Stop NSAIDs');
      expect(cubit.state.note, NoteSave.saved);
      expect(cubit.state.report!.note, 'Stop NSAIDs');
      await cubit.link('copy');
      await cubit.email('p@example.com');
      expect(events, ['report_shared copy', 'report_shared email']);

      // Blur and Save together send it once.
      api.calls.clear();
      await Future.wait([cubit.saveNote('Twice'), cubit.saveNote('Twice')]);
      expect(api.calls, ['note Twice']);

      api.failNote = true;
      await cubit.saveNote('Again');
      expect(cubit.state.note, NoteSave.failed);
    });
  });

  group('screens', () {
    final looks = ValueVariant<(double, bool, bool)>({
      (390, false, false),
      (390, true, true),
      (1280, false, false),
      (1280, true, true),
    });

    Future<ReportCubit> pump(
      WidgetTester tester,
      _Api api, {
      bool canEdit = true,
      List<String>? shared,
      List<String>? opened,
      List<String>? copied,
    }) async {
      final (width, dark, rtl) = looks.currentValue!;
      final size = Size(width, 2000);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = ReportCubit(api, '45');
      addTearDown(cubit.close);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
            BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          ],
          child: ScreenUtilInit(
            designSize: responsiveDesignSize(size),
            builder: (_, __) => MaterialApp(
              theme: ThemeData(
                brightness: dark ? Brightness.dark : Brightness.light,
              ),
              builder: (context, c) => Directionality(
                textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                child: c!,
              ),
              home: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: BlocProvider.value(
                    value: cubit..load(),
                    child: ReportTab(
                      canEdit: canEdit,
                      wide: width >= 900,
                      loadTrend: (code) async => LabSeries.fromResponse({
                        'data': {
                          'code': code,
                          'label': 'Creatinine',
                          'points': [
                            {'value': 2.1, 'date': '2026-12-03'},
                            {'value': 1.2, 'date': '2026-12-10'},
                          ],
                        },
                      }, code: code),
                      shareText: (t, _) async => shared?.add(t),
                      openUrl: (u) => opened?.add(u),
                      copyText: (t) => copied?.add(t),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return cubit;
    }

    Future<void> tap(WidgetTester tester, String key) async {
      final f = find.byKey(ValueKey(key));
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    testWidgets('owner: preview, chart, share, copy, PDF', (tester) async {
      final shared = <String>[], opened = <String>[], copied = <String>[];
      await pump(
        tester,
        _Api(),
        shared: shared,
        opened: opened,
        copied: copied,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Lupus nephritis class IV'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('lab-chart-creatinine')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('report-med-0')), findsOneWidget);
      expect(find.byKey(const ValueKey('report-follow-up')), findsOneWidget);
      expect(find.byKey(const ValueKey('report-owner-only')), findsNothing);
      await tap(tester, 'report-share');
      expect(shared, ['Medical report: https://egyakin.test/r/abc']);
      await tap(tester, 'report-copy');
      expect(copied, ['https://egyakin.test/r/abc']);
      expect(find.text('Link copied'), findsOneWidget);
      await tap(tester, 'report-pdf');
      expect(opened, ['https://egyakin.test/r/abc']);
    }, variant: looks);

    testWidgets('email: checks the address, sends, shows the expiry', (
      tester,
    ) async {
      final api = _Api();
      await pump(tester, api);
      await tap(tester, 'report-email');
      expect(find.byKey(const ValueKey('report-email-sheet')), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('report-email-to')),
          matching: find.byType(EditableText),
        ),
        'not an email',
      );
      await tap(tester, 'report-email-send');
      expect(find.byKey(const ValueKey('report-email-error')), findsOneWidget);
      expect(api.calls.where((c) => c.startsWith('email')), isEmpty);
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('report-email-to')),
          matching: find.byType(EditableText),
        ),
        'patient@example.com',
      );
      await tap(tester, 'report-email-send');
      expect(api.calls.last, 'email patient@example.com file en');
      expect(find.byKey(const ValueKey('report-email-sent')), findsOneWidget);
      expect(findDated('Sent. The link expires on 25 Dec.'), findsOneWidget);
    }, variant: looks);

    testWidgets('note saves when the field loses focus', (tester) async {
      final api = _Api();
      await pump(tester, api);
      final field = find.byKey(const ValueKey('report-note'));
      await tester.ensureVisible(field);
      await tester.tap(field);
      await tester.enterText(field, 'Stop NSAIDs');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(api.calls.last, 'note Stop NSAIDs');
      expect(find.byKey(const ValueKey('report-note-saved')), findsOneWidget);
    }, variant: looks);

    testWidgets('Save sends the note once, without leaving the field', (
      tester,
    ) async {
      final api = _Api();
      await pump(tester, api);
      final field = find.byKey(const ValueKey('report-note'));
      await tester.ensureVisible(field);
      await tester.enterText(field, 'Stop NSAIDs');
      await tap(tester, 'report-note-save');
      expect(api.calls.where((c) => c.startsWith('note')), [
        'note Stop NSAIDs',
      ]);
      expect(find.byKey(const ValueKey('report-note-saved')), findsOneWidget);
    }, variant: looks);

    testWidgets('a masked report: its note saves, a refusal says why', (
      tester,
    ) async {
      final api = _Api()
        ..body = _report(masked: true)
        ..refuseNote = true;
      await pump(tester, api);
      final field = find.byKey(const ValueKey('report-note'));
      await tester.ensureVisible(field);
      await tester.enterText(field, 'Ahmed is stable');
      await tap(tester, 'report-note-save');
      expect(find.text('Write the hidden name again.'), findsOneWidget);
      expect(find.text('Ahmed is stable'), findsOneWidget);

      api.refuseNote = false;
      await tap(tester, 'report-note-save');
      expect(find.byKey(const ValueKey('report-note-saved')), findsOneWidget);
      final text = tester.widget<TextField>(field).controller!.text;
      expect(text, 'A**** is stable');
      // Not sent again: it is what is saved.
      final sent = api.calls.length;
      await tap(tester, 'report-note-save');
      expect(api.calls.length, sent);
    }, variant: looks);

    testWidgets('not the owner: masked preview, no share, no email', (
      tester,
    ) async {
      final api = _Api()..body = _report(masked: true, canShare: true);
      await pump(tester, api, canEdit: false);
      expect(find.byKey(const ValueKey('report-masked')), findsOneWidget);
      expect(find.byKey(const ValueKey('report-owner-only')), findsOneWidget);
      expect(find.byKey(const ValueKey('report-share')), findsNothing);
      expect(find.byKey(const ValueKey('report-email')), findsNothing);
      expect(find.byKey(const ValueKey('report-pdf')), findsNothing);
      expect(find.byKey(const ValueKey('report-note')), findsNothing);
    }, variant: looks);

    testWidgets('a refused link shows a message', (tester) async {
      final api = _Api()..failShare = true;
      final shared = <String>[];
      await pump(tester, api, shared: shared);
      await tap(tester, 'report-share');
      expect(shared, isEmpty);
      expect(find.text("Couldn't create the link. Try again."), findsOneWidget);
    }, variant: looks);
  });
}
