import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart' hide Center;
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:egy_akin/features/v4_patient_file/data/patient_file_repository.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_summary.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/registries_sheet.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/v4_patient_file_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

Map<String, dynamic> _node(
  String key,
  String name, {
  String kind = 'registry',
  String endsOn = 'manual',
  List<String> implies = const [],
  List<Map<String, dynamic>> children = const [],
}) => {
  'id': key.hashCode,
  'key': key,
  'name': name,
  'kind': kind,
  'ends_on': endsOn,
  'implies': implies,
  'children': children,
};

final _tree = ClassificationNode.listFromResponse({
  'data': [
    _node('aki', 'AKI', endsOn: 'submit'),
    _node(
      'ckd',
      'CKD',
      children: [
        _node('ckd_g3b', 'G3b'),
        _node('ckd_g4', 'G4'),
        _node('ckd_g5d', 'G5D'),
      ],
    ),
    _node('hd', 'Hemodialysis', implies: ['ckd', 'ckd_g5d']),
    _node('pregnancy', 'Pregnancy', kind: 'population'),
  ],
});

Map<String, dynamic> _episode(
  int id,
  String key,
  String name, {
  String status = 'open',
  String? stage,
  String endsOn = 'manual',
  String? endedAt,
}) => {
  'id': id,
  'classification_key': key,
  'name': name,
  'stage': stage == null
      ? null
      : {'key': stage, 'label': stage.split('_').last.toUpperCase()},
  'status': status,
  'is_population': false,
  'started_at': '2025-03-02',
  'ended_at': endedAt,
  'ends_on': endsOn,
};

final _ckd = _episode(7, 'ckd', 'CKD', stage: 'ckd_g3b');
final _akiOpen = _episode(9, 'aki', 'AKI', endsOn: 'submit');
final _akiDone = _episode(
  9,
  'aki',
  'AKI',
  status: 'submitted',
  endsOn: 'submit',
  endedAt: '2026-10-20',
);

PatientOverview _overview(
  List<Map<String, dynamic>> episodes, {
  bool canEdit = true,
}) => PatientOverview.fromResponse({
  'data': {
    'id': 45,
    'is_owner': true,
    'name': 'Sara',
    'center': {'id': 3, 'name': 'Mansoura University Hospital'},
    'episodes': episodes,
    'permissions': {'edit': canEdit},
  },
});

class _Api implements PatientApiV4 {
  final added = <Map<String, dynamic>>[];
  final updated = <String, Map<String, dynamic>>{};

  /// Refuses the add of this key.
  String? refuse;

  /// The server's list after a change, for the page test.
  List<Map<String, dynamic>> episodes = [_ckd, _akiDone];

  static const refusal = PatientApiException(
    PatientApiFailure.invalid,
    message: 'This registry is already open.',
    errors: {
      'classification_key': ['This registry is already open.'],
    },
  );

  @override
  Future<List<ClassificationNode>> classifications() async => _tree;

  @override
  Future<PatientEpisode?> addClassification(
    String patientId,
    Map<String, dynamic> body,
  ) async {
    if (body['classification_key'] == refuse) throw refusal;
    added.add(body);
    episodes = [...episodes, _episode(12, 'aki', 'AKI', endsOn: 'submit')];
    return PatientEpisode.fromJson(
      _episode(12, '${body['classification_key']}', 'New'),
    );
  }

  @override
  Future<PatientEpisode?> updateClassification(
    String patientId,
    String episodeId,
    Map<String, dynamic> body,
  ) async {
    updated[episodeId] = body;
    return null;
  }

  @override
  Future<PatientForm> form(String patientId, {String? episodeId}) =>
      throw const PatientApiException(PatientApiFailure.offline);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _Repo implements PatientFileRepository {
  _Repo(this.api, {this.canEdit = true});

  final _Api api;
  final bool canEdit;

  @override
  Future<PatientOverview> overview(String patientId) async =>
      _overview(api.episodes, canEdit: canEdit);

  @override
  Future<List<JourneyItem>> journey(String patientId) async => const [];

  @override
  Future<PatientSummary> summary(String patientId) =>
      throw const PatientApiException(PatientApiFailure.notFound);

  @override
  Future<List<PatientFileItem>> files(String patientId) async => const [];
}

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

bool _enabled(WidgetTester tester) =>
    tester.widget<NLPrimaryButton>(_key('registries-save')).onPressed != null;

/// Opens the sheet; the list gets what it pops with.
Future<List<RegistriesChange?>> _open(
  WidgetTester tester,
  _Api api,
  List<Map<String, dynamic>> episodes, {
  bool unsaved = false,
  Future<Center?> Function(String?)? pickCenter,
}) async {
  final popped = <RegistriesChange?>[];
  await pumpDesktop(
    tester,
    Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () async => popped.add(
            await Navigator.of(context).push<RegistriesChange>(
              MaterialPageRoute(
                builder: (_) => Scaffold(
                  body: RegistriesSheet(
                    api: api,
                    overview: _overview(episodes),
                    hasUnsavedAnswers: unsaved,
                    pickCenter: pickCenter,
                    now: DateTime(2026, 12, 23, 15),
                  ),
                ),
              ),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return popped;
}

void main() {
  test('an episode is active until the server ends it', () {
    PatientEpisode of(Map<String, dynamic> raw) =>
        PatientEpisode.fromJson(raw)!;
    expect(of(_ckd).isActive, isTrue);
    expect(of({..._ckd, 'status': 'submitted'}).isActive, isTrue);
    expect(
      of({..._ckd, 'status': 'ended', 'ended_at': '2026-12-01'}).isActive,
      isFalse,
    );
    expect(of(_akiOpen).isActive, isTrue);
    expect(of(_akiDone).isActive, isFalse);
  });

  testWidgets('a second AKI admission, in another center', (tester) async {
    final api = _Api();
    final popped = await _open(
      tester,
      api,
      [_ckd, _akiDone],
      pickCenter: (current) async {
        expect(current, '3');
        return const Center(id: '8', name: 'Cairo Hospital');
      },
    );
    // The submitted admission is not managed any more.
    expect(_key('manage-episode-9'), findsNothing);
    await _tap(tester, 'registries-add');
    // Populations are suggested, not picked here.
    expect(_key('registries-pick-pregnancy'), findsNothing);
    await _tap(tester, 'registries-pick-ckd');
    // Already open: nothing happens.
    expect(_key('registries-save'), findsNothing);
    expect(
      find.textContaining('New admission. The last one ended on'),
      findsOneWidget,
    );
    await _tap(tester, 'registries-pick-aki');
    await tester.tap(find.text('Mansoura University Hospital'));
    await tester.pumpAndSettle();
    expect(find.text('Cairo Hospital'), findsOneWidget);
    await _tap(tester, 'registries-save');
    expect(api.added, [
      {'classification_key': 'aki', 'started_at': '2026-12-23', 'center_id': 8},
    ]);
    expect(popped.single!.warning, isNull);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('an open AKI says to submit it first', (tester) async {
    await _open(tester, _Api(), [_akiOpen]);
    expect(find.text('Ends with the final submit.'), findsOneWidget);
    expect(_key('episode-end-9'), findsNothing);
    expect(_key('episode-stage-9'), findsNothing);
    await _tap(tester, 'registries-add');
    expect(
      find.text('Already open. Submit it first to add a new admission.'),
      findsOneWidget,
    );
    await _tap(tester, 'registries-pick-aki');
    expect(_key('registries-save'), findsNothing);
  }, variant: desktopWidths);

  testWidgets('a new registry with its stage; a refused stage is told', (
    tester,
  ) async {
    final api = _Api()..refuse = 'ckd_g4';
    final popped = await _open(tester, api, [_akiOpen]);
    await _tap(tester, 'registries-add');
    await _tap(tester, 'registries-pick-ckd');
    // On dialysis is never picked by hand.
    expect(_key('registries-stage-ckd_g5d'), findsNothing);
    await _tap(tester, 'registries-stage-ckd_g4');
    await _tap(tester, 'registries-save');
    expect(api.added.single['classification_key'], 'ckd');
    expect(popped.single!.warning, contains('the stage was not saved'));
    expect(popped.single!.warning, contains('already open'));

    api
      ..refuse = null
      ..added.clear();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await _tap(tester, 'registries-add');
    await _tap(tester, 'registries-pick-ckd');
    await _tap(tester, 'registries-stage-ckd_g4');
    await _tap(tester, 'registries-save');
    expect(api.added.last, {
      'classification_key': 'ckd_g4',
      'started_at': '2026-12-23',
      'parent_episode_id': 12,
      'center_id': 3,
    });
  }, variant: desktopWidths);

  testWidgets('hemodialysis says that it moves CKD to G5D', (tester) async {
    final api = _Api();
    await _open(tester, api, [_ckd]);
    await _tap(tester, 'registries-add');
    await _tap(tester, 'registries-pick-hd');
    expect(find.text('Also adds G5D'), findsOneWidget);
    expect(_key('registries-stage-note'), findsOneWidget);
    await _tap(tester, 'registries-save');
    // The server adds the rest itself.
    expect(api.added.single['classification_key'], 'hd');
  }, variant: desktopWidths);

  testWidgets('change the stage', (tester) async {
    final api = _Api();
    final popped = await _open(tester, api, [_ckd]);
    await _tap(tester, 'episode-stage-7');
    expect(find.textContaining('stays in the file with stage G3B'), findsOne);
    expect(find.text('Current stage'), findsOneWidget);
    expect(_key('registries-stage-ckd_g5d'), findsNothing);
    expect(_enabled(tester), isFalse);
    await _tap(tester, 'registries-stage-ckd_g4');
    await _tap(tester, 'registries-save');
    expect(api.added, [
      {
        'classification_key': 'ckd_g4',
        'started_at': '2026-12-23',
        'parent_episode_id': 7,
      },
    ]);
    expect(popped, hasLength(1));
  }, variant: desktopWidths);

  testWidgets('on dialysis the stage waits for the end of dialysis', (
    tester,
  ) async {
    final g5d = _episode(7, 'ckd', 'CKD', stage: 'ckd_g5d');
    await _open(tester, _Api(), [g5d, _episode(8, 'hd', 'Hemodialysis')]);
    expect(_key('episode-stage-7'), findsNothing);
    expect(_key('stage-by-dialysis-7'), findsOneWidget);
    expect(_key('episode-end-8'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await _open(tester, _Api(), [g5d]);
    expect(_key('episode-stage-7'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('end needs a reason', (tester) async {
    final api = _Api();
    final popped = await _open(tester, api, [_ckd]);
    await _tap(tester, 'episode-end-7');
    expect(_enabled(tester), isFalse);
    await tester.enterText(
      find.descendant(
        of: _key('registries-reason'),
        matching: find.byType(EditableText),
      ),
      ' Moved abroad ',
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'registries-save');
    expect(api.updated, {
      '7': {
        'status': 'ended',
        'ended_at': '2026-12-23',
        'end_reason': 'Moved abroad',
      },
    });
    expect(popped, hasLength(1));
  }, variant: desktopWidths);

  testWidgets("a refusal keeps the sheet open with the server's words", (
    tester,
  ) async {
    final api = _Api()..refuse = 'ckd_g4';
    final popped = await _open(tester, api, [_ckd]);
    await _tap(tester, 'episode-stage-7');
    await _tap(tester, 'registries-stage-ckd_g4');
    await _tap(tester, 'registries-save');
    expect(find.text('This registry is already open.'), findsOneWidget);
    expect(popped, isEmpty);
    expect(_enabled(tester), isTrue);
  }, variant: desktopWidths);

  testWidgets('unsaved answers come first', (tester) async {
    await _open(tester, _Api(), [_ckd], unsaved: true);
    expect(_key('registries-unsaved'), findsOneWidget);
    await _tap(tester, 'episode-stage-7');
    await _tap(tester, 'episode-end-7');
    await _tap(tester, 'registries-add');
    expect(_key('manage-episode-7'), findsOneWidget);
    expect(_key('registries-save'), findsNothing);
  }, variant: desktopWidths);

  testWidgets('Manage on the patient file, and the new admission shows', (
    tester,
  ) async {
    final api = _Api();
    await pumpDesktop(
      tester,
      V4PatientFilePage(
        patientId: '45',
        repository: _Repo(api),
        api: api,
        openSections: () {},
      ),
    );
    await tester.pumpAndSettle();
    expect(_key('registry-12'), findsNothing);
    await tester.ensureVisible(find.text('Manage'));
    await tester.tap(find.text('Manage'));
    await tester.pumpAndSettle();
    await _tap(tester, 'registries-add');
    await _tap(tester, 'registries-pick-aki');
    await _tap(tester, 'registries-save');
    expect(_key('registries-sheet'), findsNothing);
    expect(find.text('Registries updated'), findsOneWidget);
    expect(_key('registry-12'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('no Manage without the right to edit', (tester) async {
    final api = _Api();
    await pumpDesktop(
      tester,
      V4PatientFilePage(
        patientId: '45',
        repository: _Repo(api, canEdit: false),
        api: api,
        openSections: () {},
      ),
    );
    await tester.pumpAndSettle();
    expect(_key('overview-registries'), findsOneWidget);
    expect(find.text('Manage'), findsNothing);
  }, variant: desktopWidths);
}
