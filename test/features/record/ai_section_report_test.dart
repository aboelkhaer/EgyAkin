import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/ai_form_upload/presentation/cubit/ai_form_upload_cubit.dart';
import 'package:egy_akin/features/record/domain/ai_section_report.dart';
import 'package:egy_akin/features/record/presentation/widgets/ai_section_checks_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// The v4 answer of ai-form/process-section, as the server sends it.
Map<String, dynamic> _answer() => {
  'value': true,
  'input_type': 'image',
  'extracted_text': 'Creatinine [2026-12-14]: 221 umol/L',
  'data': [
    {
      'id': 71,
      'question': 'Creatinine readings',
      'type': 'repeatable',
      'answer': [
        {'timestamp': '2026-12-14T00:00:00', 'value': '2.5'},
        {'timestamp': '2026-12-14T00:00:00', 'value': '25'},
        {'timestamp': '2026-12-15T10:00:00', 'value': '2.2'},
      ],
    },
    {'id': 5, 'question': 'Phone', 'type': 'string', 'answer': '0101234567'},
  ],
  'checks': [
    {'question_id': 71, 'index': 0, 'code': 'unit_converted'},
    {'question_id': 71, 'index': 1, 'code': 'big_change'},
    {'question_id': 71, 'index': 2, 'code': 'undated'},
    {'question_id': 5, 'index': null, 'code': 'digits_check'},
    {'question_id': 5, 'index': null, 'code': 'a_code_from_a_newer_server'},
  ],
  'reading_incomplete': true,
};

void main() {
  test('the v4 answer keeps its checks through both response models', () {
    final section = ProcessSectionModelResponse.fromJson(_answer());
    expect(section.checks, hasLength(5));
    expect(section.readingIncomplete, isTrue);

    final upload = AiFormUploadAnalysisModelResponse(
      extractedText: section.extractedText,
      data: section.data,
      checks: section.checks,
      readingIncomplete: section.readingIncomplete,
    );
    final answers = upload.toAnswersMap()!;
    final report = AiSectionReport.of(answers);
    expect(report.checks, hasLength(5));
    // A code this app does not know is not shown.
    expect(report.shown.map((c) => c.code), [
      'unit_converted',
      'big_change',
      'undated',
      'digits_check',
    ]);
    expect(report.incomplete, isTrue);
    expect(AiSectionReport.valueOf(answers, report.shown[1]), '25');
    expect(AiSectionReport.valueOf(answers, report.shown[3]), '0101234567');
    // The answers the form reads are untouched.
    expect(answers['71'], hasLength(3));
    expect(answers['phone'], '0101234567');
  });

  test('an answer with no checks (v3, or nothing to check) has no report', () {
    final body = _answer()
      ..remove('checks')
      ..remove('reading_incomplete');
    final section = ProcessSectionModelResponse.fromJson(body);
    expect(section.checks, isNull);
    final answers = AiSectionReport.attach(
      {'71': 'x'},
      checks: section.checks,
      incomplete: section.readingIncomplete,
    );
    expect(answers.keys, ['71']);
    expect(AiSectionReport.of(answers).isEmpty, isTrue);
    expect(AiSectionReport.of(const {}).isEmpty, isTrue);
  });

  test('an undated reading says the date is not the real one', () {
    const check = AiSectionCheck(code: 'undated', questionId: '71', index: 0);
    expect(check.message, contains("Today's date was used"));
  });

  testWidgets('the dialog lists each value with what to check', (tester) async {
    final section = ProcessSectionModelResponse.fromJson(_answer());
    final answers = AiSectionReport.attach(
      {for (final q in section.data!) '${q.id}': q.answer},
      checks: section.checks,
      incomplete: section.readingIncomplete,
    );
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: MaterialApp(
          home: NewLookTheme(
            isDark: false,
            child: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () =>
                      showAiSectionChecks(context, answers, section.data!),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('ai-section-checks')), findsOneWidget);
    expect(find.text('Creatinine readings: 25'), findsOneWidget);
    expect(
      find.text('Very different from the nearby readings. Check the number.'),
      findsOneWidget,
    );
    expect(find.text('Phone: 0101234567'), findsOneWidget);
    expect(find.text('The number of digits looks wrong.'), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-section-incomplete')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('ai-section-checks-ok')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-section-checks')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nothing opens when there is nothing to check', (tester) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [BlocProvider<ThemeBloc>(create: (_) => ThemeBloc())],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  showAiSectionChecks(context, const {'71': '2.5'}, const []),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-section-checks')), findsNothing);
  });

  group('the photo sent to the AI', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('ai_read_test'));
    tearDown(() => dir.deleteSync(recursive: true));

    String photo(int width, int height) {
      final image = img.Image(width: width, height: height);
      img.fill(image, color: img.ColorRgb8(255, 255, 255));
      // A mark in the top row and one in the bottom row: where a lab
      // sheet has its dates and its last tests.
      img.fillRect(
        image,
        x1: 0,
        y1: 0,
        x2: width - 1,
        y2: 9,
        color: img.ColorRgb8(255, 0, 0),
      );
      img.fillRect(
        image,
        x1: 0,
        y1: height - 10,
        x2: width - 1,
        y2: height - 1,
        color: img.ColorRgb8(0, 0, 255),
      );
      final path = '${dir.path}/sheet_${width}x$height.jpg';
      File(path).writeAsBytesSync(img.encodeJpg(image, quality: 95));
      return path;
    }

    test('is the whole photo, never cropped to a square', () {
      final out = shrinkImageForAiReading(photo(3000, 4000))!;
      final sent = img.decodeImage(File(out).readAsBytesSync())!;

      // Same 3:4 shape, longest side at the cap.
      expect(sent.height, aiReadingMaxSide);
      expect(sent.width, 1536);
      // The top and the bottom rows are still there.
      final top = sent.getPixel(sent.width ~/ 2, 1);
      final bottom = sent.getPixel(sent.width ~/ 2, sent.height - 2);
      expect(top.r > 200 && top.b < 80, isTrue);
      expect(bottom.b > 200 && bottom.r < 80, isTrue);
    });

    test('a wide photo keeps its shape too, and a small one its size', () {
      final wide = img.decodeImage(
        File(shrinkImageForAiReading(photo(4000, 2000))!).readAsBytesSync(),
      )!;
      expect([wide.width, wide.height], [aiReadingMaxSide, 1024]);

      final small = img.decodeImage(
        File(shrinkImageForAiReading(photo(1200, 900))!).readAsBytesSync(),
      )!;
      expect([small.width, small.height], [1200, 900]);
    });

    test('a file that is not an image is sent as it is', () {
      final path = '${dir.path}/notes.jpg';
      File(path).writeAsStringSync('not an image');
      expect(shrinkImageForAiReading(path), isNull);
    });
  });
}
