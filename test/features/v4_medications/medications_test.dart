import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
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
  _Api({this.fail = false});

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
  Future<List<Medication>> medications(String patientId) async {
    calls.add('list $patientId');
    if (fail) throw Exception('x');
    return List.of(store);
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
  Future<void> delete(String patientId, String medicationId) async =>
      calls.add('delete $medicationId');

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
      expect(saved, isNotNull);
      expect(saved!.setting, MedicationSetting.inHospital);
      expect(saved!.drugId, '70');
      expect(saved!.strength, '5 mg');
      expect(find.byKey(const ValueKey('medicine-editor')), findsNothing);
    }, variant: _looks);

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
          expect(
            find.byKey(const ValueKey('med-route-other')),
            findsOneWidget,
          );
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
        act: () async =>
            expect(find.byKey(const ValueKey('med-form-other')), findsOneWidget),
      );
      expect(saved!.form, 'vial');
      expect(saved.route, 'iv');
    });

    test('an edit does not touch the episode', () async {
      final api = _Api();
      final cubit = MedicationsCubit(api, '5');
      await cubit.load();
      await cubit.edit('1', MedicationDraft.of(cubit.state.items.first));
      expect(
        api.lastUpdate!.containsKey('patient_classification_id'),
        isFalse,
      );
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
      await tester.tap(find.byKey(const ValueKey('picker-option-med-form-Form 7')));
      await tester.pumpAndSettle();
      expect(find.text('Form 7'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('med-save')));
      await tester.tap(find.byKey(const ValueKey('med-save')));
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
