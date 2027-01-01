import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_add_patient/domain/national_id_person.dart';
import 'package:egy_akin/features/v4_add_patient/presentation/add_patient_v4_cubit.dart';
import 'package:egy_akin/features/v4_add_patient/presentation/add_patient_v4_screen.dart';
import 'package:egy_akin/features/v4_add_patient/presentation/find_patient_screen.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart' as v4;
import 'package:flutter_test/flutter_test.dart';

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

PatientApiException _http(int status, String fixture) =>
    PatientApiException.fromDio(
      DioException(
        requestOptions: RequestOptions(path: '/'),
        response: Response(
          requestOptions: RequestOptions(path: '/'),
          statusCode: status,
          data: _c(fixture),
        ),
      ),
    );

const _id = '29001011234567';

class _Api implements AddPatientApi {
  _Api({this.dialysis = false});

  /// The registries as the server has them: HD and PD open CKD at G5D, a
  /// transplant opens CKD.
  final bool dialysis;

  String lookupFixture = 'patients-lookup-none.json';
  int lookupStatus = 200;
  final lookups = <String>[];
  Map<String, dynamic>? created;
  int createStatus = 201;

  /// The request left, but no answer came.
  bool createTimesOut = false;

  /// `client_id` of every create, in order.
  final clientIds = <String>[];
  final uploads = <String>[];

  @override
  Future<List<v4.IdentifierType>> identifierTypes() async =>
      throw Exception('not built yet');

  @override
  Future<v4.LookupResult> lookup({
    required String type,
    required String value,
    String country = 'EG',
  }) async {
    lookups.add('$type:$value');
    if (lookupStatus != 200) throw _http(lookupStatus, lookupFixture);
    return v4.LookupResult.fromResponse(_c(lookupFixture));
  }

  @override
  Future<List<v4.ClassificationNode>> classifications() async {
    final body = _c('classifications.json') as Map;
    if (withControl) {
      (body['data'] as List).add({
        'id': 90,
        'key': 'control_healthy',
        'name': 'Healthy volunteer',
        'kind': 'control',
        'children': [],
      });
    }
    if (dialysis) {
      final data = body['data'] as List;
      final ckd = data.firstWhere((n) => n['key'] == 'ckd') as Map;
      (ckd['children'] as List).add({
        'id': 27,
        'key': 'ckd_g5d',
        'name': 'G5D',
        'kind': 'registry',
      });
      (data.firstWhere((n) => n['key'] == 'hd') as Map)['implies'] = [
        'ckd',
        'ckd_g5d',
      ];
      data.addAll([
        {
          'id': 91,
          'key': 'pd',
          'name': 'Peritoneal dialysis',
          'kind': 'registry',
          'implies': ['ckd', 'ckd_g5d'],
        },
        {
          'id': 92,
          'key': 'tx_recipient',
          'name': 'Kidney transplant recipient',
          'kind': 'registry',
          'implies': ['ckd'],
        },
      ]);
    }
    return v4.ClassificationNode.listFromResponse(body);
  }

  /// The admin made the control group visible.
  bool withControl = false;

  @override
  Future<List<v4.Center>> centers({String? search}) async =>
      v4.Center.listFromResponse(_c('centers.json'));

  /// `GET me/centers`; [mainCenter] picks which one is the main (null: none).
  String? mainCenter = '18';
  bool myCentersFail = false;

  @override
  Future<v4.MyCenters> myCenters() async {
    if (myCentersFail) throw Exception('offline');
    final all = v4.MyCenters.fromResponse(_c('me-centers.json')).centers;
    if (mainCenter == null) return const v4.MyCenters();
    final main = all.firstWhere((c) => c.id == mainCenter);
    return v4.MyCenters(main: main, centers: [main]);
  }

  /// Fixture body of a 422; null keeps `patients-create-invalid.json`.
  Map<String, dynamic>? invalidBody;

  /// Section 1's select options (`GET questions/1`); null fails the call.
  Map<String, List<String>>? options = const {
    '168': ['Nephrology Unit-SMH', 'Critical Unit', 'Others'],
  };

  @override
  Future<List<v4.PatientListItem>> ownPatients(String name) async => own;

  List<v4.PatientListItem> own = const [];

  @override
  Future<Map<String, List<String>>> registrationOptions() async =>
      options ?? (throw Exception('offline'));

  @override
  Future<({String id, bool existed})> create(Map<String, dynamic> body) async {
    created = {...body}..remove('client_id');
    clientIds.add(body['client_id'] as String);
    if (createTimesOut) {
      throw PatientApiException.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/'),
          type: DioExceptionType.receiveTimeout,
        ),
      );
    }
    return switch (createStatus) {
      409 => throw _http(409, 'patients-create-duplicate.json'),
      422 when invalidBody != null => throw PatientApiException.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/'),
          response: Response(
            requestOptions: RequestOptions(path: '/'),
            statusCode: 422,
            data: invalidBody,
          ),
        ),
      ),
      422 => throw _http(422, 'patients-create-invalid.json'),
      403 => throw _http(403, 'patient-create-training-required.json'),
      _ => (
        id: '${_c('patients-create.json')['data']['id']}',
        existed: createStatus == 200,
      ),
    };
  }

  @override
  Future<void> uploadConsent(
    String patientId, {
    required Map<String, dynamic> fields,
    required String filePath,
  }) async {
    uploads.add('$patientId:$filePath');
    uploadFields = fields;
  }

  Map<String, dynamic>? uploadFields;
}

AddPatientV4Cubit _cubit(_Api api, {List<String>? events}) => AddPatientV4Cubit(
  api,
  debounce: Duration.zero,
  remembered: const {'department': 'Renal ICU'},
  track: (e, p) => events?.add('$e $p'),
);

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 5));

void _fillIdentity(AddPatientV4Cubit c, {String age = '54'}) {
  c
    ..setName('Ahmed Ali')
    ..setAge(age)
    ..setGender('male');
}

void main() {
  test('age in Arabic or Persian digits is read like 54', () {
    for (final typed in ['54', '٥٤', '۵۴', ' ٥٤ ']) {
      expect(AddPatientV4State(age: typed).ageYears, 54, reason: typed);
    }
    expect(const AddPatientV4State(age: '١٧').isMinor, isTrue);
    expect(const AddPatientV4State(age: 'abc').ageYears, isNull);
    expect(const AddPatientV4State(age: '').ageYears, isNull);
  });

  test('age and sex come from a valid Egyptian national ID', () {
    final today = DateTime(2026, 12, 22);
    NationalIdPerson? parse(String v) =>
        NationalIdPerson.parse(v, today: today);
    final woman = parse('29001011234567')!;
    expect((woman.age, woman.gender), (36, 'female'));
    // Birthday tomorrow, 2000s, Arabic digits.
    final boy = parse('٣١٠١٢٢٣١٢٣٤٥٧٧')!;
    expect((boy.age, boy.gender), (15, 'male'));
    expect(parse('29002311234567'), isNull, reason: '31 February');
    expect(parse('39901011234567'), isNull, reason: 'born in the future');
    expect(parse('19001011234567'), isNull);
    expect(parse('2900101'), isNull);
  });

  group('cubit', () {
    test('the ID fills empty age and sex, never what was typed', () async {
      final c = _cubit(_Api());
      await c.load();
      c.setId(_id);
      expect(c.state.gender, 'female');
      expect(c.state.ageYears, NationalIdPerson.parse(_id)!.age);
      expect(c.state.fromId, {'age', 'gender'});
      // Another ID: what the first one filled follows it.
      c.setId('29001011234577');
      expect(c.state.gender, 'male');
      c
        ..setAge('40')
        ..setId(_id);
      expect(c.state.age, '40');
      expect(c.state.gender, 'female');
      expect(c.state.fromId, {'gender'});
      await c.close();
    });

    test('says what is still needed, in the order of the screen', () async {
      final c = _cubit(_Api()..mainCenter = null);
      await c.load();
      expect(c.state.missing, [
        AddPatientMissing.id,
        AddPatientMissing.name,
        AddPatientMissing.age,
        AddPatientMissing.sex,
        AddPatientMissing.registry,
        AddPatientMissing.consent,
        AddPatientMissing.center,
      ]);
      c.setNoId(true);
      _fillIdentity(c, age: '12');
      c
        ..toggleClassification('aki')
        ..setConsent(ConsentMethod.verbal)
        ..setCenter('3');
      expect(c.state.missing, [AddPatientMissing.guardian]);
      c
        ..setGuardianName('Hassan')
        ..setGuardianRelation('father');
      expect(c.state.missing, isEmpty);
      expect(c.state.canCreate, isTrue);
      await c.close();
    });

    test('lookup only for a complete ID; found blocks the next step', () async {
      final api = _Api()..lookupFixture = 'patients-lookup-found.json';
      final events = <String>[];
      final c = _cubit(api, events: events);
      await c.load();
      c.setId('2900101');
      await _settle();
      expect(api.lookups, isEmpty);
      c.setId(_id);
      await _settle();
      expect(api.lookups, ['eg_national_id:$_id']);
      expect(c.state.lookup, LookupStatus.found);
      expect(c.state.card!.patientId, '45');
      expect(c.state.card!.maskedName, 'A**** M****** A**');
      _fillIdentity(c);
      expect(c.state.identityValid, isFalse);
      expect(c.next(), isFalse);
      expect(events.single, contains('patient_lookup'));
      await c.close();
    });

    test('no match → next; throttled → warning state', () async {
      final api = _Api();
      final c = _cubit(api);
      await c.load();
      c.setId(_id);
      await _settle();
      expect(c.state.lookup, LookupStatus.none);
      _fillIdentity(c);
      expect(c.next(), isTrue);
      expect(c.state.step, AddPatientV4Step.registries);

      api
        ..lookupStatus = 429
        ..lookupFixture = 'patients-lookup-throttled.json';
      c.setId('29001011234568');
      await _settle();
      expect(c.state.lookup, LookupStatus.throttled);
      await c.close();
    });

    test('an ID and a phone typed in Arabic digits are looked up in Latin '
        'ones', () async {
      String arabic(String s) => String.fromCharCodes([
        for (final c in s.codeUnits) c - 0x30 + 0x0660,
      ]);
      final api = _Api();
      final c = _cubit(api);
      await c.load();
      c.setId(arabic(_id));
      await _settle();
      expect(c.state.idValue, _id);
      expect(api.lookups, ['eg_national_id:$_id']);
      expect(c.state.fromId, {'age', 'gender'});
      c.setPhone(arabic('01001234567'));
      await _settle();
      expect(c.state.phone, '01001234567');
      // A passport keeps its letters.
      c
        ..setType('passport')
        ..setId('A١٢٣,4');
      expect(c.state.idValue, 'A123,4');
      await c.close();
    });

    test('the phone may stay empty, but a wrong one holds the form', () async {
      final c = _cubit(_Api());
      await c.load();
      c.setId(_id);
      _fillIdentity(c);
      expect(c.state.identityValid, isTrue);
      c.setPhone('0100');
      expect(c.state.identityValid, isFalse);
      expect(
        c.state.missingFor(AddPatientV4Step.identity),
        [AddPatientMissing.phone],
      );
      c.setPhone('01001234567');
      expect(c.state.identityValid, isTrue);
      // With the country code, as a pasted number comes.
      c.setPhone('201001234567');
      expect(c.state.identityValid, isTrue);
      c.setPhone('');
      expect(c.state.identityValid, isTrue);
      await c.close();
    });

    test('a shared phone only warns', () async {
      final api = _Api()..lookupFixture = 'patients-lookup-found.json';
      final c = _cubit(api);
      await c.load();
      c.setPhone('01001234567');
      await _settle();
      expect(c.state.phoneShared, isTrue);
      expect(c.state.lookup, LookupStatus.idle);
      await c.close();
    });

    test(
      'registry tree: implies, stage picks its registry, no populations',
      () async {
        final c = _cubit(_Api());
        await c.load();
        expect(c.state.tree.map((n) => n.key), ['aki', 'ckd', 'hd']);
        c.toggleClassification('hd');
        expect(c.state.selected, {'hd', 'ckd'});
        expect(c.state.implied, {'ckd'});
        c.toggleClassification('ckd_g3a');
        c.toggleClassification('ckd_g3b');
        expect(c.state.selected, {'hd', 'ckd', 'ckd_g3b'});
        // The server opens CKD with HD, so it can't be taken off alone.
        c.toggleClassification('ckd');
        expect(c.state.selected, {'hd', 'ckd'});
        await c.close();
      },
    );

    group('dialysis brings CKD and G5D', () {
      Future<AddPatientV4Cubit> open() async {
        final c = _cubit(_Api(dialysis: true));
        await c.load();
        return c;
      }

      test('and takes both back when it is taken off', () async {
        final c = await open();
        c.toggleClassification('hd');
        expect(c.state.selected, {'hd', 'ckd', 'ckd_g5d'});
        expect(c.state.implied, {'ckd', 'ckd_g5d'});
        c.toggleClassification('hd');
        expect(c.state.selected, isEmpty);
        expect(c.state.implied, isEmpty);
        expect(c.state.registriesValid, isFalse);
        await c.close();
      });

      test('one stage at a time; the earlier stage is back after it', () async {
        final c = await open();
        c
          ..toggleClassification('ckd')
          ..toggleClassification('ckd_g3b')
          ..toggleClassification('hd');
        expect(c.state.selected, {'ckd', 'hd', 'ckd_g5d'});
        // No second stage beside G5D.
        c.toggleClassification('ckd_g3b');
        expect(c.state.selected, {'ckd', 'hd', 'ckd_g5d'});
        c.toggleClassification('hd');
        expect(c.state.selected, {'ckd', 'ckd_g3b'});
        await c.close();
      });

      test('stays while another registry still needs it', () async {
        final c = await open();
        c
          ..toggleClassification('hd')
          ..toggleClassification('pd')
          ..toggleClassification('tx_recipient')
          ..toggleClassification('hd');
        expect(c.state.selected, {'pd', 'tx_recipient', 'ckd', 'ckd_g5d'});
        c.toggleClassification('pd');
        expect(c.state.selected, {'tx_recipient', 'ckd'});
        c.toggleClassification('tx_recipient');
        expect(c.state.selected, isEmpty);
        await c.close();
      });

      test('CKD ticked by hand stays', () async {
        final c = await open();
        c
          ..toggleClassification('ckd')
          ..toggleClassification('hd')
          ..toggleClassification('hd');
        expect(c.state.selected, {'ckd'});
        await c.close();
      });
    });

    test('under 18 needs the guardian; create sends the body', () async {
      final api = _Api();
      final c = _cubit(api);
      await c.load();
      c.setId(_id);
      await _settle();
      _fillIdentity(c, age: '12');
      c
        ..toggleClassification('aki')
        ..setConsent(ConsentMethod.written);
      expect(c.state.canCreate, isFalse);
      c
        ..setGuardianName('Hassan Ibrahim')
        ..setGuardianRelation('father')
        ..setConsentPhoto('/tmp/consent.jpg');
      expect(c.state.canCreate, isTrue);
      await c.create();
      expect(c.state.createdId, '45');
      expect(api.created, {
        'identifier': {'type': 'eg_national_id', 'value': _id, 'country': 'EG'},
        'name': 'Ahmed Ali',
        'age': 12,
        'gender': 'male',
        'department': 'Renal ICU',
        'center_id': '18',
        'classifications': [
          {'classification_key': 'aki'},
        ],
        'consent': {
          'method': 'written',
          'given_by': 'guardian',
          'guardian_name': 'Hassan Ibrahim',
          'guardian_relation': 'father',
        },
      });
      expect(api.uploads, ['45:/tmp/consent.jpg']);
      expect(api.uploadFields, {
        'kind': 'registry',
        'method': 'written',
        'given_by': 'guardian',
        'guardian_name': 'Hassan Ibrahim',
        'guardian_relation': 'father',
      });
      await c.close();
    });

    test('create leaves out what the server implies; registry first', () async {
      final api = _Api();
      final c = _cubit(api);
      await c.load();
      c.setId(_id);
      await _settle();
      _fillIdentity(c);
      c
        ..toggleClassification('hd')
        ..setConsent(ConsentMethod.verbal);
      expect(c.state.selected, containsAll(['hd', 'ckd']));
      await c.create();
      expect(api.created!['classifications'], [
        {'classification_key': 'hd'},
      ]);

      c
        ..toggleClassification('hd')
        ..toggleClassification('ckd')
        ..toggleClassification('ckd_g3b');
      await c.create();
      expect(api.created!['classifications'], [
        {'classification_key': 'ckd'},
        {'classification_key': 'ckd_g3b'},
      ]);
      await c.close();
    });

    test("the doctor's main center is chosen and listed first", () async {
      final api = _Api();
      final c = _cubit(api);
      await c.load();
      // Center 3 comes first by name; the doctor works at 18.
      expect(c.state.centerId, '18');
      expect(c.state.centers.map((x) => x.id), ['18', '3']);
      await c.close();
    });

    test('no main center: none chosen, create waits for a choice', () async {
      for (final api in [
        _Api()..mainCenter = null,
        _Api()..myCentersFail = true,
      ]) {
        final c = _cubit(api);
        await c.load();
        c.setId(_id);
        await _settle();
        _fillIdentity(c);
        c
          ..toggleClassification('aki')
          ..setConsent(ConsentMethod.verbal);
        expect(c.state.centerId, isNull);
        expect(c.state.centers, hasLength(2));
        expect(c.state.canCreate, isFalse);
        await c.create();
        expect(api.created, isNull);
        c.setCenter('3');
        expect(c.state.canCreate, isTrue);
        await c.close();
      }
    });

    test('a center chosen while the lists load is kept', () async {
      final c = _cubit(_Api());
      const mine = v4.Center(id: '99', name: 'New center');
      final loading = c.load();
      c.pickCenter(mine);
      await loading;
      expect(c.state.centerId, '99');
      expect(c.state.centers.map((x) => x.id), contains('99'));
      await c.close();
    });

    test('a center from the picker is listed once and chosen', () async {
      final c = _cubit(_Api());
      final center = v4.Center.listFromResponse(_c('centers.json')).first;
      c
        ..pickCenter(center)
        ..pickCenter(center);
      expect(c.state.centers.where((x) => x.id == center.id), hasLength(1));
      expect(c.state.centerId, center.id);
      await c.close();
    });

    test('403 training required opens the training (P5-L8)', () async {
      final api = _Api()..createStatus = 403;
      final asked = <String>[];
      final c = AddPatientV4Cubit(
        api,
        debounce: Duration.zero,
        onTrainingRequired: asked.add,
      );
      await c.load();
      c.setId(_id);
      await _settle();
      _fillIdentity(c);
      c
        ..toggleClassification('aki')
        ..setConsent(ConsentMethod.verbal)
        ..goTo(AddPatientV4Step.consent);
      await c.create();
      expect(asked, ['first_case']);
      expect(c.state.message, startsWith('Please finish the short training'));
      expect(c.state.createdId, isNull);
      await c.close();
    });

    test('409 shows the existing file; 422 goes back to the field', () async {
      final api = _Api()..createStatus = 409;
      final c = _cubit(api);
      await c.load();
      c.setId(_id);
      await _settle();
      _fillIdentity(c);
      c
        ..toggleClassification('aki')
        ..setConsent(ConsentMethod.verbal)
        ..goTo(AddPatientV4Step.consent);
      await c.create();
      expect(c.state.duplicate!.patientId, '45');
      expect(c.state.step, AddPatientV4Step.identity);
      expect(c.state.createdId, isNull);

      api.createStatus = 422;
      c.clearDuplicate();
      await c.create();
      expect(
        c.state.errors['identifier.value'],
        'The national ID must be 14 digits.',
      );
      expect(c.state.step, AddPatientV4Step.identity);
      await c.close();
    });

    test('no answer: only a file without an ID may exist already', () async {
      final api = _Api()..createTimesOut = true;
      final c = _cubit(api);
      await c.load();
      expect(c.state.hasTyped, isFalse);
      c.setId(_id);
      await _settle();
      expect(c.state.hasTyped, isFalse, reason: 'an ID only looks up');
      _fillIdentity(c);
      expect(c.state.hasTyped, isTrue);
      c
        ..toggleClassification('aki')
        ..setConsent(ConsentMethod.verbal)
        ..goTo(AddPatientV4Step.consent);
      await c.create();
      expect(c.state.message, 'Saving needs internet');

      c.setNoId(true);
      await c.create();
      expect(c.state.message, maybeCreatedMessage);
      expect(c.state.creating, isFalse);
      await c.close();
    });

    test('every try of a form sends one client_id; a file an earlier try '
        'made (200) is pointed out', () async {
      final api = _Api()..createTimesOut = true;
      final c = _cubit(api);
      await c.load();
      _fillIdentity(c);
      c
        ..setNoId(true)
        ..toggleClassification('aki')
        ..setConsent(ConsentMethod.verbal);
      await c.create();
      api.createTimesOut = false;
      api.createStatus = 422;
      c.setName('Ahmed Aly');
      await c.create();
      api.createStatus = 200;
      await c.create();
      expect(api.clientIds, hasLength(3));
      expect(api.clientIds.toSet(), hasLength(1));
      expect(c.state.createdId, '45');
      expect(c.state.alreadyCreated, isTrue);
      await c.close();

      // The next form is another file.
      api.createStatus = 201;
      final next = _cubit(api);
      await next.load();
      _fillIdentity(next);
      next
        ..setNoId(true)
        ..toggleClassification('aki')
        ..setConsent(ConsentMethod.verbal);
      await next.create();
      expect(api.clientIds.toSet(), hasLength(2));
      expect(next.state.alreadyCreated, isFalse);
      await next.close();
    });

    test('a retry that made the file itself (201) says nothing', () async {
      final api = _Api()..createTimesOut = true;
      final c = _cubit(api);
      await c.load();
      _fillIdentity(c);
      c
        ..setNoId(true)
        ..toggleClassification('aki')
        ..setConsent(ConsentMethod.verbal);
      await c.create();
      api.createTimesOut = false;
      c.setName('Ahmed Aly');
      await c.create();
      expect(c.state.createdId, '45');
      expect(c.state.alreadyCreated, isFalse);
      await c.close();
    });

    test('another ID after a lost answer is another file', () async {
      final api = _Api()..createTimesOut = true;
      final c = _cubit(api);
      await c.load();
      c.setId(_id);
      await _settle();
      _fillIdentity(c);
      c
        ..toggleClassification('aki')
        ..setConsent(ConsentMethod.verbal);
      await c.create();
      c.setId('29001011234575');
      await _settle();
      _fillIdentity(c);
      await c.create();
      expect(api.clientIds, hasLength(2));
      expect(api.clientIds.toSet(), hasLength(2));
      await c.close();
    });

    test('the department is picked from its options', () async {
      final api = _Api();
      final c = _cubit(api);
      await c.load();
      expect(c.state.departmentOptions.first, 'Nephrology Unit-SMH');
      // The remembered one is not in the list: shown under Others.
      expect(c.state.departmentOther, isTrue);
      expect(c.state.department, 'Renal ICU');

      c.pickDepartment('Critical Unit');
      expect(c.state.departmentOther, isFalse);
      expect(c.requestBody['department'], 'Critical Unit');
      // The hospital is the case's center: the server writes it.
      expect(c.requestBody.containsKey('hospital'), isFalse);

      c
        ..pickDepartment('Others')
        ..setDepartment('PICU');
      expect(c.state.departmentOther, isTrue);
      expect(c.requestBody['department'], 'PICU');
      await c.close();
    });

    test('options fail to load: the department stays a text field', () async {
      final c = _cubit(_Api()..options = null);
      await c.load();
      expect(c.state.departmentOptions, isEmpty);
      expect(c.state.departmentOther, isFalse);
      c.setDepartment('Any unit');
      expect(c.requestBody['department'], 'Any unit');
      await c.close();
    });

    test('a date far from the age the doctor typed is asked about', () async {
      final now = DateTime.now();
      final born = DateTime(now.year - 54);
      final c = _cubit(_Api());
      expect(c.isFarFromTypedAge(now), isFalse);
      c.setAge('54');
      expect(c.isFarFromTypedAge(now), isTrue);
      expect(c.isFarFromTypedAge(born), isFalse);
      // What an earlier date filled is not typed.
      c.setBorn(born);
      expect(c.isFarFromTypedAge(now), isFalse);
      await c.close();
    });

    test('a date of birth gives the age, and is sent with it', () async {
      final now = DateTime.now();
      final c = _cubit(_Api())..setBorn(DateTime(now.year - 40, 1, 1));
      expect(c.state.age, '40');
      expect(c.state.ageInMonths, isFalse);
      expect(c.requestBody['date_of_birth'], '${now.year - 40}-01-01');
      // A typed age stands for itself.
      c.setAge('41');
      expect(c.requestBody.containsKey('date_of_birth'), isFalse);
      await c.close();
    });

    test('under two years the age is in months', () async {
      final c = _cubit(_Api())
        ..setAgeInMonths(true)
        ..setAge('٧');
      expect(c.state.ageYears, 0);
      expect(c.state.isUnderOne, isTrue);
      expect(c.state.isMinor, isTrue);
      c.setAge('18');
      expect(c.state.ageYears, 1);
      expect(c.state.isUnderOne, isFalse);
      c.setAge('24');
      expect(c.state.ageWrong, isTrue);
      c
        ..setAgeInMonths(false)
        ..setAge('121');
      expect(c.state.ageWrong, isTrue);
      await c.close();
    });

    test('without an ID the doctor is asked about their own patient of the '
        'same name and age', () async {
      final api = _Api()
        ..own = const [
          v4.PatientListItem(id: '9', isOwner: true, name: 'احمد علي', age: 55),
        ];
      final c = _cubit(api);
      await c.load();
      c.setNoId(true);
      _fillIdentity(c);
      c
        ..setName('أحمد  على')
        ..toggleClassification('aki')
        ..setConsent(ConsentMethod.verbal);
      await c.create();
      expect(c.state.sameName?.id, '9');
      expect(api.created, isNull);

      await c.create(another: true);
      expect(api.created, isNotNull);
      expect(c.state.createdId, isNotNull);
      await c.close();
    });

    test('no ID: name, age and sex are enough', () async {
      final api = _Api();
      final c = _cubit(api);
      await c.load();
      c.setNoId(true);
      _fillIdentity(c);
      expect(c.state.identityValid, isTrue);
      expect(c.requestBody.containsKey('identifier'), isFalse);
      await c.close();
    });

    test('asks for the country only where the ID says none', () async {
      final c = _cubit(_Api());
      await c.load();
      expect(c.state.asksCountry, isFalse);
      expect(c.requestBody.containsKey('country'), isFalse);

      c.setNoId(true);
      expect(c.requestBody['country'], 'EG');
      c.setCountry(const v4.DictionaryItem(code: 'SD', label: 'Sudan'));
      expect(c.requestBody['country'], 'SD');
      c.setCountry(null);
      expect(c.requestBody.containsKey('country'), isFalse);

      c.setNoId(false);
      c.setType('phone');
      expect(c.state.asksCountry, isTrue);
      await c.close();
    });
  });

  group('screen', () {
    final looks = ValueVariant<(double, bool, bool)>({
      (390, false, false),
      (390, true, true),
      (1280, false, false),
      (1280, true, false),
    });

    Future<(AddPatientV4Cubit, List<String>, List<String>)> pump(
      WidgetTester tester,
      _Api api,
    ) async {
      final (width, dark, rtl) = looks.currentValue!;
      final size = Size(width, 1800);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = _cubit(api);
      addTearDown(cubit.close);
      final created = <String>[];
      final opened = <String>[];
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
              builder: (context, child) => Directionality(
                textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                child: child!,
              ),
              home: BlocProvider.value(
                value: cubit..load(),
                child: AddPatientV4Screen(
                  onCreated: created.add,
                  onOpenExisting: opened.add,
                  onPrintConsent: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return (cubit, created, opened);
    }

    Future<void> type(WidgetTester tester, String key, String text) async {
      final f = find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(TextFormField),
      );
      await tester.ensureVisible(f);
      await tester.enterText(f, text);
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, String key) async {
      final f = find.byKey(ValueKey(key));
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    testWidgets('found ID shows the file card and opens it', (tester) async {
      final api = _Api()..lookupFixture = 'patients-lookup-found.json';
      final (_, _, opened) = await pump(tester, api);
      expect(find.text('From your last case'), findsOneWidget);
      await type(tester, 'add-id-eg_national_id', _id);
      expect(find.byKey(const ValueKey('existing-file-45')), findsOneWidget);
      expect(find.textContaining('Dr. Mona Saleh'), findsOneWidget);
      await tap(tester, 'existing-open');
      expect(opened, ['45']);
      expect(tester.takeException(), isNull);
    }, variant: looks);

    testWidgets('the ID fills the age field; the button says what is missing', (
      tester,
    ) async {
      await pump(tester, _Api());
      final wide = looks.currentValue!.$1 >= 900;
      final missing = find.byKey(const ValueKey('add-missing'));
      String text() => tester
          .widget<Text>(
            find.descendant(of: missing, matching: find.byType(Text)),
          )
          .data!;
      bool next() =>
          tester
              .widget<NLPrimaryButton>(
                find.byKey(ValueKey(wide ? 'add-create' : 'add-next')),
              )
              .enabled;
      // The phone names only what its own step needs.
      expect(
        text(),
        wide
            ? 'Still needed: Egyptian national ID, Full name, Age, Sex, Registry, Consent'
            : 'Still needed: Egyptian national ID, Full name, Age, Sex',
      );
      expect(next(), isFalse);
      await type(tester, 'add-id-eg_national_id', _id);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('add-age')),
          matching: find.text('${NationalIdPerson.parse(_id)!.age}'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('add-from-id')), findsOneWidget);
      expect(
        text(),
        wide
            ? 'Still needed: Full name, Registry, Consent'
            : 'Still needed: Full name',
      );
      await type(tester, 'add-name', 'Ahmed Ali');
      if (!wide) {
        expect(missing, findsNothing);
        expect(next(), isTrue);
        await type(tester, 'add-name', ' ');
        expect(next(), isFalse);
      }
      expect(tester.takeException(), isNull);
    }, variant: looks);

    testWidgets('a date far from the typed age replaces it only on a yes', (
      tester,
    ) async {
      final (c, _, _) = await pump(tester, _Api());
      await type(tester, 'add-age', '54');
      final now = DateTime.now();
      Future<void> pick() async {
        tester
            .widget<NLDateField>(find.byKey(const ValueKey('add-born')))
            .onPicked(DateTime(now.year, now.month, now.day));
        await tester.pumpAndSettle();
      }

      await pick();
      expect(
        find.text(
          'This date of birth gives an age of less than a month, but the age you wrote is 54 years. Check the date.',
        ),
        findsOneWidget,
      );
      await tap(tester, 'nl-question-no');
      expect((c.state.born, c.state.age), (null, '54'));

      await pick();
      await tap(tester, 'nl-question-yes');
      expect((c.state.born == null, c.state.age), (false, '0'));
      expect(tester.takeException(), isNull);
    }, variant: looks);

    testWidgets('creates a file end to end', (tester) async {
      final api = _Api();
      final (cubit, created, _) = await pump(tester, api);
      final wide = looks.currentValue!.$1 >= 900;
      await type(tester, 'add-id-eg_national_id', _id);
      await type(tester, 'add-name', 'Ahmed Ali');
      await type(tester, 'add-age', '54');
      await tester.tap(find.text('Male'));
      await tester.pumpAndSettle();
      if (!wide) await tap(tester, 'add-next');
      await tap(tester, 'registry-option-hd');
      expect(find.text('Added with Haemodialysis'), findsOneWidget);
      if (!wide) await tap(tester, 'add-next');
      await tap(tester, 'consent-verbal');
      expect(find.byKey(const ValueKey('consent-minor')), findsNothing);
      await tap(tester, 'add-create');
      expect(created, ['45']);
      expect(cubit.state.selected, {'hd', 'ckd'});
      expect(tester.takeException(), isNull);
    }, variant: looks);

    test('the page lists a few centers, and always the chosen one', () {
      final centers = [
        for (var i = 0; i < 9; i++) v4.Center(id: '$i', name: 'Center $i'),
      ];
      List<String> ids(String? chosen) => [
        for (final c in AddPatientV4State(
          centers: centers,
          centerId: chosen,
        ).shortCenters)
          c.id,
      ];
      expect(ids(null), ['0', '1', '2', '3']);
      expect(ids('2'), ['0', '1', '2', '3']);
      expect(ids('7'), ['0', '1', '2', '3', '7']);
    });

    testWidgets('a refused center shows its error under the center block', (
      tester,
    ) async {
      final api = _Api()
        ..mainCenter = null
        ..createStatus = 422
        ..invalidBody = {
          'message': 'Choose the case center.',
          'errors': {
            'center_id': ['Choose the case center.'],
          },
        };
      final (cubit, created, _) = await pump(tester, api);
      cubit
        ..setId(_id)
        ..setName('Ahmed Ali')
        ..setAge('54')
        ..setGender('male')
        ..toggleClassification('aki')
        ..setConsent(ConsentMethod.verbal)
        ..goTo(AddPatientV4Step.consent);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('add-center-required')), findsOneWidget);
      expect(
        tester
            .widget<NLPrimaryButton>(find.byKey(const ValueKey('add-create')))
            .onPressed,
        isNull,
      );
      await tap(tester, 'center-3');
      expect(find.byKey(const ValueKey('add-center-required')), findsNothing);
      await tap(tester, 'add-create');
      expect(created, isEmpty);
      expect(find.byKey(const ValueKey('add-center-error')), findsOneWidget);
      await tap(tester, 'center-18');
      expect(find.byKey(const ValueKey('add-center-error')), findsNothing);
    }, variant: looks);

    testWidgets('no ID: the country shows, with Egypt chosen', (tester) async {
      final (cubit, _, _) = await pump(tester, _Api());
      final country = find.byKey(const ValueKey('add-country'));
      expect(country, findsNothing);
      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('add-no-id')),
          matching: find.byType(InkWell),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: country, matching: find.text('Egypt')),
        findsOneWidget,
      );
      expect(cubit.requestBody['country'], 'EG');
      expect(tester.takeException(), isNull);
    }, variant: looks);

    testWidgets('the department is a pick list; the hospital is not asked', (tester) async {
      final api = _Api();
      final (cubit, _, _) = await pump(tester, api);
      expect(
        find.byKey(const ValueKey('option-picker-add-hospital')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('option-picker-add-department')),
        findsOneWidget,
      );
      // Remembered name outside the list: Others with the name typed.
      expect(
        find.byKey(const ValueKey('add-department-other')),
        findsOneWidget,
      );
      await tap(tester, 'option-picker-add-department');
      await tap(tester, 'picker-option-add-department-Critical Unit');
      expect(cubit.state.department, 'Critical Unit');
      expect(find.byKey(const ValueKey('add-department-other')), findsNothing);
      expect(tester.takeException(), isNull);
    }, variant: looks);

    testWidgets('control group is one choice after the registries when sent', (
      tester,
    ) async {
      final hidden = _Api();
      await pump(tester, hidden);
      expect(
        find.byKey(const ValueKey('registry-option-control_healthy')),
        findsNothing,
      );

      final api = _Api()..withControl = true;
      final (cubit, _, _) = await pump(tester, api);
      final wide = looks.currentValue!.$1 >= 900;
      if (!wide) {
        await type(tester, 'add-id-eg_national_id', _id);
        await type(tester, 'add-name', 'Ahmed Ali');
        await type(tester, 'add-age', '54');
        await tester.tap(find.text('Male'));
        await tester.pumpAndSettle();
        await tap(tester, 'add-next');
      }
      expect(find.text('Control group'), findsNothing);
      await tap(tester, 'registry-option-control_healthy');
      expect(cubit.state.selected, contains('control_healthy'));
      expect(tester.takeException(), isNull);
    }, variant: looks);

    testWidgets('stages are one row of buttons; dialysis sets G5D itself', (
      tester,
    ) async {
      final (cubit, _, _) = await pump(tester, _Api(dialysis: true));
      cubit
        ..setNoId(true)
        ..setName('Ahmed Ali')
        ..setAge('54')
        ..setGender('male')
        ..goTo(AddPatientV4Step.registries);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('registry-option-ckd_g3a')), findsNothing);

      await tap(tester, 'registry-option-ckd');
      expect(find.text('Stage (optional)'), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('registry-option-ckd_g3a'))).dy,
        tester.getTopLeft(find.byKey(const ValueKey('registry-option-ckd_g3b'))).dy,
      );
      await tap(tester, 'registry-option-ckd_g3a');
      await tap(tester, 'registry-option-ckd_g3b');
      expect(cubit.state.selected, {'ckd', 'ckd_g3b'});

      await tap(tester, 'registry-option-hd');
      expect(find.text('Stage added with Haemodialysis'), findsOneWidget);
      await tap(tester, 'registry-option-ckd_g3a');
      expect(cubit.state.selected, {'ckd', 'hd', 'ckd_g5d'});

      await tap(tester, 'registry-option-hd');
      expect(find.text('Stage added with Haemodialysis'), findsNothing);
      expect(cubit.state.selected, {'ckd', 'ckd_g3b'});
      // A second tap takes the stage off: it is optional.
      await tap(tester, 'registry-option-ckd_g3b');
      expect(cubit.state.selected, {'ckd'});
      expect(tester.takeException(), isNull);
    }, variant: looks);

    testWidgets('409 opens the duplicate sheet', (tester) async {
      final api = _Api()..createStatus = 409;
      final (cubit, _, opened) = await pump(tester, api);
      cubit
        ..setId(_id)
        ..setName('Ahmed Ali')
        ..setAge('54')
        ..setGender('male')
        ..toggleClassification('aki')
        ..setConsent(ConsentMethod.verbal)
        ..goTo(AddPatientV4Step.consent);
      await tester.pumpAndSettle();
      await tap(tester, 'add-create');
      expect(find.text('This patient already has a file'), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('duplicate-open')));
      await tester.pumpAndSettle();
      expect(opened, ['45']);
    }, variant: looks);

    testWidgets('find patient: card, or a new patient with the ID', (
      tester,
    ) async {
      final (width, dark, rtl) = looks.currentValue!;
      tester.view.physicalSize = Size(width, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final api = _Api();
      final cubit = _cubit(api);
      addTearDown(cubit.close);
      final opened = <String>[];
      final fresh = <String>[];
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
            BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          ],
          child: ScreenUtilInit(
            designSize: responsiveDesignSize(Size(width, 1200)),
            builder: (_, __) => MaterialApp(
              theme: ThemeData(
                brightness: dark ? Brightness.dark : Brightness.light,
              ),
              builder: (context, child) => Directionality(
                textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                child: child!,
              ),
              home: BlocProvider.value(
                value: cubit..load(),
                child: FindPatientScreen(
                  onOpenFile: opened.add,
                  onNewPatient: (t, v) => fresh.add('$t:$v'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Desktop: the search and its result side by side.
      final desktop = width >= 900;
      expect(
        find.byKey(const ValueKey('find-result-panel')),
        desktop ? findsOneWidget : findsNothing,
      );
      expect(find.byKey(const ValueKey('find-idle')), findsOneWidget);
      // Digits only, 14 at most; a short number is named on leaving.
      final id = find.descendant(
        of: find.byKey(const ValueKey('find-id-eg_national_id')),
        matching: find.byType(TextField),
      );
      await tester.enterText(id, '2900-1x0112');
      await tester.pumpAndSettle();
      expect(find.text('290010112'), findsOneWidget);
      expect(find.text('9 / 14'), findsOneWidget);
      expect(find.byKey(const ValueKey('id-number-message')), findsNothing);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(
        find.text('Enter the full number (14 digits). You typed 9.'),
        findsOneWidget,
      );
      expect(api.lookups, isEmpty);
      await tester.enterText(id, '${_id}999');
      await tester.pumpAndSettle();
      expect(find.text(_id), findsOneWidget);
      expect(find.text('14 / 14'), findsOneWidget);
      expect(find.byKey(const ValueKey('id-number-message')), findsNothing);
      await tester.enterText(id, '9' * 14);
      await tester.pumpAndSettle();
      expect(find.text("This ID isn't right. Check the birth date digits."), findsOneWidget);
      await type(tester, 'find-id-eg_national_id', _id);
      await tap(tester, 'find-new');
      expect(fresh, ['eg_national_id:$_id']);

      api.lookupFixture = 'patients-lookup-found.json';
      await type(tester, 'find-id-eg_national_id', '29001011234568');
      await tap(tester, 'existing-open');
      expect(opened, ['45']);
      expect(tester.takeException(), isNull);
    }, variant: looks);

    testWidgets('desktop: Create file in the header, a steps panel that '
        'jumps to a card, two fields a row', (tester) async {
      await pump(tester, _Api());
      final wide = looks.currentValue!.$1 >= 900;
      final panel = find.byKey(const ValueKey('add-steps-panel'));
      expect(panel, wide ? findsOneWidget : findsNothing);
      expect(
        find.byKey(const ValueKey('add-top-back')),
        wide ? findsNothing : findsOneWidget,
      );
      if (!wide) return;
      expect(find.byKey(const ValueKey('nl-page-back')), findsOneWidget);
      // Create file shares the header row with back and the title.
      final create = tester.getRect(find.byKey(const ValueKey('add-create')));
      final back = tester.getRect(find.byKey(const ValueKey('nl-page-back')));
      expect((create.center.dy - back.center.dy).abs(), lessThan(8));
      // Name and sex side by side.
      final name = tester.getRect(find.byKey(const ValueKey('add-name')));
      final sex = tester.getRect(find.byKey(const ValueKey('add-gender')));
      expect(sex.top, inInclusiveRange(name.top, name.bottom));
      expect(name.width, closeTo(sex.width, 1));
      // A step turns into a tick once it is complete.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('add-step-link-0')),
          matching: find.byIcon(Icons.check_rounded),
        ),
        findsNothing,
      );
      await tester.tap(find.byKey(const ValueKey('add-step-link-2')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }, variant: looks);
  });
}
