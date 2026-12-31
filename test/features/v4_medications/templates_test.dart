import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_medications/data/medications_api.dart';
import 'package:egy_akin/features/v4_medications/data/templates_api.dart';
import 'package:egy_akin/features/v4_medications/domain/medication_models.dart';
import 'package:egy_akin/features/v4_medications/domain/treatment_template.dart';
import 'package:egy_akin/features/v4_medications/presentation/medications_cubit.dart';
import 'package:egy_akin/features/v4_medications/presentation/medications_tab.dart';
import 'package:egy_akin/features/v4_medications/presentation/my_templates_page.dart';
import 'package:egy_akin/features/v4_medications/presentation/templates_sheets.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _med(String id, {String setting = 'discharge'}) => {
  'id': id,
  'setting': setting,
  'name_text': 'Amlodipine',
  'strength': '5 mg',
  'dose': '1',
  'dose_unit': 'tab',
  'frequency': 'od',
  'route': 'oral',
  'start_date': '2026-01-02',
  'ongoing': true,
  'patient_classification_id': 7,
};

Map<String, dynamic> _tpl(String id, {bool shared = false, int items = 2}) => {
  'id': id,
  'name': shared ? 'Unit CKD discharge' : 'My HD list $id',
  'shared': shared,
  'registry': shared ? {'name': 'CKD'} : null,
  'items': [
    for (var i = 0; i < items; i++)
      {
        'name_text': i == 0 ? 'Furosemide' : 'Bisoprolol',
        'strength': i == 0 ? '40 mg' : '5 mg',
        'setting': 'discharge',
        'ongoing': true,
      },
  ],
  'uses_count': 3,
};

class _Meds implements MedicationsApi {
  _Meds({this.discharge = true, this.stopped = false});

  bool discharge;
  bool stopped;
  int lists = 0;

  @override
  Future<MedicationList> medications(String patientId) async {
    lists++;
    return MedicationList([
      Medication.fromJson(_med('1', setting: 'current'))!,
      if (discharge) Medication.fromJson(_med('2'))!,
      if (stopped)
        Medication.fromJson({
          ..._med('3'),
          'name_text': 'Stopped drug',
          'ongoing': false,
          'end_date': '2026-02-01',
          'stop_reason': 'side_effect',
        })!,
    ]);
  }

  @override
  Future<MedicationOptions> options() async => MedicationOptions.empty;

  @override
  Future<DrugSearchResult> searchDrugs(String search, {int page = 1}) async =>
      const DrugSearchResult(
        generics: [DrugGeneric(id: '7', name: 'Bisoprolol')],
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Templates implements TemplatesApi {
  _Templates({this.fail = false, List<Map<String, dynamic>>? list})
    : list = list ?? [_tpl('s1', shared: true), _tpl('m1'), _tpl('m2')];

  bool fail;
  PatientApiException? refuse;
  final List<Map<String, dynamic>> list;
  final calls = <String>[];
  Map<String, dynamic>? lastCreate;
  Map<String, dynamic>? lastUpdate;

  @override
  Future<List<TreatmentTemplate>> templates() async {
    calls.add('list');
    if (fail) throw Exception('x');
    return TreatmentTemplate.listFromResponse({'data': list});
  }

  @override
  Future<TreatmentTemplate?> create({
    required String name,
    required List<Map<String, dynamic>> items,
    bool includeNote = false,
    String? patientId,
  }) async {
    lastCreate = {
      'name': name,
      'items': items,
      'include_note': includeNote,
      'patient_id': patientId,
    };
    return TreatmentTemplate.fromJson({
      'id': 'n',
      'name': name,
      'items': items,
    });
  }

  @override
  Future<TreatmentTemplate?> update(
    String id, {
    required String name,
    required List<Map<String, dynamic>> items,
  }) async {
    if (fail) throw Exception('x');
    if (refuse != null) throw refuse!;
    lastUpdate = {'id': id, 'name': name, 'items': items};
    return null;
  }

  @override
  Future<void> delete(String id) async => calls.add('delete $id');

  @override
  Future<List<Medication>> apply(
    String patientId,
    String templateId, {
    AlreadyListed? alreadyListed,
  }) async {
    calls.add(['apply $patientId $templateId', ?alreadyListed?.name].join(' '));
    if (refuse != null && alreadyListed == null) throw refuse!;
    return const [];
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
});

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool scroll = true,
  _Look? look,
}) async {
  final l = look ?? _looks.currentValue ?? const _Look(390);
  tester.view.physicalSize = Size(l.width, 2400);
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
          home: NewLookTheme(
            isDark: l.dark,
            child: scroll
                ? Scaffold(body: SingleChildScrollView(child: child))
                : child,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openMenu(WidgetTester tester) async {
  final menu = find.byKey(const ValueKey('meds-templates-discharge'));
  await tester.ensureVisible(menu);
  await tester.tap(menu);
  await tester.pumpAndSettle();
}

void main() {
  test('template json, titles and rows from medicines', () {
    final list = TreatmentTemplate.listFromResponse({
      'data': [
        _tpl('s1', shared: true),
        {'id': 'x'},
        _tpl('m1', items: 1),
      ],
    });
    expect(list.map((t) => t.id), ['s1', 'm1']);
    expect(list.first.shared, isTrue);
    expect(list.first.registryName, 'CKD');
    expect(list.first.medicines.map((m) => m.title), [
      'Furosemide 40 mg',
      'Bisoprolol 5 mg',
    ]);
    expect(list.first.usesCount, 3);
    final rows = TreatmentTemplate.itemsOf([
      Medication.fromJson({..._med('2'), 'drug_id': 70, 'generic_id': 7})!,
    ]);
    // Numbers: the server drops a link that comes as text.
    expect(rows.single['drug_id'], 70);
    expect(rows.single['generic_id'], 7);
    expect(rows.single['name_text'], 'Amlodipine');
    expect(rows.single['setting'], 'discharge');
    expect(rows.single['start_date'], isNull);
    expect(rows.single['end_date'], isNull);
    expect(rows.single['patient_classification_id'], isNull);
  });

  testWidgets('Discharge applies a template and reloads', (tester) async {
    final meds = _Meds();
    final api = _Templates();
    final cubit = MedicationsCubit(meds, '5')..load();
    await _pump(
      tester,
      BlocProvider.value(
        value: cubit,
        child: MedicationsTab(
          api: meds,
          patientId: '5',
          wide: _looks.currentValue!.width >= 900,
          templatesApi: api,
        ),
      ),
    );
    // Only the Discharge card has the menu.
    expect(find.byKey(const ValueKey('meds-templates-current')), findsNothing);
    await _openMenu(tester);
    await tester.tap(find.byKey(const ValueKey('meds-apply-template')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('template-s1')), findsOneWidget);
    expect(find.byKey(const ValueKey('template-m1')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('template-s1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('template-preview')), findsOneWidget);
    expect(find.text('Furosemide 40 mg'), findsOneWidget);
    final before = meds.lists;
    await tester.tap(find.byKey(const ValueKey('template-add')));
    await tester.pumpAndSettle();
    expect(api.calls, contains('apply 5 s1'));
    expect(find.byKey(const ValueKey('template-preview')), findsNothing);
    expect(meds.lists, greaterThan(before));
    expect(tester.takeException(), isNull);
    await cubit.close();
  }, variant: _looks);

  testWidgets(
    'a shared template says who reviewed it and its limits above Add',
    (tester) async {
      const review = 'لم يراجع أي طبيب هذا القالب بعد.';
      const limit = 'تصفية كرياتينين من 15 إلى 30: نصف الجرعة.';
      final api = _Templates(
        list: [
          {..._tpl('s1', shared: true), 'source_note': '$review\n$limit'},
          _tpl('m1'),
        ],
      );
      await _pump(tester, ApplyTemplateSheet(api: api, patientId: '5'));
      await tester.tap(find.byKey(const ValueKey('template-s1')));
      await tester.pumpAndSettle();
      final notice = find.widgetWithText(NLNotice, review);
      expect(notice, findsOneWidget);
      expect(find.text(limit), findsOneWidget);
      final add = tester.getTopLeft(find.byKey(const ValueKey('template-add')));
      expect(tester.getBottomLeft(notice).dy, lessThan(add.dy));
      expect(tester.getBottomLeft(find.text(limit)).dy, lessThan(add.dy));
      await tester.tap(find.byKey(const ValueKey('template-back')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('template-m1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('template-source-note')), findsNothing);
      expect(tester.takeException(), isNull);
    },
    variant: _looks,
  );

  testWidgets('a pull down closes the template sheet, from either page', (
    tester,
  ) async {
    await _pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showApplyTemplateSheet(
            context,
            api: _Templates(),
            patientId: '5',
            onManage: () {},
          ),
          child: const Text('open'),
        ),
      ),
      look: const _Look(390),
    );
    Future<void> pull(String key) async {
      await tester.timedDrag(
        find.byKey(ValueKey(key)),
        const Offset(0, 900),
        const Duration(milliseconds: 600),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ApplyTemplateSheet), findsNothing);
    }

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('templates-manage')), findsOneWidget);
    await pull('template-m1');

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('template-s1')));
    await tester.pumpAndSettle();
    await pull('template-item-0');
  });

  for (final (key, answer) in [
    ('med-ask-confirm', 'skip'),
    ('med-ask-cancel', 'add'),
  ]) {
    testWidgets('a template with a medicine already there asks: $answer', (
      tester,
    ) async {
      final meds = _Meds();
      final api = _Templates()
        ..refuse = const PatientApiException(
          PatientApiFailure.duplicate,
          message: 'Already in the list: Furosemide.',
          code: medicineAlreadyListed,
        );
      final cubit = MedicationsCubit(meds, '5')..load();
      await _pump(
        tester,
        BlocProvider.value(
          value: cubit,
          child: MedicationsTab(api: meds, patientId: '5', templatesApi: api),
        ),
      );
      await _openMenu(tester);
      await tester.tap(find.byKey(const ValueKey('meds-apply-template')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('template-s1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('template-add')));
      await tester.pumpAndSettle();
      expect(find.text('Already in the list: Furosemide.'), findsOneWidget);
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
      expect(api.calls.last, 'apply 5 s1 $answer');
      expect(find.byKey(const ValueKey('template-preview')), findsNothing);
      await cubit.close();
    });
  }

  testWidgets('Save as template needs a name and sends the rows', (
    tester,
  ) async {
    // A stopped medicine stays out of the template.
    final meds = _Meds(stopped: true);
    final api = _Templates();
    final cubit = MedicationsCubit(meds, '5')..load();
    await _pump(
      tester,
      BlocProvider.value(
        value: cubit,
        child: MedicationsTab(api: meds, patientId: '5', templatesApi: api),
      ),
    );
    await _openMenu(tester);
    await tester.tap(find.byKey(const ValueKey('meds-save-template')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('template-save')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Still needed'), findsOneWidget);
    expect(api.lastCreate, isNull);
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('template-name')),
        matching: find.byType(EditableText),
      ),
      'HD discharge',
    );
    await tester.tap(find.byKey(const ValueKey('template-include-note')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('template-save')));
    await tester.pumpAndSettle();
    expect(api.lastCreate!['name'], 'HD discharge');
    expect(api.lastCreate!['include_note'], isTrue);
    expect(api.lastCreate!['patient_id'], '5');
    expect(
      (api.lastCreate!['items'] as List).single['name_text'],
      'Amlodipine',
    );
    expect(find.text('Template saved'), findsOneWidget);
    await cubit.close();
  });

  testWidgets('no menu without the API, for a viewer; no Save when empty', (
    tester,
  ) async {
    final meds = _Meds(discharge: false);
    final api = _Templates();
    final cubit = MedicationsCubit(meds, '5')..load();
    Future<void> show({TemplatesApi? templates, bool canEdit = true}) => _pump(
      tester,
      BlocProvider.value(
        value: cubit,
        child: MedicationsTab(
          key: UniqueKey(),
          api: meds,
          patientId: '5',
          canEdit: canEdit,
          templatesApi: templates,
        ),
      ),
    );
    final menu = find.byKey(const ValueKey('meds-templates-discharge'));
    await show();
    expect(menu, findsNothing);
    await show(templates: api, canEdit: false);
    expect(menu, findsNothing);
    await show(templates: api);
    expect(menu, findsOneWidget);
    await _openMenu(tester);
    expect(find.byKey(const ValueKey('meds-apply-template')), findsOneWidget);
    expect(find.byKey(const ValueKey('meds-save-template')), findsNothing);
    await cubit.close();
  });

  testWidgets('My templates: own only, rename, remove a medicine', (
    tester,
  ) async {
    final api = _Templates();
    await _pump(
      tester,
      MyTemplatesPage(api: api, medicationsApi: _Meds()),
      scroll: false,
    );
    expect(find.byKey(const ValueKey('my-template-m1')), findsOneWidget);
    expect(find.byKey(const ValueKey('my-template-m2')), findsOneWidget);
    expect(find.byKey(const ValueKey('my-template-s1')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('my-template-rename-m1')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('template-rename-name')),
        matching: find.byType(EditableText),
      ),
      'Renamed',
    );
    await tester.tap(find.byKey(const ValueKey('template-rename-save')));
    await tester.pumpAndSettle();
    expect(api.lastUpdate!['id'], 'm1');
    expect(api.lastUpdate!['name'], 'Renamed');
    expect(find.text('Renamed'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('my-template-remove-m1-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
    await tester.pumpAndSettle();
    expect(api.lastUpdate!['name'], 'Renamed');
    expect(
      (api.lastUpdate!['items'] as List).single['name_text'],
      'Bisoprolol',
    );
    // The last medicine stays, and the page says why.
    api.lastUpdate = null;
    await tester.tap(find.byKey(const ValueKey('my-template-remove-m1-0')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      find.byKey(const ValueKey('template-last-medicine')),
      findsOneWidget,
    );
    expect(api.lastUpdate, isNull);
    expect(tester.takeException(), isNull);
  }, variant: _looks);

  testWidgets('New template: a name, then its first medicine', (tester) async {
    final api = _Templates(list: []);
    await _pump(
      tester,
      MyTemplatesPage(api: api, medicationsApi: _Meds()),
      scroll: false,
    );
    expect(find.byKey(const ValueKey('my-templates-empty')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('my-templates-new')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('template-rename-name')),
        matching: find.byType(EditableText),
      ),
      'After transplant',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('template-rename-save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('medicine-editor')), findsOneWidget);
    // A template has no days of its own.
    expect(find.byKey(const ValueKey('med-start')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('med-drug')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('drug-search')),
        matching: find.byType(EditableText),
      ),
      'bis',
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drug-any-7')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('med-save')));
    await tester.tap(find.byKey(const ValueKey('med-save')));
    await tester.pumpAndSettle();
    final ask = find.byKey(const ValueKey('med-ask-confirm'));
    if (ask.evaluate().isNotEmpty) {
      await tester.tap(ask);
      await tester.pumpAndSettle();
    }
    expect(api.lastCreate!['name'], 'After transplant');
    final item = (api.lastCreate!['items'] as List).single as Map;
    expect(item['name_text'], 'Bisoprolol');
    expect(item['start_date'], isNull);
    expect(find.byKey(const ValueKey('my-template-n')), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: _looks);

  testWidgets('My templates: a refused save shows the server’s reason', (
    tester,
  ) async {
    final api = _Templates()
      ..refuse = const PatientApiException(
        PatientApiFailure.invalid,
        message: 'The given data was invalid.',
        errors: {
          'items.0.drug_id': ['This medicine is not in the directory.'],
        },
      );
    await _pump(
      tester,
      MyTemplatesPage(api: api, medicationsApi: _Meds()),
      scroll: false,
    );
    await tester.tap(find.byKey(const ValueKey('my-template-remove-m1-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
    await tester.pumpAndSettle();
    expect(find.text('This medicine is not in the directory.'), findsOneWidget);
  });

  testWidgets('My templates: delete waits for Undo', (tester) async {
    final api = _Templates();
    await _pump(
      tester,
      MyTemplatesPage(
        api: api,
        medicationsApi: _Meds(),
        undoFor: const Duration(seconds: 2),
      ),
      scroll: false,
    );
    await tester.tap(find.byKey(const ValueKey('my-template-delete-m1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('my-template-m1')), findsNothing);
    expect(find.byKey(const ValueKey('template-deleted')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('template-undo')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('my-template-m1')), findsOneWidget);
    expect(api.calls, isNot(contains('delete m1')));

    await tester.tap(find.byKey(const ValueKey('my-template-delete-m2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(api.calls, contains('delete m2'));
    expect(find.byKey(const ValueKey('my-template-m2')), findsNothing);
  });

  testWidgets('My templates: empty text', (tester) async {
    await _pump(
      tester,
      MyTemplatesPage(
        api: _Templates(list: [_tpl('s1', shared: true)]),
        medicationsApi: _Meds(),
      ),
      scroll: false,
    );
    expect(find.byKey(const ValueKey('my-templates-empty')), findsOneWidget);
  });

  testWidgets('profile entry shows after the list loads, hidden on error', (
    tester,
  ) async {
    await _pump(
      tester,
      ProfileTemplatesCard(
        api: _Templates(fail: true),
        medicationsApi: _Meds(),
      ),
    );
    expect(find.byKey(const ValueKey('profile-templates-card')), findsNothing);

    await _pump(
      tester,
      ProfileTemplatesCard(
        key: UniqueKey(),
        api: _Templates(),
        medicationsApi: _Meds(),
      ),
    );
    expect(
      find.byKey(const ValueKey('profile-templates-card')),
      findsOneWidget,
    );
    expect(find.text('2 templates'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('profile-templates')));
    await tester.pumpAndSettle();
    expect(find.byType(MyTemplatesPage), findsOneWidget);
  });
}
