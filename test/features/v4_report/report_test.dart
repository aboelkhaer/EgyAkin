import 'dart:convert';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_report/data/report_api.dart';
import 'package:egy_akin/features/v4_report/domain/patient_report.dart';
import 'package:egy_akin/features/v4_report/domain/report_document.dart';
import 'package:egy_akin/features/v4_report/presentation/report_cubit.dart';
import 'package:egy_akin/features/v4_report/presentation/report_tab.dart';
import 'package:flutter/gestures.dart';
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
    'note': {'text': 'Check potassium.', 'updated_at': '2026-12-10T09:00:00Z'},
    'doctor': {'name': 'Dr. Sara'},
  },
};

class _Api implements ReportApi {
  final links = <({ReportLinkChannel channel, String? to, bool hidden})>[];
  ({String? to, bool hidden})? emailed;
  final calls = <String>[];
  Map<String, dynamic> body = _report();
  bool failShare = false;
  bool failEmail = false;
  bool failPdf = false;
  bool failNote = false;
  bool refuseNote = false;
  PatientApiException? reportError;

  /// Holds the note's answer.
  Completer<void>? holdNote;

  @override
  Future<PatientReport> report(
    String patientId, {
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
    ReportAudience? audience,
    bool consultations = false,
  }) async {
    calls.add(
      'report $episodeId ${scope?.wire} ${lang?.wire} ${audience?.wire}',
    );
    if (reportError case final error?) throw error;
    return PatientReport.fromResponse(body);
  }

  @override
  Future<(String?, DateTime?)> saveNote(
    String patientId,
    String note, {
    String? episodeId,
  }) async {
    calls.add('note $note');
    await holdNote?.future;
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
    ReportLinkChannel channel = ReportLinkChannel.link,
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
    ReportAudience? audience,
    String? sentTo,
    bool hideName = false,
    bool consultations = false,
  }) async {
    calls.add('share ${scope?.wire} ${lang?.wire} ${audience?.wire}');
    links.add((channel: channel, to: sentTo, hidden: hideName));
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
    ReportAudience? audience,
    String? sentTo,
    bool hideName = false,
    bool consultations = false,
  }) async {
    calls.add('email $to ${scope?.wire} ${lang?.wire} ${audience?.wire}');
    emailed = (to: sentTo, hidden: hideName);
    if (failEmail) throw const PatientApiException(PatientApiFailure.offline);
    return DateTime(2026, 12, 25);
  }

  @override
  Future<Uint8List> pdf(
    String patientId, {
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
    ReportAudience? audience,
    bool consultations = false,
  }) async {
    calls.add('pdf $episodeId ${scope?.wire} ${lang?.wire} ${audience?.wire}');
    if (failPdf) {
      throw const PatientApiException(
        PatientApiFailure.throttled,
        message: 'Too many reports. Try again in a minute.',
      );
    }
    return Uint8List.fromList(utf8.encode('%PDF-'));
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

    test('the server says who may export, masked or not', () {
      final admin = PatientReport.fromResponse(_report(masked: true));
      expect(admin.masked, true);
      expect(admin.canShare, true);
      final team = PatientReport.fromResponse(
        _report(masked: true, canShare: false),
      );
      expect(team.canShare, false);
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
      // The whole file, with the note of the episode.
      expect(api.calls, ['report 7 file en doctor']);
      await cubit.saveNote(' Check potassium. ');
      expect(api.calls.length, 1);
      await cubit.saveNote('Stop NSAIDs');
      expect(cubit.state.note, NoteSave.saved);
      expect(cubit.state.report!.note, 'Stop NSAIDs');
      await cubit.link(ReportLinkChannel.copy);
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

    test('starts in the language given, and remembers a new one', () async {
      final api = _Api();
      final kept = <ReportLang>[];
      final cubit = ReportCubit(
        api,
        '45',
        lang: ReportLang.ar,
        onLang: kept.add,
      );
      addTearDown(cubit.close);
      await cubit.load();
      expect(api.calls, ['report null file ar doctor']);
      await cubit.choose(ReportLang.en);
      expect(kept, [ReportLang.en]);
      expect(ReportLang.of('ar'), ReportLang.ar);
      expect(ReportLang.of('fr'), isNull);
    });

    test('ready only once saved as it stands', () async {
      final api = _Api();
      final cubit = ReportCubit(api, '45');
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.ready, false);

      // An unchanged note is not sent again.
      await cubit.save('Check potassium.');
      expect(cubit.state.ready, true);
      expect(api.calls.where((c) => c.startsWith('note')), isEmpty);

      cubit.noteEdited();
      expect(cubit.state.ready, false);
      api.failNote = true;
      await cubit.save('Stop NSAIDs');
      expect(cubit.state.ready, false);
      expect(cubit.state.note, NoteSave.failed);

      // Back to the saved text: there is nothing left to fail.
      await cubit.save('Check potassium.');
      expect(cubit.state.ready, true);
      expect(cubit.state.note, NoteSave.idle);

      await cubit.choose(ReportLang.ar);
      expect(cubit.state.ready, false);
    });

    test(
      'Save waits for the note the blur sent, and for a later edit',
      () async {
        final api = _Api()..holdNote = Completer();
        final cubit = ReportCubit(api, '45');
        addTearDown(cubit.close);
        await cubit.load();
        unawaited(cubit.saveNote('Stop NSAIDs'));
        final saving = cubit.save('Stop NSAIDs');
        await pumpEventQueue();
        expect(cubit.state.ready, false);
        api.holdNote!.complete();
        await saving;
        expect(cubit.state.ready, true);
        expect(api.calls.where((c) => c.startsWith('note')), hasLength(1));

        api.holdNote = Completer();
        final second = cubit.save('Stop NSAIDs now');
        await pumpEventQueue();
        cubit.noteEdited();
        api.holdNote!.complete();
        await second;
        expect(cubit.state.ready, false, reason: 'the text moved on');
      },
    );

    test('a refused report is told from one that failed to load', () async {
      final api = _Api()
        ..reportError = const PatientApiException(PatientApiFailure.forbidden);
      final cubit = ReportCubit(api, '45');
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.forbidden, true);
      api.reportError = const PatientApiException(PatientApiFailure.offline);
      await cubit.load();
      expect(cubit.state.forbidden, false);
      expect(cubit.state.failed, true);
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
      List<String>? files,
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
                      shareText: (t, _) async => shared?.add(t),
                      saveFile: (bytes, {required name, origin}) async =>
                          files?.add('$name ${utf8.decode(bytes)}'),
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

    testWidgets('owner: a short preview, Save, then PDF, share and copy', (
      tester,
    ) async {
      final shared = <String>[], files = <String>[], copied = <String>[];
      final api = _Api();
      await pump(tester, api, shared: shared, files: files, copied: copied);
      expect(tester.takeException(), isNull);
      expect(find.text('Lupus nephritis class IV'), findsOneWidget);
      expect(find.text('Tacrolimus 1 mg'), findsNothing);
      expect(find.byKey(const ValueKey('report-owner-only')), findsNothing);
      for (final k in ['report-pdf', 'report-share', 'report-email']) {
        expect(find.byKey(ValueKey(k)), findsNothing, reason: k);
      }
      await tap(tester, 'report-save');
      expect(find.byKey(const ValueKey('report-ready')), findsOneWidget);
      expect(find.byKey(const ValueKey('report-save')), findsNothing);
      await tap(tester, 'report-share');
      expect(shared, ['Medical report: https://egyakin.test/r/abc']);
      await tap(tester, 'report-copy');
      expect(copied, ['https://egyakin.test/r/abc']);
      expect(find.text('Link copied'), findsOneWidget);
      // The PDF is a file: no link is made for it.
      final links = api.calls.where((c) => c.startsWith('share')).length;
      await tap(tester, 'report-pdf');
      expect(files, ['report_45.pdf %PDF-']);
      expect(api.calls.last, 'pdf null file en doctor');
      expect(api.calls.where((c) => c.startsWith('share')), hasLength(links));
    }, variant: looks);

    testWidgets('a link keeps whom it is for and can leave the name out', (
      tester,
    ) async {
      final api = _Api();
      await pump(tester, api, shared: [], copied: []);
      await tap(tester, 'report-save');
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('report-sent-to')),
          matching: find.byType(EditableText),
        ),
        ' Dr. Karim ',
      );
      await tap(tester, 'report-hide-name');
      await tap(tester, 'report-copy');
      await tap(tester, 'report-share');
      expect(api.links, [
        (channel: ReportLinkChannel.copy, to: 'Dr. Karim', hidden: true),
        // The next link is for somebody else.
        (channel: ReportLinkChannel.link, to: null, hidden: true),
      ]);
    }, variant: looks);

    testWidgets("a refused PDF shows the server's words", (tester) async {
      final files = <String>[];
      await pump(tester, _Api()..failPdf = true, files: files);
      await tap(tester, 'report-save');
      await tap(tester, 'report-pdf');
      expect(files, isEmpty);
      expect(
        find.text('Too many reports. Try again in a minute.'),
        findsOneWidget,
      );
    }, variant: looks);

    testWidgets('for the patient: one choice sets the preview and every way '
        'out', (tester) async {
      final api = _Api();
      final files = <String>[];
      final cubit = await pump(tester, api, files: files);
      await tap(tester, 'report-save');
      await tester.ensureVisible(find.text('For the patient'));
      await tester.tap(find.text('For the patient'));
      await tester.pumpAndSettle();
      expect(cubit.state.audience, ReportAudience.patient);
      expect(api.calls.last, 'report null file en patient');
      expect(find.byKey(const ValueKey('report-ready')), findsNothing);
      await tap(tester, 'report-save');
      await tap(tester, 'report-pdf');
      expect(api.calls.last, 'pdf null file en patient');
      await tap(tester, 'report-share');
      expect(api.calls.last, 'share file en patient');
    }, variant: looks);

    testWidgets('the note shows in the preview as it is typed', (tester) async {
      await pump(tester, _Api());
      final preview = find.byKey(const ValueKey('report-note-preview'));
      expect(
        find.descendant(of: preview, matching: find.text('Check potassium.')),
        findsOneWidget,
      );
      final field = find.byKey(const ValueKey('report-note'));
      await tester.enterText(field, 'راجع البوتاسيوم');
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: preview, matching: find.text('راجع البوتاسيوم')),
        findsOneWidget,
      );
      await tester.enterText(field, ' ');
      await tester.pumpAndSettle();
      expect(preview, findsNothing);
    }, variant: looks);

    testWidgets('email: checks the address, sends, shows the expiry', (
      tester,
    ) async {
      final api = _Api();
      await pump(tester, api);
      await tap(tester, 'report-save');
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
      expect(api.calls.last, 'email patient@example.com file en doctor');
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

    testWidgets('one click on Save leaves the field, sends the note once and '
        'makes the report ready', (tester) async {
      final api = _Api();
      await pump(tester, api);
      final field = find.byKey(const ValueKey('report-note'));
      await tester.ensureVisible(field);
      await tester.tap(field);
      await tester.enterText(field, 'Stop NSAIDs');
      final save = find.byKey(const ValueKey('report-save'));
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      // A mouse takes the focus from the field as it goes down.
      api.holdNote = Completer();
      final mouse = await tester.startGesture(
        tester.getCenter(save),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(milliseconds: 50));
      await mouse.up();
      await tester.pump();
      api.holdNote!.complete();
      await tester.pumpAndSettle();
      expect(api.calls.where((c) => c.startsWith('note')), [
        'note Stop NSAIDs',
      ]);
      expect(find.byKey(const ValueKey('report-ready')), findsOneWidget);

      // Typing again: what is on screen is not saved any more.
      await tester.enterText(field, 'Stop NSAIDs now');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('report-ready')), findsNothing);
      expect(save, findsOneWidget);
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
      await tap(tester, 'report-save');
      expect(find.text('Write the hidden name again.'), findsOneWidget);
      expect(
        find.descendant(of: field, matching: find.text('Ahmed is stable')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('report-ready')), findsNothing);

      api.refuseNote = false;
      await tap(tester, 'report-save');
      expect(find.byKey(const ValueKey('report-ready')), findsOneWidget);
      final text = tester.widget<TextField>(field).controller!.text;
      expect(text, 'A**** is stable');
    }, variant: looks);

    testWidgets('an administrator: identity hidden, and every way to export', (
      tester,
    ) async {
      await pump(tester, _Api()..body = _report(masked: true));
      expect(find.text('Identity hidden'), findsOneWidget);
      await tap(tester, 'report-save');
      for (final k in [
        'report-pdf',
        'report-share',
        'report-copy',
        'report-email',
      ]) {
        expect(find.byKey(ValueKey(k)), findsOneWidget, reason: k);
      }
    }, variant: looks);

    testWidgets('anyone else sees no report, from an older server too', (
      tester,
    ) async {
      for (final api in [
        _Api()..body = _report(masked: true, canShare: false),
        _Api()
          ..reportError = const PatientApiException(
            PatientApiFailure.forbidden,
          ),
      ]) {
        await pump(tester, api);
        expect(find.byKey(const ValueKey('report-owner-only')), findsOneWidget);
        for (final k in ['report-preview', 'report-note', 'report-save']) {
          expect(find.byKey(ValueKey(k)), findsNothing, reason: k);
        }
        await tester.pumpWidget(const SizedBox());
      }
    }, variant: looks);

    testWidgets('a refused link shows a message', (tester) async {
      final api = _Api()..failShare = true;
      final shared = <String>[];
      await pump(tester, api, shared: shared);
      await tap(tester, 'report-save');
      await tap(tester, 'report-share');
      expect(shared, isEmpty);
      expect(find.text("Couldn't create the link. Try again."), findsOneWidget);
    }, variant: looks);
  });
}
