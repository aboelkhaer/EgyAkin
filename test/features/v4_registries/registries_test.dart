import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_registries/data/registries_api.dart';
import 'package:egy_akin/features/v4_registries/domain/registry_models.dart';
import 'package:egy_akin/features/v4_registries/presentation/my_registries_page.dart';
import 'package:egy_akin/features/v4_registries/presentation/suggestions_banner.dart';
import 'package:flutter_test/flutter_test.dart';

final _mine = {
  'value': true,
  'data': [
    {
      'key': 'ckd',
      'name': 'CKD',
      'name_ar': 'مرض الكلى المزمن',
      'badge': 'beta',
      'is_lead': true,
      'counts': {
        'cases': 42,
        'minimum_complete': 30,
        'pending_suggestions': 3,
        'events_this_month': 5,
      },
      'by_stage': [
        {'key': 'ckd_g3b', 'label': 'G3b', 'count': 12},
        {'key': 'ckd_g4', 'label': 'G4', 'count': 7},
      ],
    },
    {
      'key': 'aki',
      'name': 'AKI',
      'counts': {'cases': 4},
    },
  ],
};

final _suggestions = {
  'value': true,
  'data': [
    {
      'id': 1,
      'group_id': 'g1',
      'kind': 'add_classification',
      'message': 'Dialysis started: add CKD.',
      'label': 'Add CKD',
    },
    {
      'id': 2,
      'group_id': 'g1',
      'kind': 'set_stage',
      'message': 'Set stage G5D.',
      'label': 'Stage G5D',
    },
    {'id': 3, 'kind': 'set_stage', 'message': 'Latest eGFR fits G3b.'},
  ],
};

class _Api implements RegistriesApi {
  _Api({this.empty = false, this.fail = false});

  final bool empty;
  final bool fail;
  final accepted = <List<String>>[];
  final dismissed = <List<String>>[];

  @override
  Future<List<MyRegistry>> mine() async {
    if (fail) throw Exception('x');
    return empty ? const [] : MyRegistry.listFromResponse(_mine);
  }

  @override
  Future<List<RegistrySuggestion>> suggestions(String patientId) async {
    loads++;
    if (fail) throw Exception('x');
    return RegistrySuggestion.listFromResponse(_suggestions);
  }

  /// What accept/dismiss answer as `pending` (null: not sent).
  List<RegistrySuggestion>? pendingAfter;

  @override
  Future<List<RegistrySuggestion>?> accept(
    String patientId,
    List<String> ids,
  ) async {
    accepted.add(ids);
    if (acceptError != null) throw acceptError!;
    return pendingAfter;
  }

  Object? acceptError;
  int loads = 0;

  @override
  Future<List<RegistrySuggestion>?> dismiss(
    String patientId,
    List<String> ids,
  ) async {
    dismissed.add(ids);
    return pendingAfter;
  }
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
  const _Look(1280, dark: true),
});

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool page = false,
  _Look? look,
}) async {
  final l = look ?? _looks.currentValue ?? const _Look(390);
  tester.view.physicalSize = Size(l.width, 1600);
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
          home: page
              ? child
              : Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

void main() {
  test('live P3-L1 fixtures', () {
    final mine = MyRegistry.listFromResponse(_c('registries-mine.json'));
    final ckd = mine.first;
    expect(ckd.key, 'ckd');
    expect(ckd.badge, 'beta');
    expect(ckd.isLead, isTrue);
    expect(ckd.cases, 23);
    expect(ckd.minimumComplete, 15);
    expect(ckd.byStage.map((s) => s.label), ['G3a', 'G3b', 'G5D']);
    expect(ckd.manage, '/tools/registries/ckd/lead');
    expect(mine[1].isLead, isFalse);
    expect(mine[1].about, '/registries/hd');

    final list = RegistrySuggestion.listFromResponse(
      _c('patient-suggestions.json'),
    );
    final groups = RegistrySuggestion.grouped(list);
    expect(groups.map((g) => g.map((s) => s.id).toList()), [
      ['71', '72'],
      ['74'],
      ['75'],
    ]);
    expect(list.last.kind, 'population');
    final pending = RegistrySuggestion.pendingFromResponse(
      _c('patient-suggestions-accept.json'),
    );
    expect(pending!.single.id, '74');
    expect(
      RegistrySuggestion.pendingFromResponse(
        _c('patient-suggestions-dismiss.json'),
      ),
      isEmpty,
    );
  });

  test('the pending list from the server replaces the shown one', () async {
    final api = _Api()
      ..pendingAfter = RegistrySuggestion.pendingFromResponse(
        _c('patient-suggestions-accept.json'),
      );
    final cubit = SuggestionsCubit(api, '45');
    await cubit.load();
    await cubit.accept(cubit.state.groups.first);
    expect(cubit.state.items.map((s) => s.id), ['74']);
    await cubit.close();
  });

  test('models', () {
    final list = MyRegistry.listFromResponse(_mine);
    expect(list.first.cases, 42);
    expect(list.first.byStage.map((s) => s.label), ['G3b', 'G4']);
    expect(list.first.about, '/tools/registries/ckd');
    expect(list.first.manage, '/tools/registries/ckd/lead');
    expect(list.last.isLead, isFalse);
    final groups = RegistrySuggestion.grouped(
      RegistrySuggestion.listFromResponse(_suggestions),
    );
    expect(groups.map((g) => g.map((s) => s.id).toList()), [
      ['1', '2'],
      ['3'],
    ]);
  });

  test(
    '422 suggestion_stale: the list is read again, error passed on',
    () async {
      final api = _Api()
        ..acceptError = const PatientApiException(
          PatientApiFailure.invalid,
          message: 'This suggestion is out of date.',
        );
      var changed = 0;
      final cubit = SuggestionsCubit(api, '45', onChanged: () => changed++);
      await cubit.load();
      expect(api.loads, 1);
      await expectLater(
        cubit.accept(cubit.state.groups.first),
        throwsA(isA<PatientApiException>()),
      );
      expect(api.loads, 2);
      expect(changed, 0);
      expect(cubit.state.busy, isFalse);
      await cubit.close();
    },
  );

  test('accepting a group sends every row and reloads the file', () async {
    final api = _Api();
    var reloads = 0;
    final events = <String>[];
    final cubit = SuggestionsCubit(
      api,
      '45',
      onChanged: () => reloads++,
      track: (e, p) => events.add('$e ${p['kind']}'),
    );
    await cubit.load();
    await cubit.accept(cubit.state.groups.first);
    expect(api.accepted.single, ['1', '2']);
    expect(reloads, 1);
    expect(cubit.state.items.single.id, '3');
    expect(events, [
      'suggestion_accepted add_classification',
      'suggestion_accepted set_stage',
    ]);
    await cubit.dismiss(cubit.state.groups.first);
    expect(api.dismissed.single, ['3']);
    expect(reloads, 1);
    await cubit.close();
  });

  testWidgets('my registries cards and links', (tester) async {
    final opened = <String>[];
    final links = <String>[];
    await _pump(
      tester,
      BlocProvider(
        create: (_) => MyRegistriesCubit(_Api())..load(),
        child: MyRegistriesScreen(
          onOpenRegistry: (r) => opened.add(r.key),
          onOpenLink: (r, path, kind) => links.add('$kind $path'),
        ),
      ),
      page: true,
    );
    expect(find.byKey(const ValueKey('registry-card-ckd')), findsOneWidget);
    // Said once over the cards, not on each.
    expect(find.text('beta'), findsNothing);
    expect(find.byKey(const ValueKey('registries-beta')), findsOneWidget);
    expect(find.byKey(const ValueKey('registry-lead-ckd')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('registry-stage-ckd-ckd_g3b')),
      findsOneWidget,
    );
    // Manage only for leads.
    expect(find.byKey(const ValueKey('registry-manage-aki')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('registry-manage-ckd')));
    await tester.tap(find.byKey(const ValueKey('registry-about-aki')));
    expect(links, [
      'manage /tools/registries/ckd/lead',
      'about /tools/registries/aki',
    ]);
    await tester.tap(find.byKey(const ValueKey('registry-card-aki')));
    expect(opened, ['aki']);
  }, variant: _looks);

  testWidgets('a stage button opens the registry on that stage', (tester) async {
    final opened = <String>[];
    const ckd = MyRegistry(
      key: 'ckd',
      name: 'CKD',
      cases: 5,
      byStage: [
        RegistryStageCount(key: 'ckd_g3b', label: 'G3b'),
        RegistryStageCount(key: 'ckd_g4', label: 'G4', count: 2),
      ],
    );
    await _pump(
      tester,
      RegistryCard(
        registry: ckd,
        onTap: () => opened.add('list'),
        onLink: (_, _) {},
        onStage: (stage) => opened.add(stage?.key ?? 'none'),
      ),
      look: const _Look(390),
    );
    // Empty stages stay away; what has no stage is said.
    expect(find.textContaining('G3b'), findsNothing);
    await tester.tap(find.text('G4 · 2'));
    await tester.tap(find.text('No stage · 3'));
    await tester.tap(find.byKey(const ValueKey('registry-open-ckd')));
    expect(opened, ['ckd_g4', 'none', 'list']);
  });

  test('a stage has its name from the server, not its key', () {
    final registry = MyRegistry.fromJson({
      'key': 'ckd',
      'name': 'CKD',
      'by_stage': [
        {'key': 'ckd_g4', 'name': 'G4', 'count': 2},
      ],
    });
    expect(registry!.byStage.single.label, 'G4');
  });

  testWidgets('my registries empty state', (tester) async {
    await _pump(
      tester,
      BlocProvider(
        create: (_) => MyRegistriesCubit(_Api(empty: true))..load(),
        child: MyRegistriesScreen(
          onOpenRegistry: (_) {},
          onOpenLink: (_, _, _) {},
        ),
      ),
      page: true,
      look: const _Look(390),
    );
    expect(find.byKey(const ValueKey('registries-empty')), findsOneWidget);
  });

  testWidgets('suggestions banner: accept both, choose, dismiss', (
    tester,
  ) async {
    final api = _Api();
    final cubit = SuggestionsCubit(api, '45')..load();
    await _pump(
      tester,
      BlocProvider.value(value: cubit, child: const SuggestionsBanner()),
    );
    expect(find.text('Accept both'), findsOneWidget);
    expect(find.byKey(const ValueKey('suggestion-choose-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('suggestion-choose-3')), findsNothing);
    // Beside the text on a wide card, under it on a phone.
    final card = tester.getRect(find.byKey(const ValueKey('suggestion-3')));
    expect(card.height, card.width > 800 ? lessThan(100) : greaterThan(90));

    await tester.tap(find.byKey(const ValueKey('suggestion-choose-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('suggestion-pick-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('suggestion-pick-save')));
    await tester.pumpAndSettle();
    expect(api.accepted.single, ['1']);

    await tester.tap(find.byKey(const ValueKey('suggestion-dismiss-3')));
    await tester.pumpAndSettle();
    expect(api.dismissed.single, ['3']);
    expect(find.byKey(const ValueKey('suggestion-3')), findsNothing);
    await cubit.close();
  }, variant: _looks);

  testWidgets('read-only file and failed list', (tester) async {
    final cubit = SuggestionsCubit(_Api(), '45')..load();
    await _pump(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const SuggestionsBanner(canEdit: false),
      ),
      look: const _Look(390),
    );
    expect(find.text('Accept both'), findsNothing);
    await cubit.close();

    final failed = SuggestionsCubit(_Api(fail: true), '45')..load();
    await _pump(
      tester,
      BlocProvider.value(
        value: failed,
        child: const SuggestionsBanner(fallback: Text('old line')),
      ),
      look: const _Look(390),
    );
    expect(find.text('old line'), findsOneWidget);
    await failed.close();
  });
}
