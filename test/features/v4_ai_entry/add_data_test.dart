import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_ai/data/ai_api.dart' show AiRefusal;
import 'package:egy_akin/features/v4_ai_entry/data/ai_activity.dart';
import 'package:egy_akin/features/v4_ai_entry/data/ai_draft_api.dart';
import 'package:egy_akin/features/v4_ai_entry/data/ai_inputs.dart';
import 'package:egy_akin/features/v4_ai_entry/data/pending_ai_draft.dart';
import 'package:egy_akin/features/v4_ai_entry/domain/ai_draft.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/add_data_sheet.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/ai_entry_flow.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/guided_discharge_page.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _fixture() =>
    jsonDecode(File('test/fixtures/api/v4/ai-draft.json').readAsStringSync())
        as Map<String, dynamic>;

class _Api implements AiDraftApi {
  final inputs = <AiDraftInput>[];
  final calls = <String>[];
  bool fail = false;

  /// Thrown by [create] instead.
  Object? refusal;

  /// Answered by [create] instead of the fixture.
  AiDraft? answer;
  AiDraftDecision? applied;
  Completer<void>? hold;
  List<GuidedPrompt> prompts = GuidedPrompt.listFromResponse({
    'data': [
      {'prompt': 'Was the patient dialysed?', 'section_id': 50},
      {'prompt': 'Medicines at discharge?', 'section_id': 51},
    ],
  });

  /// What [waiting] answers; null fails as an older server does.
  AiQueue? queue;

  @override
  Future<AiQueue> waiting(String patientId, {String? episodeId}) async =>
      queue ?? (throw Exception('older server'));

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
    if (refusal case final refusal?) throw refusal;
    if (answer case final answer?) return answer;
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
    applied = d;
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
  final calls = <String>[];

  @override
  Future<bool> start() async => started = allowed;

  @override
  Future<void> pause() async => calls.add('pause');

  @override
  Future<void> resume() async => calls.add('resume');

  @override
  Future<File?> stop() async => File('voice.m4a');

  @override
  Stream<double> get levels => _levels.stream;

  @override
  Stream<bool> get paused => const Stream.empty();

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

/// The server read it and found nothing for the form.
AiDraft _nothing(
  String inputType, {
  String? heard,
  List<String> files = const [],
}) => AiDraft.fromResponse({
  'data': {
    'id': 90,
    'status': 'ready',
    'input_type': inputType,
    'transcript': heard,
    'sections': const [],
    'medications': const [],
    'files': [
      for (final f in files) {'id': f, 'name': '$f.jpg'},
    ],
  },
});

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
    // The switch is about photos and files: not for a pasted note.
    expect(find.byKey(const ValueKey('add-data-save-files')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('add-data-paste')));
    await tester.pumpAndSettle();
    final send = find.byKey(const ValueKey('add-data-send'));
    expect(tester.widget<NLPrimaryButton>(send).enabled, isFalse);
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
    expect(find.byKey(const ValueKey('add-data-left-out')), findsOneWidget);
    // Which ones, not only how many.
    // Once chosen the first time, once left out the second.
    expect(find.text('report1.pdf'), findsNWidgets(2));
    expect(find.text('report7.pdf'), findsNWidgets(2));
    expect(find.text('Up to 10 files at a time.'), findsNWidgets(6));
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

  testWidgets('record: level bars, Send sends the audio', (tester) async {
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
    await tester.tap(find.byKey(const ValueKey('recording-send')));
    await tester.pumpAndSettle();
    expect(api.inputs.single.audio?.path, 'voice.m4a');
    expect(api.inputs.single.inputType, 'audio');
    expect(rec.disposed, isTrue);
  });

  testWidgets('record: pause, stop, then nothing goes before Send', (
    tester,
  ) async {
    final api = _Api();
    final recorders = <_Recorder>[];
    await _pump(
      tester,
      _Opener(
        (context) => showAddDataSheet(
          context,
          api: api,
          patientId: '45',
          option: AddDataOption.record,
          store: MemoryPendingAiDraftStore(),
          recorder: () {
            recorders.add(_Recorder());
            return recorders.last;
          },
          picker: _Picker(),
        ),
      ),
    );
    Future<void> press(String key) async {
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
    }

    await press('open');
    expect(find.text("Leave out the patient's name and ID."), findsOneWidget);
    await press('recording-pause');
    expect(find.text('Continue'), findsOneWidget);
    await press('recording-pause');
    expect(recorders.single.calls, ['pause', 'resume']);

    // Leaving while it records asks.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      find.text('The recording was not sent. It will be lost.'),
      findsOneWidget,
    );
    await press('nl-question-no');

    await press('recording-stop');
    expect(find.byKey(const ValueKey('recording-listen')), findsOneWidget);
    expect(api.inputs, isEmpty);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await press('nl-question-no');

    await press('recording-again');
    expect(find.byKey(const ValueKey('recording-stop')), findsOneWidget);
    await press('recording-stop');
    await press('recording-send');
    expect(api.inputs, hasLength(1));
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
    expect(find.byKey(const ValueKey('recording-problem')), findsOneWidget);
    // Another way is one press away.
    await tester.tap(find.byKey(const ValueKey('recording-paste')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('add-data-text')), findsOneWidget);
  });

  testWidgets('guided discharge: checklist, Stop in sight, review', (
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
    // One card for each section, and the doctor ticks.
    expect(find.byKey(const ValueKey('guided-section-50')), findsOneWidget);
    expect(find.byKey(const ValueKey('guided-section-51')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('guided-start')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('guided-prompt-0')));
    await tester.pump();
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(find.byKey(const ValueKey('recording-panel')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('guided-foot')),
        matching: find.byKey(const ValueKey('recording-stop')),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('recording-stop')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('recording-send')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('guided-send-failed')), findsNothing);

    final input = api.inputs.single;
    expect(input.inputType, 'guided');
    expect(input.sectionIds, ['50', '51']);
    expect(events['guided_discharge_used'], {'questions_ticked': 1});
    expect(find.byKey(const ValueKey('ai-section-31')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('ai-accept-section-31')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ai-apply')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
    await tester.pumpAndSettle();
    expect(api.calls, contains('apply 12'));
    expect(applied, isTrue);
    expect(store.ids, isEmpty);
  });

  testWidgets('guided discharge goes to the admission chosen in the sheet', (
    tester,
  ) async {
    final api = _Api();
    final entry = AiEntry(
      api: api,
      patientId: '45',
      episodes: const [(id: '7', name: 'AKI'), (id: '8', name: 'CKD')],
      episodeId: '7',
      store: MemoryPendingAiDraftStore(),
      recorder: _Recorder.new,
      picker: _Picker(),
    );
    await _pump(tester, _Opener((context) => entry.addData(context)));
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add-data-episode')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CKD').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add-data-guided')));
    await tester.pumpAndSettle();
    expect(api.calls, ['guided 8']);
  });

  testWidgets('guided discharge that found nothing keeps the recording', (
    tester,
  ) async {
    final api = _Api()..answer = _nothing('guided', heard: 'He went home.');
    final store = MemoryPendingAiDraftStore();
    final deleted = <String>[];
    await _pump(
      tester,
      GuidedDischargePage(
        api: api,
        patientId: '45',
        recorder: _Recorder.new,
        store: store,
        deleteCopies: (files) async => deleted.addAll(files.map((f) => f.path)),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('guided-start')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('recording-stop')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('recording-send')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('guided-nothing')), findsOneWidget);
    expect(find.text('He went home.'), findsOneWidget);
    // No "waiting for your review" for a draft with nothing in it.
    expect(store.ids, isEmpty);
    expect(deleted, isEmpty);

    await tester.tap(find.byKey(const ValueKey('ai-nothing-again')));
    await tester.pumpAndSettle();
    expect(api.inputs, hasLength(2));
    expect(api.inputs.last.audio?.path, 'voice.m4a');
    expect(api.calls.where((c) => c == 'discard 90'), hasLength(1));

    await tester.tap(find.byKey(const ValueKey('ai-nothing-change')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('recording-stop')), findsOneWidget);
  });

  testWidgets('a photo with nothing to read can still be kept', (tester) async {
    final api = _Api()..answer = _nothing('images', files: ['f1']);
    final store = MemoryPendingAiDraftStore();
    bool? changed;
    final entry = AiEntry(
      api: api,
      patientId: '45',
      store: store,
      recorder: _Recorder.new,
      picker: _Picker(),
    );
    await _pump(
      tester,
      _Opener(
        (context) async => changed = await entry.addData(
          context,
          option: AddDataOption.photos,
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add-data-send')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-nothing-found')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ai-keep-files')));
    await tester.pumpAndSettle();
    expect(api.applied?.files, {'f1'});
    expect(api.applied?.accepted, isEmpty);
    // Kept, so not thrown away, and the file reads again.
    expect(api.calls, ['apply 90']);
    expect(changed, isTrue);
    expect(store.ids, isEmpty);
  });

  testWidgets('closing after nothing was found leaves no draft behind', (
    tester,
  ) async {
    final api = _Api()..answer = _nothing('images', files: ['f1']);
    await _pump(
      tester,
      Scaffold(
        body: AddDataSheet(
          api: api,
          patientId: '45',
          option: AddDataOption.photos,
          store: MemoryPendingAiDraftStore(),
          recorder: _Recorder.new,
          picker: _Picker(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add-data-send')));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    expect(api.calls, ['discard 90']);
  });

  testWidgets("the server's reason is shown, and the files stay chosen", (
    tester,
  ) async {
    final api = _Api()
      ..refusal = const PatientApiException(
        PatientApiFailure.invalid,
        message: 'The page is not clear enough.',
      );
    await _pump(
      tester,
      Scaffold(
        body: AddDataSheet(
          api: api,
          patientId: '45',
          option: AddDataOption.photos,
          store: MemoryPendingAiDraftStore(),
          recorder: _Recorder.new,
          picker: _Picker(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add-data-send')));
    await tester.pumpAndSettle();
    expect(find.text('The page is not clear enough.'), findsOneWidget);
    // The same files would be refused again.
    expect(find.byKey(const ValueKey('add-data-retry')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('add-data-change')));
    await tester.pumpAndSettle();
    expect(find.text('photo0.jpg'), findsOneWidget);
    expect(find.text('photo1.jpg'), findsOneWidget);

    // The options, and back to the files again.
    await tester.tap(find.byKey(const ValueKey('add-data-back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add-data-chosen')));
    await tester.pumpAndSettle();
    expect(find.text('photo1.jpg'), findsOneWidget);
  });

  testWidgets('a note over the limit says so and is not sent', (tester) async {
    final api = _Api();
    await _pump(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: SizedBox(
            height: 1200,
            child: AddDataSheet(
              api: api,
              patientId: '45',
              option: AddDataOption.paste,
              store: MemoryPendingAiDraftStore(),
              recorder: _Recorder.new,
              picker: _Picker(),
            ),
          ),
        ),
      ),
    );
    await tester.enterText(
      find.byKey(const ValueKey('add-data-text')),
      'a' * (kAiMaxNote + 1),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('add-data-too-long')), findsOneWidget);
    final send = find.byKey(const ValueKey('add-data-send'));
    expect(tester.widget<NLPrimaryButton>(send).enabled, isFalse);
    await tester.enterText(
      find.byKey(const ValueKey('add-data-text')),
      'a' * kAiMaxNote,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('add-data-too-long')), findsNothing);
    expect(tester.widget<NLPrimaryButton>(send).enabled, isTrue);
  });

  testWidgets('one section: only its ids, its own admission, no guided', (
    tester,
  ) async {
    final api = _Api();
    final entry = AiEntry(
      api: api,
      patientId: '45',
      episodes: const [(id: '7', name: 'AKI'), (id: '8', name: 'CKD')],
      episodeId: '7',
      store: MemoryPendingAiDraftStore(),
      recorder: _Recorder.new,
      picker: _Picker(),
    );
    await _pump(
      tester,
      _Opener(
        (context) =>
            entry.addData(context, sectionIds: ['31', '32'], episodeId: '8'),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
    expect(find.text('AI fills this section only.'), findsOneWidget);
    expect(find.byKey(const ValueKey('add-data-episode')), findsNothing);
    expect(find.byKey(const ValueKey('add-data-guided')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('add-data-record-option')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('recording-stop')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('recording-send')));
    await tester.pumpAndSettle();
    expect(api.inputs.single.sectionIds, ['31', '32']);
    expect(api.inputs.single.episodeId, '8');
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
    // One press is not enough to lose it.
    expect(api.calls, isNot(contains('discard 12')));
    await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
    await tester.pumpAndSettle();
    expect(api.calls, contains('discard 12'));
    expect(find.byKey(const ValueKey('ai-pending-banner')), findsNothing);
  });

  AddDataSheet pasteSheet(_Api api, {AiActivity? activity}) => AddDataSheet(
    api: api,
    patientId: '45',
    option: AddDataOption.paste,
    store: MemoryPendingAiDraftStore(),
    activity: activity,
    recorder: _Recorder.new,
    picker: _Picker(),
  );

  Future<void> pasteAndSend(WidgetTester tester, {int presses = 1}) async {
    await tester.enterText(
      find.byKey(const ValueKey('add-data-text')),
      'Admitted with AKI.',
    );
    await tester.pump();
    final send = find.byKey(const ValueKey('add-data-send'));
    for (var i = 0; i < presses; i++) {
      await tester.tap(send, warnIfMissed: false);
    }
    await tester.pump();
  }

  testWidgets('a double press sends once', (tester) async {
    final api = _Api()..hold = Completer<void>();
    await _pump(tester, Scaffold(body: pasteSheet(api)));
    await pasteAndSend(tester, presses: 2);
    expect(api.inputs, hasLength(1));
    api.hold!.complete();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('the price stands beside Send before it is taken', (
    tester,
  ) async {
    for (final (next, text) in [
      (
        const AiNextPrice(free: true, freeDaily: 5, freeLeftToday: 2),
        'Free today: 2 of 5 left',
      ),
      (
        const AiNextPrice(creditCost: 1, balance: 8),
        'Takes 1 credit · you have 8',
      ),
    ]) {
      final api = _Api()..queue = AiQueue(next: next);
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, Scaffold(body: pasteSheet(api)));
      expect(find.text(text), findsOneWidget);
    }
    // An older server does not say: nothing is guessed.
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, Scaffold(body: pasteSheet(_Api())));
    expect(find.byKey(const ValueKey('ai-price')), findsNothing);
  });

  testWidgets('no credits left: the one card says why, and the note stays', (
    tester,
  ) async {
    final api = _Api()
      ..refusal = const AiRefusal(
        code: AiRefusal.noCredits,
        message: 'You have no AI credits left.',
      );
    await _pump(tester, Scaffold(body: pasteSheet(api)));
    await pasteAndSend(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-refusal-card')), findsOneWidget);
    expect(find.text('You have no AI credits left.'), findsOneWidget);
    // The same answer again would only be refused again.
    expect(find.byKey(const ValueKey('add-data-retry')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('add-data-change')));
    await tester.pumpAndSettle();
    expect(find.text('Admitted with AKI.'), findsOneWidget);
  });

  testWidgets('the file lists every draft that waits, from any device, and '
      'says what became of a reading nobody watched', (tester) async {
    final api = _Api()
      ..queue = AiQueue(
        waiting: [
          AiWaiting(
            id: '41',
            answers: 3,
            medications: 2,
            files: 1,
            createdAt: DateTime(2026, 12, 19, 9),
          ),
          const AiWaiting(id: '40'),
        ],
      );
    final activity = AiActivity();
    final opened = <String>[];
    await _pump(
      tester,
      Scaffold(
        body: PendingAiDraftBanner(
          store: MemoryPendingAiDraftStore(),
          patientId: '45',
          api: api,
          activity: activity,
          onReview: (id) async => opened.add(id),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('ai-pending-41')), findsOneWidget);
    expect(find.textContaining('3\u00a0values'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ai-pending-review-40')));
    expect(opened, ['40']);

    activity.started();
    await tester.pump();
    expect(find.byKey(const ValueKey('ai-still-reading')), findsOneWidget);
    activity.finished(unseenFailure: Exception('x'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-still-reading')), findsNothing);
    expect(find.byKey(const ValueKey('ai-reading-failed')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ai-reading-failed-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-reading-failed')), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: _looks);
}
