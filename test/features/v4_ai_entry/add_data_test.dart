import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_ai_entry/data/ai_draft_api.dart';
import 'package:egy_akin/features/v4_ai_entry/data/ai_inputs.dart';
import 'package:egy_akin/features/v4_ai_entry/data/pending_ai_draft.dart';
import 'package:egy_akin/features/v4_ai_entry/domain/ai_draft.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/add_data_sheet.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/ai_entry_flow.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/guided_discharge_page.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _fixture() =>
    jsonDecode(File('test/fixtures/api/v4/ai-draft.json').readAsStringSync())
        as Map<String, dynamic>;

class _Api implements AiDraftApi {
  final inputs = <AiDraftInput>[];
  final calls = <String>[];
  bool fail = false;
  Completer<void>? hold;
  List<GuidedPrompt> prompts = GuidedPrompt.listFromResponse({
    'data': [
      {'prompt': 'Was the patient dialysed?', 'section_id': 50},
      {'prompt': 'Medicines at discharge?', 'section_id': 51},
    ],
  });

  @override
  Future<AiDraft> create(
    String patientId,
    AiDraftInput input, {
    void Function(int sent, int total)? onSendProgress,
  }) async {
    inputs.add(input);
    onSendProgress?.call(5, 10);
    if (hold != null) await hold!.future;
    if (fail) throw Exception('x');
    return AiDraft.fromResponse(_fixture());
  }

  @override
  Future<AiDraft> draft(String patientId, String draftId) async {
    calls.add('get $draftId');
    return AiDraft.fromResponse(_fixture());
  }

  @override
  Future<AiApplyResult> apply(
    String patientId,
    String draftId,
    AiDraftDecision d,
  ) async {
    calls.add('apply $draftId');
    return AiApplyResult.unknown;
  }

  @override
  Future<void> discard(String patientId, String draftId) async =>
      calls.add('discard $draftId');

  @override
  Future<List<GuidedPrompt>> guided(
    String patientId, {
    String? sectionId,
    String? episodeId,
  }) async {
    calls.add('guided $episodeId');
    return prompts;
  }
}

class _Recorder implements AiRecorder {
  _Recorder({this.allowed = true});

  final bool allowed;
  final _levels = StreamController<double>.broadcast();
  bool started = false;
  bool disposed = false;

  @override
  Future<bool> start() async => started = allowed;

  @override
  Future<File?> stop() async => File('voice.m4a');

  @override
  Stream<double> get levels => _levels.stream;

  @override
  Future<void> dispose() async {
    disposed = true;
    await _levels.close();
  }
}

class _Picker implements AiFilePicker {
  int count = 2;

  @override
  Future<List<File>> photos({bool camera = false}) async => [
    for (var i = 0; i < count; i++) File('photo$i.jpg'),
  ];

  @override
  Future<List<File>> files() async => [
    for (var i = 0; i < count; i++) File('report$i.pdf'),
  ];
}

class _Look {
  const _Look(this.width, {this.dark = false, this.rtl = false});
  final double width;
  final bool dark;
  final bool rtl;

  @override
  String toString() =>
      '${width.toInt()}${dark ? ' dark' : ''}${rtl ? ' rtl' : ''}';
}

final _looks = ValueVariant<_Look>({
  const _Look(390),
  const _Look(390, dark: true, rtl: true),
  const _Look(1280),
});

Future<void> _pump(WidgetTester tester, Widget child) async {
  final l = _looks.currentValue ?? const _Look(390);
  tester.view.physicalSize = Size(l.width, 1800);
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
            brightness: l.dark ? Brightness.dark : Brightness.light,
          ),
          builder: (context, c) => Directionality(
            textDirection: l.rtl ? TextDirection.rtl : TextDirection.ltr,
            child: c!,
          ),
          home: NewLookTheme(isDark: l.dark, child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// A button that opens [open] and keeps what it returned.
class _Opener extends StatelessWidget {
  const _Opener(this.open);

  final Future<void> Function(BuildContext) open;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        key: const ValueKey('open'),
        onPressed: () => open(context),
        child: const Text('open'),
      ),
    ),
  );
}

void main() {
  testWidgets('paste: sends text, keeps the draft id, pops the draft', (
    tester,
  ) async {
    final api = _Api();
    final store = MemoryPendingAiDraftStore();
    final events = <String, Map<String, Object>>{};
    AiDraft? result;
    await _pump(
      tester,
      _Opener((context) async {
        result = await showAddDataSheet(
          context,
          api: api,
          patientId: '45',
          episodes: const [(id: '7', name: 'AKI'), (id: '8', name: 'CKD')],
          store: store,
          recorder: _Recorder.new,
          picker: _Picker(),
          track: (e, p) => events[e] = p,
        );
      }),
    );
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('add-data-episode')), findsOneWidget);
    expect(find.byKey(const ValueKey('add-data-guided')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('add-data-save-files')));
    await tester.tap(find.byKey(const ValueKey('add-data-paste')));
    await tester.pumpAndSettle();
    final send = find.byKey(const ValueKey('add-data-send'));
    expect(tester.widget<NLPrimaryButton>(send).onPressed, isNull);
    await tester.enterText(
      find.byKey(const ValueKey('add-data-text')),
      'Admitted with AKI.',
    );
    await tester.pump();
    await tester.tap(send);
    await tester.pumpAndSettle();

    final input = api.inputs.single;
    expect(input.text, 'Admitted with AKI.');
    expect(input.inputType, 'text');
    expect(input.episodeId, '7');
    expect(input.saveFiles, isFalse);
    expect(store.ids['45'], '12');
    expect(result?.id, '12');
    expect(events['ai_draft_started'], {'input_type': 'text', 'files': 0});
    expect(tester.takeException(), isNull);
  }, variant: _looks);

  testWidgets('files: at most 10, remove, then send', (tester) async {
    final api = _Api();
    final picker = _Picker()..count = 8;
    await _pump(
      tester,
      _Opener(
        (context) => showAddDataSheet(
          context,
          api: api,
          patientId: '45',
          store: MemoryPendingAiDraftStore(),
          recorder: _Recorder.new,
          picker: picker,
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add-data-files')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('add-data-files-step')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('add-data-more')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('add-data-too-many')), findsOneWidget);
    expect(find.byKey(const ValueKey('add-data-file-9')), findsOneWidget);
    expect(find.byKey(const ValueKey('add-data-more')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('add-data-remove-0')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('add-data-send')));
    await tester.pumpAndSettle();
    expect(api.inputs.single.files, hasLength(9));
    expect(api.inputs.single.inputType, 'images');
    expect(api.inputs.single.saveFiles, isTrue);
  });

  testWidgets('picked copies stay for a retry and go with the sheet', (
    tester,
  ) async {
    final api = _Api()..fail = true;
    final deleted = <String>[];
    AddDataSheet sheet() => AddDataSheet(
      api: api,
      patientId: '45',
      option: AddDataOption.photos,
      store: MemoryPendingAiDraftStore(),
      recorder: _Recorder.new,
      picker: _Picker(),
      deleteCopies: (files) async => deleted.addAll(files.map((f) => f.path)),
    );
    await _pump(tester, Scaffold(body: sheet()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add-data-send')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('add-data-retry')), findsOneWidget);
    expect(deleted, isEmpty);

    // Sent again, and the sheet closed meanwhile: only after the answer.
    api
      ..fail = false
      ..hold = Completer<void>();
    await tester.tap(find.byKey(const ValueKey('add-data-retry')));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    expect(deleted, isEmpty);
    api.hold!.complete();
    await tester.pumpAndSettle();
    expect(deleted, ['photo0.jpg', 'photo1.jpg']);
  });

  testWidgets('a failed read changes nothing and can be retried', (
    tester,
  ) async {
    final api = _Api()..fail = true;
    final store = MemoryPendingAiDraftStore();
    await _pump(
      tester,
      _Opener(
        (context) => showAddDataSheet(
          context,
          api: api,
          patientId: '45',
          option: AddDataOption.photos,
          store: store,
          recorder: _Recorder.new,
          picker: _Picker(),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('add-data-files-step')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('add-data-send')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('add-data-failed')), findsOneWidget);
    expect(store.ids, isEmpty);
    api.fail = false;
    await tester.tap(find.byKey(const ValueKey('add-data-retry')));
    await tester.pumpAndSettle();
    expect(api.inputs, hasLength(2));
    expect(store.ids['45'], '12');
  });

  testWidgets('uploading then reading, with "you can leave"', (tester) async {
    final api = _Api()..hold = Completer<void>();
    await _pump(
      tester,
      _Opener(
        (context) => showAddDataSheet(
          context,
          api: api,
          patientId: '45',
          option: AddDataOption.files,
          store: MemoryPendingAiDraftStore(),
          recorder: _Recorder.new,
          picker: _Picker(),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add-data-send')));
    await tester.pump();
    expect(find.byKey(const ValueKey('add-data-sending')), findsOneWidget);
    expect(find.text('Uploading…'), findsOneWidget);
    expect(
      find.text('You can leave. The draft is kept for you.'),
      findsOneWidget,
    );
    api.hold!.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('add-data-sheet')), findsNothing);
  });

  testWidgets('record: level bars, Stop sends the audio', (tester) async {
    final api = _Api();
    late _Recorder rec;
    await _pump(
      tester,
      _Opener(
        (context) => showAddDataSheet(
          context,
          api: api,
          patientId: '45',
          option: AddDataOption.record,
          store: MemoryPendingAiDraftStore(),
          recorder: () => rec = _Recorder(),
          picker: _Picker(),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('recording-panel')), findsOneWidget);
    expect(rec.started, isTrue);
    rec._levels.add(0.8);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('recording-time')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('recording-stop')));
    await tester.tap(find.byKey(const ValueKey('recording-stop')));
    await tester.pumpAndSettle();
    expect(api.inputs.single.audio?.path, 'voice.m4a');
    expect(api.inputs.single.inputType, 'audio');
    expect(rec.disposed, isTrue);
  });

  testWidgets('record without the microphone says so', (tester) async {
    await _pump(
      tester,
      _Opener(
        (context) => showAddDataSheet(
          context,
          api: _Api(),
          patientId: '45',
          option: AddDataOption.record,
          store: MemoryPendingAiDraftStore(),
          recorder: () => _Recorder(allowed: false),
          picker: _Picker(),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
    expect(find.text('Allow the microphone to record.'), findsOneWidget);
  });

  testWidgets('guided discharge: checklist, ticks at the end, review', (
    tester,
  ) async {
    final api = _Api();
    final store = MemoryPendingAiDraftStore();
    final events = <String, Map<String, Object>>{};
    final entry = AiEntry(
      api: api,
      patientId: '45',
      episodeId: '7',
      store: store,
      recorder: _Recorder.new,
      picker: _Picker(),
      track: (e, p) => events[e] = p,
    );
    bool? applied;
    await _pump(
      tester,
      _Opener((context) async => applied = await entry.addData(context)),
    );
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add-data-guided')));
    await tester.pumpAndSettle();
    expect(find.byType(GuidedDischargePage), findsOneWidget);
    expect(api.calls, ['guided 7']);
    expect(find.text('Was the patient dialysed?'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
    await tester.tap(find.byKey(const ValueKey('guided-start')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('recording-panel')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('recording-stop')));
    await tester.tap(find.byKey(const ValueKey('recording-stop')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('guided-send-failed')), findsNothing);

    final input = api.inputs.single;
    expect(input.inputType, 'guided');
    expect(input.sectionIds, ['50', '51']);
    expect(events['guided_discharge_used'], {'questions_ticked': 2});
    expect(find.byKey(const ValueKey('ai-section-31')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('ai-accept-section-31')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ai-apply')));
    await tester.pumpAndSettle();
    expect(api.calls, contains('apply 12'));
    expect(applied, isTrue);
    expect(store.ids, isEmpty);
  });

  testWidgets('pending draft banner reopens the kept draft', (tester) async {
    final api = _Api();
    final store = MemoryPendingAiDraftStore()..ids['45'] = '12';
    final entry = AiEntry(
      api: api,
      patientId: '45',
      store: store,
      recorder: _Recorder.new,
      picker: _Picker(),
    );
    await _pump(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: PendingAiDraftBanner(
            store: store,
            patientId: '45',
            onReview: (id) async {
              await entry.review(context, draftId: id);
            },
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('ai-pending-banner')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ai-pending-review')));
    await tester.pumpAndSettle();
    expect(api.calls, ['get 12']);
    await tester.tap(find.byKey(const ValueKey('ai-discard')));
    await tester.pumpAndSettle();
    expect(api.calls, contains('discard 12'));
    expect(find.byKey(const ValueKey('ai-pending-banner')), findsNothing);
  });
}
