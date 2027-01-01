import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_completeness/domain/completeness.dart';
import 'package:egy_akin/features/v4_medications/data/medications_api.dart';
import 'package:egy_akin/features/v4_medications/domain/medication_models.dart';
import 'package:egy_akin/features/v4_medications/presentation/drug_card_sheet.dart';
import 'package:egy_akin/features/v4_medications/presentation/drug_picker_cubit.dart';
import 'package:egy_akin/features/v4_medications/presentation/drug_picker_sheet.dart';
import 'package:egy_akin/features/v4_medications/presentation/medications_cubit.dart';
import 'package:egy_akin/features/v4_medications/presentation/medications_tab.dart';
import 'package:egy_akin/features/v4_medications/presentation/medicine_editor_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _med(
  String id, {
  String setting = 'current',
  String name = 'Amlodipine',
  String? end,
  bool ongoing = true,
}) => {
  'id': id,
  'setting': setting,
  'name_text': name,
  'strength': '5 mg',
  'dose': '1',
  'dose_unit': 'tab',
  'frequency': 'od',
  'route': 'oral',
  'start_date': '2026-01-02',
  'end_date': ?end,
  'ongoing': ongoing,
  'entered_by': {'name': 'Dr A'},
};

final _searchBody = {
  'value': true,
  'data': [
    {
      'id': 7,
      'name': 'Amlodipine',
      'name_ar': 'أملوديبين',
      'drug_class': 'CCB',
      'ingredients': [
        {'id': 1, 'name': 'Amlodipine'},
      ],
      'products_count': 2,
      'products': [
        {
          'id': 70,
          'generic_id': 7,
          'trade_name_en': 'Norvasc',
          'strength': '5 mg',
          'form': 'tablet',
          'route': 'oral',
          'status': 'approved',
          'is_mine': false,
        },
        {
          'id': 71,
          'generic_id': 7,
          'trade_name_en': 'Myvasc',
          'strength': '10 mg',
          'status': 'pending',
          'is_mine': true,
        },
      ],
    },
  ],
  'unlinked_products': [
    {
      'id': 90,
      'trade_name_en': 'Own drug',
      'status': 'pending',
      'is_mine': true,
    },
  ],
  'meta': {'current_page': 1, 'last_page': 3, 'per_page': 20, 'total': 41},
};

final _cardBody = {
  'value': true,
  'data': {
    'id': 7,
    'name': 'Amlodipine',
    'products_count': 1,
    'products': [],
    'forms': ['tablet'],
    'strengths': ['5 mg', '10 mg'],
    'routes': ['oral'],
    'renal_reference': {
      'text_en': 'No dose change needed.',
      'text_ar': 'لا حاجة لتعديل الجرعة.',
      'url': 'https://example.org/ref',
    },
    'patient': {
      'id': 3,
      'egfr': {
        'value': 38.2,
        'unit': 'mL/min/1.73m²',
        'method': 'CKD-EPI 2021',
        'creatinine': 1.9,
        'creatinine_date': '2026-12-01',
      },
      'crcl_cg': null,
    },
  },
  'meta': {
    'visible_fields': ['trade_name_en', 'strength'],
  },
};

class _Api implements MedicationsApi {
  _Api({
    this.fail = false,
    this.canRemove = false,
    this.dischargeClosed = false,
  });

  final bool canRemove;
  final bool dischargeClosed;
  final List<RemovedMedicine> removed = [];

  bool fail;
  final List<Medication> store = [
    Medication.fromJson(_med('1'))!,
    Medication.fromJson(
      _med(
        '2',
        setting: 'icu',
        name: 'Heparin',
        end: '2026-02-01',
        ongoing: false,
      ),
    )!,
  ];
  final calls = <String>[];
  Map<String, dynamic>? lastUpdate;
  MedicationDraft? lastAdd;

  @override
  Future<MedicationList> medications(String patientId) async {
    calls.add('list $patientId');
    if (fail) throw Exception('x');
    return MedicationList(
      List.of(store),
      removed: List.of(removed),
      canRemove: canRemove,
      dischargeClosed: dischargeClosed,
      alerts: listAlerts,
    );
  }

  @override
  Future<CopiedMedicines> copy(
    String patientId,
    List<String> ids,
    MedicationSetting setting,
  ) async {
    calls.add('copy ${ids.join(',')} ${setting.value}');
    return CopiedMedicines(
      added: [
        Medication.fromJson(
          _med('20', setting: setting.value, name: 'Copied'),
        )!,
      ],
      skipped: const ['Heparin'],
    );
  }

  /// What the rules say about the medicines of the list.
  List<ReviewWarning> listAlerts = const [];

  /// What the rules say about the medicine being saved.
  List<ReviewWarning> alerts = const [];

  @override
  Future<List<ReviewWarning>> check(
    String patientId,
    MedicationDraft draft, {
    String? medicationId,
  }) async {
    calls.add('check ${draft.name} $medicationId');
    return alerts;
  }

  @override
  Future<Medication?> add(String patientId, MedicationDraft draft) async {
    lastAdd = draft;
    final m = Medication.fromJson({
      ..._med('9', setting: draft.setting.value, name: draft.name),
    });
    store.add(m!);
    return m;
  }

  @override
  Future<Medication?> update(
    String patientId,
    String medicationId,
    Map<String, dynamic> body,
  ) async {
    lastUpdate = body;
    return Medication.fromJson(
      _med(medicationId, end: body['end_date'] as String?, ongoing: false),
    );
  }

  @override
  Future<void> delete(String patientId, String medicationId) async {
    calls.add('delete $medicationId');
    final gone = store.firstWhere((m) => m.id == medicationId);
    store.remove(gone);
    removed.add(
      RemovedMedicine(
        name: gone.name,
        strength: gone.strength,
        setting: gone.setting,
        by: 'Dr Busy',
        at: DateTime(2026, 12, 24),
      ),
    );
  }

  @override
  Future<MedicationOptions> options() async => MedicationOptions.fromResponse({
    'data': {
      'route': [
        {'value': 'oral', 'label': 'Oral', 'label_ar': 'بالفم'},
      ],
      'frequency': [
        {'value': 'od', 'label': 'Once daily'},
      ],
      'stop_reason': [
        {'value': 'side_effect', 'label': 'Side effect'},
      ],
    },
  });

  @override
  Future<DrugSearchResult> searchDrugs(String search, {int page = 1}) async {
    calls.add('search $search');
    if (fail) throw Exception('x');
    if (search == 'zzz') return const DrugSearchResult();
    if (search == 'amlodpine') {
      return DrugSearchResult.fromResponse({
        ..._searchBody,
        'meta': {
          'current_page': 1,
          'last_page': 1,
          'corrected_search': 'amlodipine',
        },
      });
    }
    return DrugSearchResult.fromResponse(_searchBody);
  }

  @override
  Future<DrugCardData> drugCard(String genericId, {String? patientId}) async =>
      DrugCardData.fromResponse(_cardBody);

  @override
  Future<DrugProduct?> addDrug(Map<String, dynamic> body) async {
    calls.add('addDrug ${body['trade_name_en']}');
    return DrugProduct(
      id: '99',
      tradeNameEn: body['trade_name_en'] as String,
      pending: true,
      isMine: true,
    );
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

Future<void> _pump(WidgetTester tester, Widget child, {_Look? look}) async {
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
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('a medicine stopped on an unknown day is over, and stays without a '
      'date', () {
    final m = Medication.fromJson({
      ..._med('4', ongoing: false),
      'stopped_undated': true,
    })!;
    expect(m.isActive, isFalse);
    final json = MedicationDraft.of(m).toJson();
    expect(json['end_date'], isNull);
    expect(json['stopped_undated'], isTrue);
  });

  test('a session frequency is offered only in its registry', () {
    const options = MedicationOptions({
      'frequencies': [
        MedicationOption(value: 'daily', label: 'Daily'),
        MedicationOption(value: 'each_hd', label: 'Each HD', registry: 'hd'),
      ],
    });
    List<String> of(Set<String> r, {String? chosen}) => [
      for (final o in options.frequenciesFor(r, chosen: chosen)) o.value,
    ];
    expect(of({'aki'}), ['daily']);
    expect(of({'hd'}), ['daily', 'each_hd']);
    expect(of({}, chosen: 'each_hd'), ['daily', 'each_hd']);
  });

  group('models', () {
    test('medication list and draft', () {
      final list = Medication.listFromResponse({
        'data': [
          _med('1'),
          {'id': 2, 'setting': 'bogus', 'name_text': 'x'},
          _med('3', name: 'Heparin', setting: 'in_hospital'),
        ],
      });
      expect(list.map((m) => m.id), ['1', '3']);
      expect(list.first.title, 'Amlodipine 5 mg');
      expect(list.first.enteredBy, 'Dr A');
      expect(list.first.isActive, isTrue);
      final json = MedicationDraft.of(list.last).toJson();
      expect(json['setting'], 'in_hospital');
      expect(json['name_text'], 'Heparin');
    });

    test('stopped medication is not active', () {
      final m = Medication.fromJson(
        _med('1', end: '2020-01-01', ongoing: false),
      )!;
      expect(m.isActive, isFalse);
    });

    test('stopped today is stopped; an end still to come is not', () {
      String day(DateTime d) => d.toIso8601String().substring(0, 10);
      Medication ending(DateTime d) =>
          Medication.fromJson(_med('1', end: day(d), ongoing: false))!;
      final now = DateTime.now();
      expect(ending(DateTime(now.year, now.month, now.day)).isActive, isFalse);
      expect(
        ending(DateTime(now.year, now.month, now.day + 1)).isActive,
        isTrue,
      );
    });

    test('the strength is not said twice', () {
      expect(
        medicineTitle('CIDOPHAGE 1000MG 20 F.C. TABS', '1000 mg'),
        'CIDOPHAGE 1000MG 20 F.C. TABS',
      );
      expect(medicineTitle('Amlodipine', '5 mg'), 'Amlodipine 5 mg');
      expect(medicineTitle('Drug 15 mg', '5 mg'), 'Drug 15 mg 5 mg');
      expect(medicineTitle('Drug 0.5 mg', '5 mg'), 'Drug 0.5 mg 5 mg');
      expect(medicineTitle('Drug', null), 'Drug');
    });

    test('what a dose looks like', () {
      for (final ok in ['5', '1/2', '5-10', ' 2.5', '٥', '½', '1 tab']) {
        expect(isDoseText(ok), isTrue, reason: ok);
      }
      for (final no in ['abc', '-5', 'half', '.']) {
        expect(isDoseText(no), isFalse, reason: no);
      }
    });

    test('options read a map or a flat list', () {
      final a = MedicationOptions.fromResponse({
        'data': {
          'route': [
            {'value': 'oral', 'label': 'Oral', 'label_ar': 'بالفم'},
          ],
        },
      });
      final b = MedicationOptions.fromResponse({
        'data': [
          {'type': 'route', 'value': 'oral', 'label': 'Oral'},
          {'type': 'stop_reason', 'value': 'cost', 'label': 'Cost'},
        ],
      });
      expect(a.routes.single.value, 'oral');
      expect(a.label('routes', 'oral', 'ar'), 'بالفم');
      expect(a.label('routes', 'iv', 'en'), 'iv');
      expect(
        a.label('stop_reasons', 'course_completed', 'en'),
        'Course completed',
      );
      expect(b.routes, hasLength(1));
      expect(b.stopReasons.single.label, 'Cost');
    });

    test('drug search result', () {
      final r = DrugSearchResult.fromResponse(_searchBody);
      expect(r.generics.single.name, 'Amlodipine');
      expect(r.generics.single.ingredients, ['Amlodipine']);
      expect(r.generics.single.products, hasLength(2));
      expect(r.generics.single.products.last.pending, isTrue);
      expect(r.generics.single.products.last.isMine, isTrue);
      // A hidden field is absent, not null.
      expect(r.generics.single.products.last.form, isNull);
      expect(r.unlinked.single.id, '90');
      expect(r.hasMore, isTrue);
    });

    test('drug card', () {
      final d = DrugCardData.fromResponse(_cardBody);
      expect(d.hasReference, isTrue);
      expect(d.referenceFor('ar'), 'لا حاجة لتعديل الجرعة.');
      expect(d.egfr!.value, 38.2);
      expect(d.egfr!.creatinine, 1.9);
      expect(d.crcl, isNull);
      expect(d.shows('strength'), isTrue);
      expect(d.shows('manufacturer'), isFalse);
      expect(d.strengths, ['5 mg', '10 mg']);
      expect(
        () => DrugCardData.fromResponse({'data': null}),
        throwsFormatException,
      );
    });
  });

  group('cubits', () {
    test('medications: load, filter, add, stop, delete', () async {
      final api = _Api();
      final events = <String>[];
      final cubit = MedicationsCubit(
        api,
        '5',
        track: (e, p) => events.add('$e $p'),
      );
      await cubit.load();
      expect(cubit.state.items, hasLength(2));
      expect(cubit.state.options.routes, hasLength(1));
      expect(cubit.state.activeCount, 1);

      cubit.setFilter(MedicationsFilter.stopped);
      expect(cubit.state.inSetting(MedicationSetting.current), isEmpty);
      expect(cubit.state.inSetting(MedicationSetting.icu), hasLength(1));

      await cubit.add(
        const MedicationDraft(setting: MedicationSetting.icu, name: 'Insulin'),
      );
      expect(cubit.state.items.last.name, 'Insulin');
      expect(events.last, contains('medication_added'));

      await cubit.stop('1', DateTime(2026, 3, 4), 'side_effect');
      expect(api.lastUpdate, {
        'end_date': '2026-03-04',
        'stop_reason': 'side_effect',
        'ongoing': false,
      });
      expect(events.last, contains('medication_stopped'));

      await cubit.delete('2');
      expect(cubit.state.items.map((m) => m.id), isNot(contains('2')));
      await cubit.close();
    });

    test('medications: load failure', () async {
      final cubit = MedicationsCubit(_Api(fail: true), '5');
      await cubit.load();
      expect(cubit.state.failed, isTrue);
      await cubit.close();
    });

    test('drug picker: debounced, 2 letters at least', () async {
      final api = _Api();
      final cubit = DrugPickerCubit(api, debounce: Duration.zero);
      cubit.setQuery('a');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(api.calls, isEmpty);
      cubit.setQuery('am');
      cubit.setQuery('aml');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(api.calls, ['search aml']);
      expect(cubit.state.status, DrugSearchStatus.done);
      expect(cubit.state.result.generics, hasLength(1));
      final p = await cubit.addDrug(name: ' New ', strength: '');
      expect(p!.pending, isTrue);
      expect(api.calls.last, 'addDrug New');
      await cubit.close();
    });
  });

  group('widgets', () {
    testWidgets('medications tab', (tester) async {
      final api = _Api();
      final cubit = MedicationsCubit(api, '5')..load();
      final wide = _looks.currentValue!.width >= 900;
      await _pump(
        tester,
        BlocProvider.value(
          value: cubit,
          child: MedicationsTab(api: api, patientId: '5', wide: wide),
        ),
      );
      for (final s in MedicationSetting.values) {
        expect(find.byKey(ValueKey('meds-setting-${s.value}')), findsOneWidget);
      }
      expect(find.byKey(const ValueKey('med-row-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('med-row-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('meds-add')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('meds-filter-active')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('med-row-2')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('med-stop-1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('stop-sheet')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('stop-reason-side_effect')));
      await tester.tap(find.byKey(const ValueKey('stop-save')));
      await tester.pumpAndSettle();
      expect(api.lastUpdate!['stop_reason'], 'side_effect');
      expect(find.byKey(const ValueKey('stop-sheet')), findsNothing);
      await cubit.close();
    }, variant: _looks);

    Future<void> pickDrug(WidgetTester tester, String key) async {
      await tester.tap(find.byKey(const ValueKey('med-drug')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('drug-search')),
          matching: find.byType(EditableText),
        ),
        'aml',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
    }

    Future<MedicationsCubit> pumpTab(
      WidgetTester tester,
      _Api api, {
      bool wide = false,
      bool canEdit = true,
    }) async {
      final cubit = MedicationsCubit(api, '5')..load();
      await _pump(
        tester,
        BlocProvider.value(
          value: cubit,
          child: MedicationsTab(
            api: api,
            patientId: '5',
            wide: wide,
            canEdit: canEdit,
          ),
        ),
        look: _Look(wide ? 1280 : 390),
      );
      return cubit;
    }

    Future<void> pick(WidgetTester tester, String id, String item) async {
      final menu = find.byKey(ValueKey('med-menu-$id'));
      await tester.ensureVisible(menu);
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('$item-$id')));
      await tester.pumpAndSettle();
    }

    for (final wide in [false, true]) {
      final on = wide ? 'computer' : 'phone';

      testWidgets('$on: a medicine added by mistake is removed after a '
          'question and leaves a trace', (tester) async {
        final api = _Api(canRemove: true);
        final cubit = await pumpTab(tester, api, wide: wide);
        await pick(tester, '1', 'med-remove');
        expect(find.byKey(const ValueKey('nl-question')), findsOneWidget);
        expect(find.text('Remove Amlodipine 5 mg?'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('nl-question-no')));
        await tester.pumpAndSettle();
        expect(api.calls, isNot(contains('delete 1')));

        await pick(tester, '1', 'med-remove');
        await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
        await tester.pumpAndSettle();
        expect(api.calls, contains('delete 1'));
        expect(find.byKey(const ValueKey('med-row-1')), findsNothing);
        expect(find.byKey(const ValueKey('meds-removed')), findsOneWidget);
        expect(find.textContaining('Dr Busy'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await cubit.close();
      });

      testWidgets('$on: the discharge list of a submitted case is closed, the '
          'others are not', (tester) async {
        final api = _Api(canRemove: true, dischargeClosed: true);
        api.store.add(
          Medication.fromJson({
            ..._med('3', setting: 'discharge', name: 'Ramipril'),
            'locked': true,
          })!,
        );
        final cubit = await pumpTab(tester, api, wide: wide);
        for (final key in [
          'meds-add-discharge',
          'med-menu-3',
          'med-stop-3',
          'meds-copy-all',
          'meds-apply-template',
        ]) {
          expect(find.byKey(ValueKey(key)), findsNothing, reason: key);
        }
        expect(find.textContaining('Ramipril'), findsOneWidget);
        expect(find.byKey(const ValueKey('meds-add-current')), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('med-menu-1')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('med-edit-1')), findsOneWidget);
        expect(find.byKey(const ValueKey('med-to-discharge-1')), findsNothing);
        await tester.tap(find.byKey(const ValueKey('med-edit-1')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('med-setting-current')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('med-setting-discharge')),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
        await cubit.close();
      });

      testWidgets('$on: only the doctor of the case is offered Remove', (
        tester,
      ) async {
        final cubit = await pumpTab(tester, _Api(), wide: wide);
        await tester.tap(find.byKey(const ValueKey('med-menu-1')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('med-edit-1')), findsOneWidget);
        expect(find.byKey(const ValueKey('med-remove-1')), findsNothing);
        await cubit.close();
      });

      testWidgets('$on: a home medicine goes on in hospital and home', (
        tester,
      ) async {
        final api = _Api();
        final cubit = await pumpTab(tester, api, wide: wide);
        await pick(tester, '1', 'med-to-hospital');
        expect(api.calls, contains('copy 1 in_hospital'));
        expect(find.byKey(const ValueKey('med-row-20')), findsOneWidget);
        expect(
          find.textContaining('Added to In hospital: Copied 5 mg'),
          findsOneWidget,
        );
        expect(find.textContaining('Already there: Heparin'), findsOneWidget);
        // A stopped one is not carried on.
        await tester.tap(find.byKey(const ValueKey('med-menu-2')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('med-to-hospital-2')), findsNothing);
        expect(find.byKey(const ValueKey('med-to-discharge-2')), findsNothing);
        await cubit.close();
      });

      testWidgets('$on: an alert stands above the list and marks its '
          'medicine', (tester) async {
        final api = _Api()
          ..listAlerts = const [
            ReviewWarning(
              message: 'Amlodipine: check the ankles.',
              ruleKey: 'r1',
              severity: 'warning',
              medicineIds: [1],
            ),
          ];
        final cubit = await pumpTab(tester, api, wide: wide);
        expect(find.byKey(const ValueKey('meds-alert-r1')), findsOneWidget);
        expect(find.byKey(const ValueKey('med-mark-2')), findsNothing);
        final mark = find.byKey(const ValueKey('med-mark-1'));
        await tester.ensureVisible(mark);
        await tester.tap(mark);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('med-alerts-sheet')), findsOneWidget);
        expect(tester.takeException(), isNull);
        await cubit.close();
      });

      testWidgets('$on: Discharge takes all home medicines at once', (
        tester,
      ) async {
        final api = _Api();
        final cubit = await pumpTab(tester, api, wide: wide);
        final all = find.byKey(const ValueKey('meds-copy-all'));
        await tester.ensureVisible(all);
        await tester.tap(all);
        await tester.pumpAndSettle();
        expect(api.calls, contains('copy 1 discharge'));
        await cubit.close();
      });

      testWidgets('$on: a stopped one stands apart with its day and reason', (
        tester,
      ) async {
        final api = _Api()
          ..store.add(
            Medication.fromJson({
              ..._med('3', name: 'Ramipril', end: '2026-01-24', ongoing: false),
              'stop_reason': 'side_effect',
            })!,
          );
        final cubit = await pumpTab(tester, api, wide: wide);
        expect(find.text('Stopped (2)'), findsOneWidget, reason: 'the filter');
        expect(
          find.byKey(const ValueKey('meds-stopped-current')),
          findsOneWidget,
        );
        expect(
          find.textContaining(
            wide
                ? '24 Jan 2026 · Side effect'
                : 'Stopped 24 Jan 2026 · Side effect',
          ),
          findsOneWidget,
        );
        expect(
          tester.getTopLeft(find.byKey(const ValueKey('med-row-1'))).dy,
          lessThan(
            tester.getTopLeft(find.byKey(const ValueKey('med-row-3'))).dy,
          ),
        );
        await cubit.close();
      });
    }

    testWidgets('computer: empty columns go, a pencil edits', (tester) async {
      final api = _Api();
      final cubit = await pumpTab(tester, api, wide: true);
      expect(find.text('Dose'), findsWidgets);
      expect(find.text('Indication'), findsNothing);
      expect(find.text('Adherence'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('med-pencil-1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('medicine-editor')), findsOneWidget);
      expect(find.byKey(const ValueKey('med-remove')), findsNothing);
      await cubit.close();
    });

    testWidgets('the edit form removes it too', (tester) async {
      final api = _Api(canRemove: true);
      final cubit = await pumpTab(tester, api);
      await tester.tap(find.byKey(const ValueKey('med-row-1')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('med-remove')));
      await tester.tap(find.byKey(const ValueKey('med-remove')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
      await tester.pumpAndSettle();
      expect(api.calls, contains('delete 1'));
      expect(find.byKey(const ValueKey('medicine-editor')), findsNothing);
      await cubit.close();
    });

    group('editor asks', () {
      Future<List<MedicationDraft>> open(
        WidgetTester tester, {
        Map<String, dynamic>? row,
        MedicationSetting setting = MedicationSetting.current,
        bool listed = false,
        bool isNew = false,
        List<({String id, String name})> episodes = const [],
      }) async {
        final saved = <MedicationDraft>[];
        await _pump(
          tester,
          MedicineEditor(
            api: _Api(),
            options: MedicationOptions.empty,
            setting: setting,
            initial: isNew ? null : Medication.fromJson(row ?? _med('1')),
            episodes: episodes,
            save: (d) async {
              if (listed && !d.addAnyway) {
                throw const PatientApiException(
                  PatientApiFailure.duplicate,
                  message: 'Already in the list: Amlodipine.',
                  code: medicineAlreadyListed,
                );
              }
              saved.add(d);
            },
          ),
          look: const _Look(390),
        );
        return saved;
      }

      Future<void> press(WidgetTester tester, String key) async {
        await tester.ensureVisible(find.byKey(ValueKey(key)));
        await tester.tap(find.byKey(ValueKey(key)));
        await tester.pumpAndSettle();
      }

      Future<void> dose(WidgetTester tester, String text) => tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('med-dose')),
          matching: find.byType(EditableText),
        ),
        text,
      );

      testWidgets('words are no dose', (tester) async {
        final saved = await open(tester);
        await dose(tester, 'abc');
        await press(tester, 'med-save');
        expect(find.byKey(const ValueKey('med-dose-error')), findsOneWidget);
        expect(saved, isEmpty);
        await dose(tester, '5-10');
        await press(tester, 'med-save');
        expect(saved.single.dose, '5-10');
      });

      testWidgets('without a dose: go back, or save', (tester) async {
        final saved = await open(tester);
        await dose(tester, '');
        await press(tester, 'med-save');
        expect(find.byKey(const ValueKey('med-ask-dose')), findsOneWidget);
        await press(tester, 'med-ask-cancel');
        expect(saved, isEmpty);
        await press(tester, 'med-save');
        await press(tester, 'med-ask-confirm');
        expect(saved.single.dose, isNull);
      });

      testWidgets('an old row without a dose is not asked about it', (
        tester,
      ) async {
        final saved = await open(tester, row: {..._med('1'), 'dose': null});
        await press(tester, 'med-save');
        expect(saved, hasLength(1));
      });

      const aki = (id: '7', name: 'AKI');
      const ckd = (id: '9', name: 'CKD');

      testWidgets('a new hospital medicine belongs to the open admission', (
        tester,
      ) async {
        final saved = await open(
          tester,
          isNew: true,
          setting: MedicationSetting.inHospital,
          episodes: const [aki],
        );
        expect(find.byKey(const ValueKey('med-episode-7')), findsNothing);
        await pickDrug(tester, 'drug-product-70');
        await press(tester, 'med-save');
        await press(tester, 'med-ask-confirm');
        expect(saved.single.episodeId, '7');
      });

      testWidgets('with two open it asks which; a home one has none', (
        tester,
      ) async {
        final saved = await open(
          tester,
          isNew: true,
          setting: MedicationSetting.discharge,
          episodes: const [aki, ckd],
        );
        await pickDrug(tester, 'drug-product-70');
        await press(tester, 'med-save');
        expect(find.byKey(const ValueKey('med-ask-dose')), findsNothing);
        expect(saved, isEmpty);
        await press(tester, 'med-setting-current');
        expect(find.byKey(const ValueKey('med-episode-9')), findsNothing);
        await press(tester, 'med-setting-discharge');
        await press(tester, 'med-episode-9');
        await press(tester, 'med-save');
        await press(tester, 'med-ask-confirm');
        expect(saved.single.episodeId, '9');
      });

      testWidgets('it can not end before it starts', (tester) async {
        await open(
          tester,
          row: _med('1', end: '2026-02-01', ongoing: false),
        );
        await press(tester, 'med-end');
        final now = DateTime.now();
        final dialog = tester.widget<DatePickerDialog>(
          find.byType(DatePickerDialog),
        );
        expect(dialog.firstDate, DateTime(2026, 1, 2));
        expect(dialog.lastDate, DateTime(now.year, now.month, now.day));
      });

      testWidgets('already in the list: only by "Add anyway"', (tester) async {
        final saved = await open(tester, listed: true);
        await press(tester, 'med-save');
        expect(find.text('Already in the list: Amlodipine.'), findsOneWidget);
        expect(saved, isEmpty);
        await press(tester, 'med-ask-confirm');
        expect(saved.single.addAnyway, isTrue);
      });
    });

    for (final setting in [
      MedicationSetting.current,
      MedicationSetting.inHospital,
    ]) {
      final home = setting == MedicationSetting.current;
      testWidgets('${setting.value}: start date and adherence', (tester) async {
        MedicationDraft? saved;
        await _pump(
          tester,
          MedicineEditor(
            api: _Api(),
            options: MedicationOptions.empty,
            setting: setting,
            save: (d) async => saved = d,
          ),
          look: const _Look(390),
        );
        expect(find.text('Adherence'), home ? findsOneWidget : findsNothing);
        await pickDrug(tester, 'drug-product-70');
        for (final key in ['med-save', 'med-ask-confirm']) {
          await tester.ensureVisible(find.byKey(ValueKey(key)));
          await tester.tap(find.byKey(ValueKey(key)));
          await tester.pumpAndSettle();
        }
        expect(saved!.startDate, home ? isNull : isNotNull);
        expect(saved!.ongoing, isTrue);
      });
    }

    testWidgets('a start date nobody knows can be cleared', (tester) async {
      MedicationDraft? saved;
      await _pump(
        tester,
        MedicineEditor(
          api: _Api(),
          options: MedicationOptions.empty,
          setting: MedicationSetting.current,
          initial: Medication.fromJson(_med('1')),
          save: (d) async => saved = d,
        ),
        look: const _Look(390),
      );
      for (final key in ['med-start-clear', 'med-save']) {
        await tester.ensureVisible(find.byKey(ValueKey(key)));
        await tester.tap(find.byKey(ValueKey(key)));
        await tester.pumpAndSettle();
      }
      expect(saved!.startDate, isNull);
      expect(saved!.toJson()['start_date'], isNull);
    });

    testWidgets('one indication field: the name of the code, or own words', (
      tester,
    ) async {
      MedicationDraft? saved;
      await _pump(
        tester,
        MedicineEditor(
          api: _Api(),
          options: MedicationOptions.empty,
          setting: MedicationSetting.current,
          initial: Medication.fromJson({
            ..._med('1'),
            'indication_icd10': 'E11',
            'indication_label': 'Type 2 diabetes mellitus',
          }),
          save: (d) async => saved = d,
        ),
        look: const _Look(390),
      );
      expect(find.textContaining('Type 2 diabetes mellitus'), findsOneWidget);
      expect(find.text('E11'), findsNothing);
      await tester.ensureVisible(find.byKey(const ValueKey('med-save')));
      await tester.tap(find.byKey(const ValueKey('med-save')));
      await tester.pumpAndSettle();
      expect(saved!.indicationCode, 'E11');
    });

    testWidgets('read-only tab hides the add buttons', (tester) async {
      final api = _Api();
      final cubit = MedicationsCubit(api, '5')..load();
      await _pump(
        tester,
        BlocProvider.value(
          value: cubit,
          child: MedicationsTab(api: api, patientId: '5', canEdit: false),
        ),
        look: const _Look(390),
      );
      expect(find.byKey(const ValueKey('meds-add')), findsNothing);
      expect(find.byKey(const ValueKey('med-stop-1')), findsNothing);
      await cubit.close();
    });

    testWidgets('pulling down at the top of the editor closes its sheet', (
      tester,
    ) async {
      await _pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            key: const ValueKey('open'),
            onPressed: () => showMedicineEditor(
              context,
              api: _Api(),
              options: MedicationOptions.empty,
              setting: MedicationSetting.inHospital,
              save: (_) async {},
            ),
            child: const Text('open'),
          ),
        ),
        look: const _Look(390),
      );
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      final editor = find.byKey(const ValueKey('medicine-editor'));
      Future<void> open() async {
        await tester.tap(find.byKey(const ValueKey('open')));
        await tester.pumpAndSettle();
      }

      await open();
      // Scrolling the list and coming back leaves the sheet open.
      await tester.drag(editor, const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.timedDrag(
        editor,
        const Offset(0, 200),
        const Duration(milliseconds: 600),
      );
      await tester.pumpAndSettle();
      expect(editor, findsOneWidget);
      tester
          .state<ScrollableState>(
            find
                .descendant(of: editor, matching: find.byType(Scrollable))
                .first,
          )
          .position
          .jumpTo(0);
      await tester.pumpAndSettle();

      // A short pull lets the sheet back up.
      final top = tester.getTopLeft(editor).dy;
      await tester.timedDrag(
        editor,
        const Offset(0, 60),
        const Duration(milliseconds: 600),
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(editor).dy, top);

      await tester.timedDrag(
        editor,
        const Offset(0, 220),
        const Duration(milliseconds: 600),
      );
      await tester.pumpAndSettle();
      expect(editor, findsNothing);

      // With something typed, the same pull asks first.
      await open();
      final dose = find.descendant(
        of: find.byKey(const ValueKey('med-dose')),
        matching: find.byType(EditableText),
      );
      await tester.ensureVisible(dose);
      await tester.enterText(dose, '2');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      tester
          .state<ScrollableState>(
            find
                .descendant(of: editor, matching: find.byType(Scrollable))
                .first,
          )
          .position
          .jumpTo(0);
      await tester.pumpAndSettle();
      await tester.fling(editor, const Offset(0, 150), 1200);
      await tester.pumpAndSettle();
      expect(find.text('This medicine is not saved yet.'), findsOneWidget);
      expect(editor, findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('editor picks a drug and saves', (tester) async {
      final api = _Api();
      MedicationDraft? saved;
      await _pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            key: const ValueKey('open'),
            onPressed: () => showMedicineEditor(
              context,
              api: api,
              options: MedicationOptions.empty,
              setting: MedicationSetting.inHospital,
              patientId: '5',
              egfr: 38,
              save: (d) async => saved = d,
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('open')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('medicine-editor')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('med-drug')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('drug-search')),
          matching: find.byType(EditableText),
        ),
        'aml',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('drug-generic-7')), findsOneWidget);
      expect(find.text('Pending review'), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('drug-product-70')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const ValueKey('med-save')));
      await tester.tap(find.byKey(const ValueKey('med-save')));
      await tester.pumpAndSettle();
      expect(saved, isNull, reason: 'asked: no dose yet');
      await tester.tap(find.byKey(const ValueKey('med-ask-confirm')));
      await tester.pumpAndSettle();
      expect(saved, isNotNull);
      expect(saved!.setting, MedicationSetting.inHospital);
      expect(saved!.drugId, '70');
      expect(saved!.strength, '5 mg');
      expect(find.byKey(const ValueKey('medicine-editor')), findsNothing);
    }, variant: _looks);

    testWidgets('an alert about the picked medicine shows at once, and is '
        'asked before the save', (tester) async {
      final api = _Api()
        ..alerts = const [
          ReviewWarning(
            message: 'Two medicines of this list raise potassium.',
            title: 'Amlodipine with potassium 6.6',
            ruleKey: 'k_drugs',
            severity: 'critical',
            medicineIds: [0],
          ),
        ];
      MedicationDraft? saved;
      await _pump(
        tester,
        MedicineEditor(
          api: api,
          options: MedicationOptions.empty,
          setting: MedicationSetting.inHospital,
          patientId: '5',
          save: (d) async => saved = d,
        ),
      );
      await pickDrug(tester, 'drug-product-70');
      expect(find.byKey(const ValueKey('med-alert-k_drugs')), findsOneWidget);
      expect(api.calls.where((c) => c.startsWith('check')), isNotEmpty);

      Future<void> press(String key) async {
        final it = find.byKey(ValueKey(key));
        await tester.ensureVisible(it);
        await tester.tap(it);
        await tester.pumpAndSettle();
      }

      await press('med-save');
      await press('med-ask-confirm');
      expect(saved, isNull, reason: 'no dose first, then the alert');
      expect(find.byKey(const ValueKey('med-ask-warned')), findsOneWidget);
      expect(find.text('Save anyway'), findsOneWidget);
      await press('med-ask-confirm');
      expect(saved, isNotNull);
    }, variant: _looks);

    testWidgets('changing the dose of a listed medicine asks nothing', (
      tester,
    ) async {
      final api = _Api()
        ..alerts = const [
          ReviewWarning(message: 'Watch it.', ruleKey: 'x', severity: 'warning'),
        ];
      MedicationDraft? saved;
      await _pump(
        tester,
        MedicineEditor(
          api: api,
          options: MedicationOptions.empty,
          setting: MedicationSetting.current,
          patientId: '5',
          initial: Medication.fromJson(_med('1')),
          save: (d) async => saved = d,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('med-alert-x')), findsOneWidget);
      final save = find.byKey(const ValueKey('med-save'));
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('med-ask-warned')), findsNothing);
      expect(saved, isNotNull);
    });

    Future<MedicationDraft?> editOld(
      WidgetTester tester, {
      required MedicationOptions options,
      required Map<String, dynamic> row,
      required Future<void> Function() act,
    }) async {
      MedicationDraft? saved;
      await _pump(
        tester,
        MedicineEditor(
          api: _Api(),
          options: options,
          setting: MedicationSetting.current,
          initial: Medication.fromJson(row),
          save: (d) async => saved = d,
        ),
        look: const _Look(390),
      );
      await act();
      await tester.ensureVisible(find.byKey(const ValueKey('med-save')));
      await tester.tap(find.byKey(const ValueKey('med-save')));
      await tester.pumpAndSettle();
      return saved;
    }

    final old = {
      ..._med('1', name: 'Heparin'),
      'drug_id': 5,
      'generic_id': 2,
      'strength': '5000 IU',
      'form': 'vial',
      'route': 'iv',
      'patient_classification_id': 7,
    };

    testWidgets('another drug takes nothing from the old one', (tester) async {
      final saved = await editOld(
        tester,
        options: MedicationOptions.empty,
        row: old,
        act: () => pickDrug(tester, 'drug-product-71'),
      );
      expect(saved!.name, 'Myvasc');
      expect(saved.drugId, '71');
      expect(saved.genericId, '7');
      expect(saved.strength, '10 mg');
      expect(saved.form, isNull);
      expect(saved.route, isNull);
      expect(saved.episodeId, '7');
    });

    testWidgets('another strength is not saved under the old product', (
      tester,
    ) async {
      final saved = await editOld(
        tester,
        options: MedicationOptions.empty,
        row: old,
        act: () async {
          await pickDrug(tester, 'drug-product-70');
          await tester.tap(find.byKey(const ValueKey('med-strength-10 mg')));
          await tester.pumpAndSettle();
        },
      );
      expect(saved!.strength, '10 mg');
      expect(saved.name, 'Amlodipine');
      expect(saved.drugId, isNull);
      expect(saved.genericId, '7');
    });

    const lists = MedicationOptions({
      'forms': [
        MedicationOption(value: 'tab', label: 'Tablet'),
        MedicationOption(value: 'cap', label: 'Capsule'),
      ],
      'routes': [MedicationOption(value: 'iv', label: 'IV')],
    });

    testWidgets('the chosen drug’s own form and route are sent', (
      tester,
    ) async {
      final saved = await editOld(
        tester,
        options: lists,
        row: old,
        act: () async {
          await pickDrug(tester, 'drug-product-70');
          expect(find.byKey(const ValueKey('med-route-other')), findsOneWidget);
          expect(find.byKey(const ValueKey('med-form-other')), findsNothing);
        },
      );
      expect(saved!.form, 'tab', reason: '“tablet” is the Tablet option');
      expect(saved.route, 'oral', reason: 'the drug’s own value');
    });

    test('a value of neither the list, the row nor the drug is left out', () {
      String? allowed(String v, {String? own}) =>
          MedicationOptions.allowed(lists.routes, v, stored: 'im', own: own);
      expect(allowed('oral'), isNull);
      expect(allowed('oral', own: 'oral'), 'oral');
      expect(allowed('im'), 'im');
      expect(allowed('IV'), 'iv');
    });

    testWidgets('a refused form or route shows under its field', (
      tester,
    ) async {
      await _pump(
        tester,
        MedicineEditor(
          api: _Api(),
          options: lists,
          setting: MedicationSetting.current,
          initial: Medication.fromJson(old),
          save: (_) async => throw const PatientApiException(
            PatientApiFailure.invalid,
            message: 'The given data was invalid.',
            errors: {
              'form': ['Choose a form from the list.'],
            },
          ),
        ),
        look: const _Look(390),
      );
      await tester.ensureVisible(find.byKey(const ValueKey('med-save')));
      await tester.tap(find.byKey(const ValueKey('med-save')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('med-form-error')), findsOneWidget);
      expect(find.byKey(const ValueKey('med-route-error')), findsNothing);
    });

    testWidgets('an edit keeps the text stored on an old row', (tester) async {
      final saved = await editOld(
        tester,
        options: lists,
        row: old,
        act: () async => expect(
          find.byKey(const ValueKey('med-form-other')),
          findsOneWidget,
        ),
      );
      expect(saved!.form, 'vial');
      expect(saved.route, 'iv');
    });

    test('an edit does not touch the episode', () async {
      final api = _Api();
      final cubit = MedicationsCubit(api, '5');
      await cubit.load();
      await cubit.edit('1', MedicationDraft.of(cubit.state.items.first));
      expect(api.lastUpdate!.containsKey('patient_classification_id'), isFalse);
      await cubit.close();
    });

    testWidgets('editor: long lists are a picker, short ones stay pills', (
      tester,
    ) async {
      final api = _Api();
      MedicationDraft? saved;
      final options = MedicationOptions({
        'forms': [
          for (var i = 1; i <= 10; i++)
            MedicationOption(value: 'f$i', label: 'Form $i'),
        ],
        'routes': [
          const MedicationOption(value: 'oral', label: 'Oral'),
          const MedicationOption(value: 'iv', label: 'IV'),
        ],
      });
      await _pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            key: const ValueKey('open'),
            onPressed: () => showMedicineEditor(
              context,
              api: api,
              options: options,
              setting: MedicationSetting.inHospital,
              patientId: '5',
              egfr: 38,
              save: (d) async => saved = d,
            ),
            child: const Text('open'),
          ),
        ),
        look: const _Look(390),
      );
      await tester.tap(find.byKey(const ValueKey('open')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('med-form-picker')), findsOneWidget);
      expect(find.byKey(const ValueKey('med-form-f3')), findsNothing);
      expect(find.byKey(const ValueKey('med-route-oral')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('med-drug')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('drug-search')),
          matching: find.byType(EditableText),
        ),
        'aml',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('drug-product-70')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('med-form-picker')));
      await tester.tap(find.byKey(const ValueKey('med-form-picker')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('picker-option-med-form-Form 7')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Form 7'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('med-save')));
      await tester.tap(find.byKey(const ValueKey('med-save')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('med-ask-confirm')));
      await tester.pumpAndSettle();
      expect(saved?.form, 'f7');
    });

    testWidgets('drug picker: no match offers to add', (tester) async {
      final api = _Api();
      await _pump(
        tester,
        SizedBox(
          height: 900,
          child: BlocProvider(
            create: (_) => DrugPickerCubit(api, debounce: Duration.zero),
            child: DrugPicker(api: api),
          ),
        ),
        look: const _Look(390),
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('drug-search')),
          matching: find.byType(EditableText),
        ),
        'zzz',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('drug-none')), findsOneWidget);
      expect(find.byKey(const ValueKey('drug-add-open')), findsOneWidget);
    });

    testWidgets(
      'a misspelt name says what is shown, and any brand can be taken',
      (tester) async {
        final api = _Api();
        PickedDrug? picked;
        await _pump(
          tester,
          Builder(
            builder: (context) => TextButton(
              key: const ValueKey('open'),
              onPressed: () async => picked = await showDialog<PickedDrug>(
                context: context,
                builder: (_) => Dialog(
                  child: BlocProvider(
                    create: (_) =>
                        DrugPickerCubit(api, debounce: Duration.zero),
                    child: NewLookTheme(child: DrugPicker(api: api)),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
          look: const _Look(390),
        );
        await tester.tap(find.byKey(const ValueKey('open')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.descendant(
            of: find.byKey(const ValueKey('drug-search')),
            matching: find.byType(EditableText),
          ),
          'amlodpine',
        );
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(
          find.text('Nothing is written that way. Showing: amlodipine'),
          findsOneWidget,
        );
        expect(find.text('Amlodipine (any brand)'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('drug-any-7')));
        await tester.pumpAndSettle();
        expect(picked?.name, 'Amlodipine');
        expect(picked?.generic?.id, '7');
        expect(picked?.product, isNull);
      },
    );

    testWidgets('drug card shows the patient numbers and reference', (
      tester,
    ) async {
      final api = _Api();
      final opened = <Uri>[];
      await _pump(
        tester,
        DrugCardView(
          load: () => api.drugCard('7', patientId: '5'),
          openLink: opened.add,
        ),
      );
      expect(find.byKey(const ValueKey('drug-card')), findsOneWidget);
      expect(find.byKey(const ValueKey('drug-card-egfr')), findsOneWidget);
      expect(find.byKey(const ValueKey('drug-card-crcl')), findsNothing);
      expect(find.byKey(const ValueKey('drug-card-reference')), findsOneWidget);
      expect(
        find.text('Reference only. The decision is yours.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('drug-card-source')));
      expect(opened.single.toString(), 'https://example.org/ref');
    }, variant: _looks);
  });
}
