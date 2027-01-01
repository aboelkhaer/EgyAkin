import 'dart:io';

import 'package:dio/dio.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_ai_entry/data/ai_draft_api.dart';
import 'package:egy_akin/features/v4_ai_entry/data/ai_inputs.dart';
import 'package:egy_akin/features/v4_files/data/report_files_api.dart';
import 'package:egy_akin/features/v4_files/domain/report_file_check.dart';
import 'package:egy_akin/features/v4_files/presentation/pick_from_sheet.dart';
import 'package:egy_akin/features/v4_files/presentation/report_files_controller.dart';
import 'package:egy_akin/features/v4_files/presentation/report_files_field.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_summary.dart';
import 'package:flutter_test/flutter_test.dart';

const _old = 'medical_reports/9f2c4e1ab07d3358_Ultrasound report.pdf';

class _Api implements ReportFilesApi {
  final sent = <String>[];
  final removed = <String>[];
  Object? refuse;
  Completer<void>? hold;

  @override
  Future<PatientFileItem?> add(
    File file, {
    required String questionId,
    required String episodeId,
    void Function(int sent, int total)? onProgress,
  }) async {
    sent.add('$episodeId/$questionId ${LocalFiles.name(file)}');
    onProgress?.call(1, 2);
    if (hold != null) await hold!.future;
    if (refuse case final refuse?) throw refuse;
    final reference =
        'medical_reports/00000000000000aa_${LocalFiles.name(file)}';
    return PatientFileItem(
      id: 'upload-1-${sent.length}',
      name: LocalFiles.name(file),
      url: 'https://files.example.test/${sent.length}',
      questionId: questionId,
      reference: reference,
    );
  }

  @override
  Future<void> remove(
    String reference, {
    required String questionId,
    required String episodeId,
  }) async {
    if (refuse case final refuse?) throw refuse;
    removed.add('$episodeId/$questionId $reference');
  }
}

class _Picker implements AiFilePicker {
  List<File> picked = [File('CBC.pdf')];
  Object? error;

  @override
  Future<List<File>> photos({bool camera = false}) => files();

  @override
  Future<List<File>> files() async {
    if (error != null) throw error!;
    return picked;
  }
}

/// Answers every call with [status] and [data], and keeps the request.
class _Factory implements DioFactory {
  _Factory(this.data, {this.status = 200});

  final Object? data;
  final int status;
  RequestOptions? request;

  @override
  Future<Dio> getDio() async => Dio()
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          request = options;
          final response = Response<dynamic>(
            requestOptions: options,
            statusCode: status,
            data: data,
          );
          status < 400
              ? handler.resolve(response)
              : handler.reject(
                  DioException.badResponse(
                    statusCode: status,
                    requestOptions: options,
                    response: response,
                  ),
                );
        },
      ),
    );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool rtl = false,
  bool dark = false,
}) async {
  tester.view.physicalSize = const Size(375, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          theme: ThemeData(
            brightness: dark ? Brightness.dark : Brightness.light,
          ),
          builder: (context, c) => Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: c!,
          ),
          home: NewLookTheme(
            isDark: dark,
            child: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: child,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

ReportFilesField _field(
  ReportFilesController files, {
  List<String> references = const [],
  bool canEdit = true,
}) => ReportFilesField(
  controller: files,
  questionId: '146',
  episodeId: '7',
  references: references,
  canEdit: canEdit,
);

void main() {
  group('a file picked in a browser', () {
    // A browser gives an address without an ending, and the name beside it.
    late File blob;

    setUp(() {
      final dir = Directory.systemTemp.createTempSync('ux6');
      addTearDown(() => dir.deleteSync(recursive: true));
      blob = File('${dir.path}/3f0c5a7e-blob')
        ..writeAsBytesSync(Uint8List.fromList('%PDF-1.4'.codeUnits));
    });

    test('is a PDF by its name or its type', () {
      LocalFiles.remember(blob.path, name: 'CBC 12 Dec.PDF');
      expect(LocalFiles.isPdf(blob), isTrue);
      LocalFiles.remember(
        blob.path,
        name: 'report',
        mimeType: 'application/pdf',
      );
      expect(LocalFiles.isPdf(blob), isTrue);
      LocalFiles.remember(blob.path, name: 'scaled_lab0.jpg');
      expect(LocalFiles.isPdf(blob), isFalse);
      // The photo picker's own word is not the doctor's.
      expect(LocalFiles.name(blob), 'lab0.jpg');
    });

    test(
      'a PDF goes in the box for PDFs, a photo in the one for photos',
      () async {
        final photo = File('${blob.parent.path}/77aa-blob')
          ..writeAsBytesSync([1, 2, 3]);
        LocalFiles.remember(blob.path, name: 'CBC.pdf');
        LocalFiles.remember(photo.path, name: 'lab.png');
        final factory = _Factory({
          'data': {'id': 1, 'status': 'ready'},
        });
        await DioAiDraftApi(
          factory,
        ).create('45', AiDraftInput(files: [blob, photo]));
        final form = factory.request!.data as FormData;
        expect(
          {for (final f in form.files) f.key: f.value.filename},
          {'files[]': 'CBC.pdf', 'images[]': 'lab.png'},
        );
      },
    );
  });

  test('what is refused before sending', () async {
    final dir = Directory.systemTemp.createTempSync('ux6');
    addTearDown(() => dir.deleteSync(recursive: true));
    Future<ReportFileProblem?> check(String name, int bytes) {
      final file = File('${dir.path}/$name');
      file.openSync(mode: FileMode.write)
        ..truncateSync(bytes)
        ..closeSync();
      return checkReportFile(file);
    }

    const limit = kReportFileMaxMb * 1024 * 1024;
    expect(await check('a.docx', 10), ReportFileProblem.type);
    expect(await check('a.heic', 10), ReportFileProblem.type);
    expect(await check('noending', 10), ReportFileProblem.type);
    expect(await check('a.pdf', 0), ReportFileProblem.empty);
    expect(await check('a.pdf', limit + 1), ReportFileProblem.tooLarge);
    expect(await check('b.pdf', limit), isNull);
    expect(await check('b.JPG', 10), isNull);
  });

  test('add and remove go to the patient, with the question', () async {
    final dir = Directory.systemTemp.createTempSync('ux6');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/CBC.pdf')..writeAsBytesSync([1]);
    final added = _Factory({
      'data': {
        'id': 'upload-91-1',
        'name': 'CBC.pdf',
        // An assistant adds it but may not open it.
        'url': null,
        'question_id': 146,
        'reference': 'medical_reports/5b1de0c97fa24468_CBC.pdf',
      },
    }, status: 201);
    final item = await PatientApiV4(
      added,
    ).addFile('45', file, questionId: '146', episodeId: '7');
    expect(added.request!.method, 'POST');
    expect(added.request!.path, endsWith('/api/v4/patients/45/files'));
    final form = added.request!.data as FormData;
    expect(
      {for (final f in form.fields) f.key: f.value},
      // The same one when this upload is tried again.
      {'client_id': isNotEmpty, 'question_id': '146', 'episode_id': '7'},
    );
    expect(form.files.single.key, 'file');
    expect(item!.url, isEmpty);
    expect(item.reference, 'medical_reports/5b1de0c97fa24468_CBC.pdf');

    final gone = _Factory({'value': true});
    await PatientApiV4(
      gone,
    ).removeFile('45', _old, questionId: '146', episodeId: '7');
    expect(gone.request!.method, 'DELETE');
    expect(gone.request!.data, {
      'question_id': '146',
      'episode_id': '7',
      'reference': _old,
    });
  });

  test('a request larger than the server takes says so', () async {
    // The web server answers this one itself, with a page and no reason.
    final factory = _Factory('<html>413</html>', status: 413);
    await expectLater(
      PatientApiV4(factory).removeFile('45', _old, questionId: '146'),
      throwsA(
        isA<PatientApiException>().having(
          (e) => e.code,
          'code',
          PatientApiException.tooLarge,
        ),
      ),
    );
  });

  test('the name without the code in front of it', () {
    expect(PatientFileItem.nameOf(_old), 'Ultrasound report.pdf');
    expect(PatientFileItem.nameOf('medical_reports/scan.jpg'), 'scan.jpg');
  });

  test('one after the other; a failed one can be sent again', () async {
    final api = _Api();
    final changed = <String>[];
    final deleted = <String>[];
    final files = ReportFilesController(
      api: api,
      picker: _Picker(),
      onChanged: (episode, question) async => changed.add('$episode/$question'),
      deleteCopies: (list) async => deleted.addAll(list.map((f) => f.path)),
    );
    await files.add(
      [File('a.pdf'), File('b.docx'), File('c.jpg')],
      questionId: '146',
      episodeId: '7',
    );
    expect(api.sent, ['7/146 a.pdf', '7/146 c.jpg']);
    // Read again once for the lot.
    expect(changed, ['7/146']);
    expect(files.referencesOf('146', [_old]), [
      _old,
      'medical_reports/00000000000000aa_a.pdf',
      'medical_reports/00000000000000aa_c.jpg',
    ]);
    expect(files.uploadsOf('146').single.problem, ReportFileProblem.type);
    expect(files.uploadsOf('999'), isEmpty);

    api.refuse = const PatientApiException(PatientApiFailure.offline);
    await files.add([File('d.pdf')], questionId: '146', episodeId: '7');
    final failed = files.uploadsOf('146').last;
    expect(failed.error, isNotNull);
    // Still needed to send it again.
    expect(deleted, isNot(contains('d.pdf')));
    api.refuse = null;
    await files.retry(failed);
    expect(files.uploadsOf('146').map((u) => u.name), ['b.docx']);
    expect(deleted, contains('d.pdf'));
  });

  test('the page closed while a file is being sent', () async {
    final api = _Api()..hold = Completer<void>();
    var changed = 0;
    final files = ReportFilesController(
      api: api,
      onChanged: (_, _) async => changed++,
      deleteCopies: (_) async {},
    );
    final adding = files.add(
      [File('a.pdf')],
      questionId: '146',
      episodeId: '7',
    );
    await Future<void>.delayed(Duration.zero);
    files.dispose();
    api.hold!.complete();
    await adding;
    expect(changed, 0);
  });

  for (final (:rtl, :dark) in [
    (rtl: false, dark: false),
    (rtl: true, dark: true),
  ]) {
    testWidgets('add, see it, open it${rtl ? ' (rtl, dark)' : ''}', (
      tester,
    ) async {
      final api = _Api()..hold = Completer<void>();
      final opened = <String>[];
      final files = ReportFilesController(
        api: api,
        picker: _Picker(),
        onOpen: (f) => opened.add(f.name),
        deleteCopies: (_) async {},
      );
      await _pump(tester, _field(files), rtl: rtl, dark: dark);
      expect(find.text('No files yet'), findsOneWidget);
      expect(find.text('A photo or a PDF, up to 20 MB each.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('report-files-add-146')));
      await tester.pump();
      await tester.pump();
      expect(find.text('Uploading…'), findsOneWidget);
      expect(find.text('No files yet'), findsNothing);
      api.hold!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Uploading…'), findsNothing);
      await tester.tap(find.text('CBC.pdf'));
      expect(opened, ['CBC.pdf']);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('remove: asked first, and a refusal keeps the file', (
    tester,
  ) async {
    final api = _Api();
    final files = ReportFilesController(api: api)
      ..update(const [], canRemove: true);
    await _pump(tester, _field(files, references: const [_old]));
    expect(find.text('Ultrasound report.pdf'), findsOneWidget);
    final remove = find.byKey(const ValueKey('report-file-remove-$_old'));
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(api.removed, isEmpty);
    await tester.tap(find.byKey(const ValueKey('nl-question-no')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('nl-question-yes')), findsNothing);

    api.refuse = const PatientApiException(
      PatientApiFailure.forbidden,
      message: 'Only the doctor of the case can remove it.',
    );
    await tester.tap(remove);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
    await tester.pumpAndSettle();
    expect(
      find.text('Only the doctor of the case can remove it.'),
      findsOneWidget,
    );
    expect(find.text('Ultrasound report.pdf'), findsOneWidget);

    api.refuse = null;
    await tester.tap(remove);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
    await tester.pumpAndSettle();
    expect(api.removed, ['7/146 $_old']);
    expect(find.text('Ultrasound report.pdf'), findsNothing);
    expect(find.text('No files yet'), findsOneWidget);
  });

  testWidgets('who may not remove, and who may not edit', (tester) async {
    final files = ReportFilesController(api: _Api());
    await _pump(tester, _field(files, references: const [_old]));
    // An assistant or a colleague adds, and sees the name only.
    expect(find.byKey(const ValueKey('report-files-add-146')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('report-file-remove-$_old')),
      findsNothing,
    );
    expect(find.text('Ultrasound report.pdf'), findsOneWidget);

    files.update(const [], canRemove: true);
    await _pump(
      tester,
      _field(files, references: const [_old], canEdit: false),
    );
    expect(find.byKey(const ValueKey('report-files-add-146')), findsNothing);
    expect(
      find.byKey(const ValueKey('report-file-remove-$_old')),
      findsNothing,
    );
  });

  testWidgets('a refused file says why and can be closed', (tester) async {
    final files = ReportFilesController(
      api: _Api(),
      picker: _Picker()..picked = [File('letter.docx')],
      deleteCopies: (_) async {},
    );
    await _pump(tester, _field(files));
    await tester.tap(find.byKey(const ValueKey('report-files-add-146')));
    await tester.pumpAndSettle();
    expect(find.text(ReportFileProblem.type.message), findsOneWidget);
    expect(
      find.byKey(const ValueKey('report-upload-retry-letter.docx')),
      findsNothing,
    );
    await tester.tap(
      find.byKey(const ValueKey('report-upload-dismiss-letter.docx')),
    );
    await tester.pumpAndSettle();
    expect(find.text('No files yet'), findsOneWidget);
  });

  testWidgets('phones: camera, photos or a file', (tester) async {
    PickFrom? picked;
    await _pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => picked = await showModalBottomSheet<PickFrom>(
            context: context,
            builder: (_) => const NewLookTheme(
              child: PickFromSheet(title: 'Add file or photo'),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pick-from-camera')), findsOneWidget);
    expect(find.byKey(const ValueKey('pick-from-photos')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pick-from-files')));
    await tester.pumpAndSettle();
    expect(picked, PickFrom.files);
  });
}
