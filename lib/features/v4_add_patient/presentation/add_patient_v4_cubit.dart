import 'dart:async';

import 'package:egy_akin/app/network/page_reads.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart' show DayFirstDate;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../v4_form/domain/number_normalizer.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../../v4_patient_api/patient_api_models.dart';
import '../domain/national_id_person.dart';

enum LookupStatus { idle, checking, none, found, throttled, failed }

enum ConsentMethod { verbal, written }

/// Steps of v4 add patient (spec 2.2): who, registries, consent and center.
enum AddPatientV4Step { identity, registries, consent }

/// What the doctor still has to give before the file can be created.
enum AddPatientMissing {
  id,
  name,
  age,
  sex,
  phone,
  registry,
  consent,
  guardian,
  center,
}

/// Everything the add-patient screen calls, so tests can fake it.
abstract class AddPatientApi {
  Future<List<IdentifierType>> identifierTypes();
  Future<LookupResult> lookup({
    required String type,
    required String value,
    String country,
  });
  Future<List<ClassificationNode>> classifications();
  Future<List<Center>> centers({String? search});

  /// The doctor's own centers and main center.
  Future<MyCenters> myCenters();

  /// The doctor's own patients with this name.
  Future<List<PatientListItem>> ownPatients(String name);

  /// The section that holds Department (v3 section 1).
  static const registrationSectionId = '1';
  static const departmentQuestionId = '168';

  /// Options of the select questions of [registrationSectionId], by
  /// question id (Department is picked from them).
  Future<Map<String, List<String>>> registrationOptions();

  /// The patient's id; `existed` when an earlier try had already made the
  /// file, so nothing in this one was saved.
  Future<({String id, bool existed})> create(Map<String, dynamic> body);
  Future<void> uploadConsent(
    String patientId, {
    required Map<String, dynamic> fields,
    required String filePath,
  });
}

/// A create without an ID that got no answer: it may have worked. Every try
/// sends the same `client_id`, so the server keeps one file.
const maybeCreatedMessage =
    'No answer came back. The file may have been created. Try again: it will not be made twice.';

class AddPatientV4State {
  const AddPatientV4State({
    this.step = AddPatientV4Step.identity,
    this.types = IdentifierType.fallback,
    this.typeKey = IdentifierType.nationalIdKey,
    this.idValue = '',
    this.noId = false,
    this.lookup = LookupStatus.idle,
    this.lookupMessage,
    this.card,
    this.phone = '',
    this.phoneShared = false,
    this.name = '',
    this.age = '',
    this.ageInMonths = false,
    this.born,
    this.gender,
    this.department = '',
    this.departmentOptions = const [],
    this.departmentOther = false,
    this.remembered = const {},
    this.tree = const [],
    this.treeFailed = false,
    this.selected = const {},
    this.implied = const {},
    this.consent,
    this.guardianName = '',
    this.guardianRelation = '',
    this.consentPhoto,
    this.centers = const [],
    this.centerId,
    this.creating = false,
    this.errors = const {},
    this.message,
    this.duplicate,
    this.sameName,
    this.createdId,
    this.photoNotSaved = false,
    this.alreadyCreated = false,
    this.fromId = const {},
    this.idFills = 0,
    this.country = egypt,
    this.restored = 0,
  });

  static const egypt = DictionaryItem(
    code: 'EG',
    label: 'Egypt',
    labelAr: 'مصر',
  );

  final AddPatientV4Step step;
  final List<IdentifierType> types;
  final String typeKey;
  final String idValue;

  /// "The patient has no ID": name + age only (server checks near matches).
  final bool noId;
  final LookupStatus lookup;

  /// Why the search was refused, when the server said it (a limit of a day).
  final String? lookupMessage;

  /// The existing file for this ID (lookup), without identity.
  final PatientCard? card;
  final String phone;

  /// The phone is on another file: a warning only (several share a phone).
  final bool phoneShared;
  final String name;
  final String age;

  /// [age] is typed in months: patients under two years.
  final bool ageInMonths;

  /// The date of birth, picked or read from the national ID. The age then
  /// comes from it.
  final DateTime? born;

  /// male | female
  final String? gender;
  final String department;

  /// The Department list; empty (not loaded) keeps a text field.
  final List<String> departmentOptions;

  /// "Others" was picked: the doctor types the name.
  final bool departmentOther;

  /// Fields pre-filled "From your last case" (cleared when edited).
  final Set<String> remembered;
  final List<ClassificationNode> tree;
  final bool treeFailed;
  final Set<String> selected;

  /// Keys added because another one implies them (HD → CKD).
  final Set<String> implied;
  final ConsentMethod? consent;
  final String guardianName;
  final String guardianRelation;
  final String? consentPhoto;
  final List<Center> centers;
  final String? centerId;
  final bool creating;

  /// 422 field errors by key (`identifier.value`, `consent.method` …).
  final Map<String, String> errors;
  final String? message;

  /// 409 on create: the file that already has this ID.
  final PatientCard? duplicate;

  /// The doctor's own patient with this name and age: asked about before a
  /// second file is made without an ID.
  final PatientListItem? sameName;
  final String? createdId;

  /// The file was created, but the consent photo was not uploaded.
  final bool photoNotSaved;

  /// An earlier try had already made the file: what the doctor changed after
  /// it was not saved.
  final bool alreadyCreated;

  /// `age` and `gender` when read from the national ID and not edited since.
  final Set<String> fromId;

  /// Grows each time the ID fills the age, so its text field shows it.
  final int idFills;

  /// The patient's country, where the ID says none ([asksCountry]).
  final DictionaryItem? country;

  /// Grows when a draft is brought back: the text boxes are then made again,
  /// since each keeps its first value.
  final int restored;

  /// A national ID says its country; a passport, a phone and no ID do not.
  bool get asksCountry =>
      noId || phoneIsId || type.countryCode == null;

  /// The ID is the phone: it is asked for once.
  bool get phoneIsId => !noId && type.key == IdentifierType.phoneKey;

  /// No ID that belongs to one patient only, so the server can't tell that
  /// the file is there already.
  bool get hasNoUniqueId => noId || !type.unique;

  IdentifierType get type =>
      types.firstWhere((t) => t.key == typeKey, orElse: () => types.first);

  static const maxAge = 120;

  /// The largest number of months: older patients have years.
  static const maxMonths = 23;

  /// What is in the age box, typed in any digits (٥٤, ۵۴ or 54).
  int? get ageTyped => int.tryParse(NumberNormalizer.normalize(age));

  /// Full years, as the file keeps them.
  int? get ageYears {
    final typed = ageTyped;
    return typed != null && ageInMonths ? typed ~/ 12 : typed;
  }

  bool get ageValid {
    final typed = ageTyped;
    return typed != null &&
        typed >= 0 &&
        typed <= (ageInMonths ? maxMonths : maxAge);
  }

  /// Something is typed, and it is no age.
  bool get ageWrong => age.trim().isNotEmpty && !ageValid;

  /// EGYAKIN works out no eGFR in the first year of life.
  bool get isUnderOne => ageValid && ageYears == 0;

  bool get isMinor {
    final a = ageYears;
    return a != null && a < 18;
  }

  /// The rules of a phone, whichever ID type is picked.
  IdentifierType get phoneType => types.firstWhere(
    (t) => t.key == IdentifierType.phoneKey,
    orElse: () => IdentifierType.fallback.last,
  );

  /// The phone may stay empty, but the server refuses a wrong one.
  bool get phoneValid =>
      phoneIsId || phone.isEmpty || phoneType.isComplete(phone);

  bool get identityValid =>
      (noId || type.isComplete(idValue)) &&
      phoneValid &&
      lookup != LookupStatus.found &&
      name.trim().isNotEmpty &&
      ageValid &&
      gender != null;

  bool get registriesValid => selected.isNotEmpty;

  /// The ticked registry that sets the stage of [registry] itself (HD and PD
  /// make CKD G5D); null when the doctor picks the stage.
  ClassificationNode? stageSetBy(ClassificationNode registry) => tree
      .where(
        (n) =>
            selected.contains(n.key) &&
            registry.children.any((stage) => n.implies.contains(stage.key)),
      )
      .firstOrNull;

  bool get consentValid => consent != null && !guardianMissing;

  /// Under 18: a parent or guardian agrees, and the file says who.
  bool get guardianMissing =>
      isMinor &&
      (guardianName.trim().isEmpty || guardianRelation.trim().isEmpty);

  /// The first few for the page itself; the rest are in the picker's search.
  /// The chosen one is always there.
  List<Center> get shortCenters => [
    for (final (i, c) in centers.indexed)
      if (i < 4 || c.id == centerId) c,
  ];

  /// The server refuses a file without a case center.
  bool get centerValid => centerId != null;

  /// Whether leaving loses work of the doctor. An ID alone does not count
  /// (it is typed to look the patient up), nor what it filled in.
  bool get hasTyped =>
      createdId == null &&
      (name.trim().isNotEmpty ||
          (age.trim().isNotEmpty && !fromId.contains('age')) ||
          (gender != null && !fromId.contains('gender')) ||
          (born != null && !fromId.contains('age')) ||
          phone.trim().isNotEmpty ||
          selected.isNotEmpty ||
          consent != null);

  /// In the order of the screen; empty when nothing is missing.
  List<AddPatientMissing> get missing => [
    if (!noId && !type.isComplete(idValue)) AddPatientMissing.id,
    if (name.trim().isEmpty) AddPatientMissing.name,
    if (!ageValid) AddPatientMissing.age,
    if (gender == null) AddPatientMissing.sex,
    if (!phoneValid) AddPatientMissing.phone,
    if (!registriesValid) AddPatientMissing.registry,
    if (consent == null) AddPatientMissing.consent,
    if (guardianMissing) AddPatientMissing.guardian,
    if (!centerValid) AddPatientMissing.center,
  ];

  /// What holds the button of [step] on the phone. The last step creates the
  /// file, so it names everything.
  List<AddPatientMissing> missingFor(AddPatientV4Step step) => [
    for (final m in missing)
      if (switch (step) {
        AddPatientV4Step.identity => m.index < AddPatientMissing.registry.index,
        AddPatientV4Step.registries => m == AddPatientMissing.registry,
        AddPatientV4Step.consent => true,
      })
        m,
  ];

  bool get canCreate =>
      identityValid &&
      registriesValid &&
      consentValid &&
      centerValid &&
      !creating;

  AddPatientV4State copyWith({
    AddPatientV4Step? step,
    List<IdentifierType>? types,
    String? typeKey,
    String? idValue,
    bool? noId,
    LookupStatus? lookup,
    String? Function()? lookupMessage,
    PatientCard? Function()? card,
    String? phone,
    bool? phoneShared,
    String? name,
    String? age,
    bool? ageInMonths,
    DateTime? Function()? born,
    String? Function()? gender,
    String? department,
    List<String>? departmentOptions,
    bool? departmentOther,
    Set<String>? remembered,
    List<ClassificationNode>? tree,
    bool? treeFailed,
    Set<String>? selected,
    Set<String>? implied,
    ConsentMethod? Function()? consent,
    String? guardianName,
    String? guardianRelation,
    String? Function()? consentPhoto,
    List<Center>? centers,
    String? Function()? centerId,
    bool? creating,
    Map<String, String>? errors,
    String? Function()? message,
    PatientCard? Function()? duplicate,
    PatientListItem? Function()? sameName,
    String? Function()? createdId,
    bool? photoNotSaved,
    bool? alreadyCreated,
    Set<String>? fromId,
    int? idFills,
    DictionaryItem? Function()? country,
    int? restored,
  }) => AddPatientV4State(
    step: step ?? this.step,
    types: types ?? this.types,
    typeKey: typeKey ?? this.typeKey,
    idValue: idValue ?? this.idValue,
    noId: noId ?? this.noId,
    lookup: lookup ?? this.lookup,
    lookupMessage: lookupMessage == null
        ? this.lookupMessage
        : lookupMessage(),
    card: card == null ? this.card : card(),
    phone: phone ?? this.phone,
    phoneShared: phoneShared ?? this.phoneShared,
    name: name ?? this.name,
    age: age ?? this.age,
    ageInMonths: ageInMonths ?? this.ageInMonths,
    born: born == null ? this.born : born(),
    gender: gender == null ? this.gender : gender(),
    department: department ?? this.department,
    departmentOptions: departmentOptions ?? this.departmentOptions,
    departmentOther: departmentOther ?? this.departmentOther,
    remembered: remembered ?? this.remembered,
    tree: tree ?? this.tree,
    treeFailed: treeFailed ?? this.treeFailed,
    selected: selected ?? this.selected,
    implied: implied ?? this.implied,
    consent: consent == null ? this.consent : consent(),
    guardianName: guardianName ?? this.guardianName,
    guardianRelation: guardianRelation ?? this.guardianRelation,
    consentPhoto: consentPhoto == null ? this.consentPhoto : consentPhoto(),
    centers: centers ?? this.centers,
    centerId: centerId == null ? this.centerId : centerId(),
    creating: creating ?? this.creating,
    errors: errors ?? this.errors,
    message: message == null ? this.message : message(),
    duplicate: duplicate == null ? this.duplicate : duplicate(),
    sameName: sameName == null ? this.sameName : sameName(),
    createdId: createdId == null ? this.createdId : createdId(),
    photoNotSaved: photoNotSaved ?? this.photoNotSaved,
    alreadyCreated: alreadyCreated ?? this.alreadyCreated,
    fromId: fromId ?? this.fromId,
    idFills: idFills ?? this.idFills,
    country: country == null ? this.country : country(),
    restored: restored ?? this.restored,
  );
}

/// v4 add patient (spec 2.2/2.20, P2-F2): ID lookup while typing (400 ms),
/// the existing-file card, a shared-phone warning, the registry tree with
/// implied registries, consent (guardian under 18) and the case center.
class AddPatientV4Cubit extends Cubit<AddPatientV4State>
    with StopsReads<AddPatientV4State> {
  AddPatientV4Cubit(
    this._api, {
    this.debounce = const Duration(milliseconds: 400),
    Map<String, String> remembered = const {},
    this.lastCenterId,
    void Function(String event, Map<String, Object> props)? track,
    this.onTrainingRequired,
  }) : _track = track ?? ((_, __) {}),
       super(
         AddPatientV4State(
           department: remembered['department'] ?? '',
           remembered: {
             for (final e in remembered.entries)
               if (e.value.trim().isNotEmpty) e.key,
           },
         ),
       );

  final AddPatientApi _api;
  final Duration debounce;

  /// The center of the doctor's last case, chosen again for them.
  final String? lastCenterId;
  final void Function(String event, Map<String, Object> props) _track;

  /// 403 with `training` on create: open that training (P5-L8).
  final void Function(String key)? onTrainingRequired;
  Timer? _idTimer;
  Timer? _phoneTimer;
  int _lookupSeq = 0;

  /// This file's own id, the same on every try: the server makes one file.
  String _clientId = const Uuid().v4();

  /// What the first try that may have worked had sent.
  Map<String, dynamic>? _maybeSaved;

  Future<void> load() async {
    await Future.wait([
      _loadTypes(),
      loadTree(),
      loadCenters(),
      _loadOptions(),
    ]);
  }

  /// The Department list; on failure the text field stays.
  Future<void> _loadOptions() async {
    try {
      final options = await reading(_api.registrationOptions);
      if (isClosed) return;
      final departments =
          options[AddPatientApi.departmentQuestionId] ?? const <String>[];
      emit(
        state.copyWith(
          departmentOptions: departments,
          // A remembered name that is not in the list was typed under Others.
          departmentOther: _typedOutside(state.department, departments),
        ),
      );
    } catch (_) {
      // The text field stays.
    }
  }

  static bool isOthers(String option) {
    final o = option.trim().toLowerCase();
    return o == 'others' || o == 'other';
  }

  static bool _typedOutside(String value, List<String> options) =>
      options.isNotEmpty &&
      value.trim().isNotEmpty &&
      !options.any((o) => o.toLowerCase() == value.trim().toLowerCase());

  Future<void> _loadTypes() async {
    try {
      final types = IdentifierType.offered(
        await reading(_api.identifierTypes),
      );
      if (isClosed || types.isEmpty) return;
      final keep = types.any((t) => t.key == state.typeKey);
      emit(
        state.copyWith(
          types: types,
          typeKey: keep ? state.typeKey : types.first.key,
        ),
      );
    } catch (_) {
      // Fallback list stays.
    }
  }

  Future<void> loadTree() async {
    try {
      final tree = await reading(_api.classifications);
      if (isClosed) return;
      emit(
        state.copyWith(
          // Populations are suggested by rules on the file, never picked here.
          tree: tree.where((n) => n.kind != 'population').toList(),
          treeFailed: false,
        ),
      );
      // A draft brought back before the list came.
      if (_picked.isNotEmpty) _applyPicked();
    } catch (_) {
      if (!isClosed) emit(state.copyWith(treeFailed: true));
    }
  }

  /// The doctor's own centers first, then the other centers. The center of
  /// their last case is chosen for them, else their main center; without
  /// either they must choose.
  Future<void> loadCenters() async {
    final (mine, all) = await (
      reading(
        _api.myCenters,
      ).then<MyCenters?>((m) => m).catchError((_) => null),
      reading(_api.centers).catchError((_) => const <Center>[]),
    ).wait;
    if (isClosed) return;
    final main = mine?.main;
    final byId = <String, Center>{};
    // A center picked while the lists were loading stays listed.
    for (final c in [?main, ...?mine?.centers, ...state.centers, ...all]) {
      byId.putIfAbsent(c.id, () => c);
    }
    final last = byId[lastCenterId];
    final chosen = last ?? main;
    emit(
      state.copyWith(
        centers: [
          // Among the few that are listed, whatever its place was.
          ?last,
          for (final c in byId.values)
            if (c.id != last?.id) c,
        ],
        centerId: state.centerId == null && chosen != null
            ? () => chosen.id
            : null,
        remembered: state.centerId == null && last != null
            ? {...state.remembered, 'center'}
            : null,
      ),
    );
  }

  // Draft

  /// This patient's own id, also the name of its draft on the device.
  String get clientId => _clientId;

  /// What the doctor typed and chose, to go on with later. A photo is a
  /// passing file of the phone, so it is picked again.
  Map<String, dynamic> toDraft() => {
    'client_id': _clientId,
    'type': state.typeKey,
    'id': state.idValue,
    'no_id': state.noId,
    'phone': state.phone,
    'name': state.name,
    'age': state.age,
    'in_months': state.ageInMonths,
    'born': state.born?.toIso8601String(),
    'gender': state.gender,
    'from_id': state.fromId.toList(),
    'department': state.department,
    'department_other': state.departmentOther,
    'picked': _picked.toList(),
    'consent': state.consent?.name,
    'guardian_name': state.guardianName,
    'guardian_relation': state.guardianRelation,
    if (state.centers.where((c) => c.id == state.centerId).firstOrNull
        case final center?)
      'center': {
        'id': center.id,
        'name': center.name,
        'name_ar': center.nameAr,
        'governorate': center.governorate,
        'city': center.city,
        'verified': center.verified,
      },
    if (state.country case final country?)
      'country': {
        'code': country.code,
        'label': country.label,
        'label_ar': country.labelAr,
      },
  };

  /// Puts a draft of [toDraft] back; the ID is searched again.
  void bringBack(Map<String, dynamic> draft) {
    String text(String key) => draft[key]?.toString() ?? '';
    Set<String> keys(String key) => {
      if (draft[key] case final List<dynamic> list)
        for (final k in list) '$k',
    };
    if (text('client_id').isNotEmpty) _clientId = text('client_id');
    _picked
      ..clear()
      ..addAll(keys('picked'));
    final center = Center.fromJson(draft['center']);
    final type = text('type');
    emit(
      state.copyWith(
        step: AddPatientV4Step.identity,
        typeKey: state.types.any((t) => t.key == type) ? type : null,
        idValue: text('id'),
        noId: draft['no_id'] == true,
        lookup: LookupStatus.idle,
        card: () => null,
        phone: text('phone'),
        phoneShared: false,
        name: text('name'),
        age: text('age'),
        ageInMonths: draft['in_months'] == true,
        born: () => DateTime.tryParse(text('born')),
        gender: () => draft['gender'] as String?,
        fromId: keys('from_id'),
        department: text('department'),
        departmentOther: draft['department_other'] == true,
        selected: {..._picked},
        implied: const {},
        consent: () => ConsentMethod.values.asNameMap()[text('consent')],
        guardianName: text('guardian_name'),
        guardianRelation: text('guardian_relation'),
        centers: center == null
            ? null
            : [
                center,
                for (final c in state.centers)
                  if (c.id != center.id) c,
              ],
        centerId: center == null ? null : () => center.id,
        country: () => DictionaryItem.fromJson(draft['country']),
        remembered: const {},
        errors: const {},
        message: () => null,
        restored: state.restored + 1,
      ),
    );
    if (state.tree.isNotEmpty) _applyPicked();
    if (!state.noId && state.type.isComplete(state.idValue)) {
      unawaited(_lookupId(state.type, state.idValue));
    }
  }

  // Step 1

  void setType(String key) {
    _idTimer?.cancel();
    emit(
      state.copyWith(
        typeKey: key,
        idValue: '',
        lookup: LookupStatus.idle,
        card: () => null,
        phoneShared: false,
        errors: _without('identifier.value'),
      ),
    );
  }

  void setNoId(bool value) {
    _idTimer?.cancel();
    emit(
      state.copyWith(
        noId: value,
        idValue: value ? '' : state.idValue,
        lookup: LookupStatus.idle,
        card: () => null,
        phoneShared: false,
      ),
    );
  }

  void setCountry(DictionaryItem? country) =>
      emit(state.copyWith(country: () => country));

  void setId(String value) {
    // An Arabic keyboard types ٠–٩: the ID is looked up and saved in 0–9.
    final v = NumberNormalizer.latinDigits(value).trim();
    _idTimer?.cancel();
    emit(
      state.copyWith(
        idValue: v,
        lookup: LookupStatus.idle,
        card: () => null,
        phoneShared: state.phoneIsId ? false : null,
        errors: _without('identifier.value'),
      ),
    );
    _fillFromId(v);
    if (!state.type.isComplete(v)) return;
    _idTimer = Timer(debounce, () => _lookupId(state.type, v));
  }

  /// Searches again for the ID after a search that got no answer.
  Future<void> retryLookup() async {
    if (state.noId || !state.type.isComplete(state.idValue)) return;
    await _lookupId(state.type, state.idValue);
  }

  /// Birth date, age and sex from an Egyptian national ID. What the doctor typed stays;
  /// what an earlier ID filled follows the new one.
  void _fillFromId(String value) {
    if (state.typeKey != IdentifierType.nationalIdKey) return;
    final person = NationalIdPerson.parse(value);
    if (person == null) return;
    final fillAge = state.age.isEmpty || state.fromId.contains('age');
    final fillGender = state.gender == null || state.fromId.contains('gender');
    if (!fillAge && !fillGender) return;
    emit(
      state.copyWith(
        age: fillAge ? _ageText(person.born) : null,
        ageInMonths: fillAge ? person.age < 2 : null,
        born: fillAge ? () => person.born : null,
        gender: fillGender ? () => person.gender : null,
        fromId: {if (fillAge) 'age', if (fillGender) 'gender'},
        idFills: fillAge ? state.idFills + 1 : null,
        errors: fillAge ? _without('age') : null,
      ),
    );
  }

  /// The age box of a patient born on [born]: months under two years.
  static String _ageText(DateTime born) {
    final now = DateTime.now();
    final years = NationalIdPerson.fullYears(born, now);
    return years >= 2 ? '$years' : '${NationalIdPerson.fullMonths(born, now)}';
  }

  Future<void> _lookupId(IdentifierType type, String value) async {
    final seq = ++_lookupSeq;
    emit(state.copyWith(lookup: LookupStatus.checking));
    try {
      final result = await _api.lookup(
        type: type.key,
        value: value,
        country: type.countryCode ?? 'EG',
      );
      if (isClosed || seq != _lookupSeq || state.idValue != value) return;
      _track('patient_lookup', {'found': result.exists});
      if (result.exists && !type.unique) {
        // Phone as the ID: several patients may share it; warn only.
        emit(
          state.copyWith(
            lookup: LookupStatus.none,
            phoneShared: true,
            // The doctor's own patient can be opened from the warning.
            card: () => result.card,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          lookup: result.exists ? LookupStatus.found : LookupStatus.none,
          card: () => result.card,
          // This phone is on no file, whatever the one before it was.
          phoneShared: type.unique ? null : false,
        ),
      );
    } on PatientApiException catch (e) {
      if (isClosed || seq != _lookupSeq) return;
      emit(
        state.copyWith(
          lookup: e.failure == PatientApiFailure.throttled
              ? LookupStatus.throttled
              : LookupStatus.failed,
          lookupMessage: () => e.message,
        ),
      );
    } catch (_) {
      if (!isClosed && seq == _lookupSeq) {
        emit(state.copyWith(lookup: LookupStatus.failed));
      }
    }
  }

  void setPhone(String value) {
    final v = NumberNormalizer.latinDigits(value).trim();
    _phoneTimer?.cancel();
    emit(
      state.copyWith(phone: v, phoneShared: false, errors: _without('phone')),
    );
    final phoneType = state.phoneType;
    if (!phoneType.isComplete(v)) return;
    _phoneTimer = Timer(debounce, () async {
      try {
        final r = await _api.lookup(
          type: phoneType.key,
          value: v,
          country: phoneType.countryCode ?? 'EG',
        );
        if (!isClosed && state.phone == v) {
          emit(state.copyWith(phoneShared: r.exists));
        }
      } catch (_) {
        // A warning only: nothing to show when it fails.
      }
    });
  }

  void setName(String v) =>
      emit(state.copyWith(name: v, errors: _without('name')));

  /// A typed age stands for itself: the date of birth that gave another one
  /// is taken off.
  void setAge(String v) => emit(
    state.copyWith(
      age: v.trim(),
      born: () => null,
      fromId: {...state.fromId}..remove('age'),
      errors: _without('age'),
    ),
  );

  void setAgeInMonths(bool months) {
    if (months == state.ageInMonths) return;
    emit(
      state.copyWith(
        ageInMonths: months,
        // 2 years are no 2 months: the number is typed again.
        age: '',
        born: () => null,
        fromId: {...state.fromId}..remove('age'),
        idFills: state.idFills + 1,
        errors: _without('age'),
      ),
    );
  }

  /// The age the doctor typed, when a date of birth of [day] gives one more
  /// than a year away: asked about before the date replaces it. What the ID or
  /// an earlier date filled is not typed.
  bool isFarFromTypedAge(DateTime day) {
    final s = state;
    final typed = s.ageYears;
    if (typed == null || !s.ageValid || s.born != null) return false;
    if (s.fromId.contains('age')) return false;
    return (NationalIdPerson.fullYears(day, DateTime.now()) - typed).abs() > 1;
  }

  /// The date of birth gives the age.
  void setBorn(DateTime day) => emit(
    state.copyWith(
      born: () => day,
      age: _ageText(day),
      ageInMonths: NationalIdPerson.fullYears(day, DateTime.now()) < 2,
      fromId: {...state.fromId}..remove('age'),
      idFills: state.idFills + 1,
      errors: _without('age'),
    ),
  );
  void setGender(String v) => emit(
    state.copyWith(
      gender: () => v,
      fromId: {...state.fromId}..remove('gender'),
    ),
  );
  void setDepartment(String v) => emit(
    state.copyWith(
      department: v,
      remembered: {...state.remembered}..remove('department'),
    ),
  );

  /// A Department option; "Others" opens the text field for the name.
  void pickDepartment(String option) => emit(
    state.copyWith(
      department: isOthers(option) ? '' : option,
      departmentOther: isOthers(option),
      remembered: {...state.remembered}..remove('department'),
    ),
  );

  // Step 2

  /// The node and its parent, wherever it sits in the tree.
  (ClassificationNode, ClassificationNode?)? _find(String key) {
    for (final n in state.tree) {
      if (n.key == key) return (n, null);
      for (final c in n.children) {
        if (c.key == key) return (c, n);
      }
    }
    return null;
  }

  /// The keys to send on create: the server opens what a registry implies
  /// (HD → CKD + G5D) by itself and refuses them twice, so those are left
  /// out; registries go before their stages.
  List<String> _createKeys(AddPatientV4State s) {
    final byServer = <String>{
      for (final k in s.selected)
        if (!s.implied.contains(k)) ...?_find(k)?.$1.implies,
    };
    final keys = [
      for (final k in s.selected)
        if (!(s.implied.contains(k) && byServer.contains(k))) k,
    ];
    bool isStage(String k) => _find(k)?.$2 != null;
    return [...keys.where((k) => !isStage(k)), ...keys.where(isStage)];
  }

  /// What the doctor ticked. The rest of `selected` is worked out from it,
  /// so a registry taken off takes back all it had added.
  final Set<String> _picked = {};

  /// What the server opens with the ticked registries by itself.
  Set<String> _impliedByPicked() => {
    for (final k in _picked) ...?_find(k)?.$1.implies,
  };

  void toggleClassification(String key) {
    final hit = _find(key);
    if (hit == null) return;
    final (node, parent) = hit;
    // Dialysis sets the stage: no other one beside it.
    if (parent != null && state.stageSetBy(parent) != null) return;
    if (_picked.remove(key)) {
      _picked.removeAll(node.children.map((c) => c.key));
    } else if (!state.selected.contains(key)) {
      if (parent != null) {
        // One stage per registry: picking a stage picks its registry too.
        _picked
          ..removeAll(parent.children.map((c) => c.key))
          ..add(parent.key);
      }
      _picked.add(key);
    }
    _applyPicked();
  }

  void _applyPicked() {
    final implied = _impliedByPicked();
    // A stage picked before dialysis was ticked waits behind G5D, and is back
    // when dialysis is taken off.
    final selected = {
      for (final k in _picked)
        if (!(_find(k)?.$2?.children ?? const []).any(
          (s) => s.key != k && implied.contains(s.key),
        ))
          k,
    };
    emit(
      state.copyWith(
        selected: {...selected, ...implied},
        implied: implied.difference(selected),
      ),
    );
  }

  // Step 3

  void setConsent(ConsentMethod m) => emit(
    state.copyWith(
      consent: () => m,
      consentPhoto: m == ConsentMethod.verbal ? () => null : null,
      errors: _without('consent.method'),
    ),
  );
  void setGuardianName(String v) => emit(state.copyWith(guardianName: v));
  void setGuardianRelation(String v) =>
      emit(state.copyWith(guardianRelation: v));
  void setConsentPhoto(String? path) =>
      emit(state.copyWith(consentPhoto: () => path));
  void setCenter(String? id) => emit(
    state.copyWith(
      centerId: () => id,
      remembered: {...state.remembered}..remove('center'),
      errors: _without('center_id'),
    ),
  );

  /// A center found or requested in the picker: listed (once) and chosen.
  void pickCenter(Center center) => emit(
    state.copyWith(
      centers: [
        center,
        for (final c in state.centers)
          if (c.id != center.id) c,
      ],
      centerId: () => center.id,
      remembered: {...state.remembered}..remove('center'),
      errors: _without('center_id'),
    ),
  );

  // Steps

  void goTo(AddPatientV4Step step) => emit(state.copyWith(step: step));

  bool next() {
    final ok = switch (state.step) {
      AddPatientV4Step.identity => state.identityValid,
      AddPatientV4Step.registries => state.registriesValid,
      AddPatientV4Step.consent => state.consentValid,
    };
    if (!ok) return false;
    final i = state.step.index;
    if (i < AddPatientV4Step.values.length - 1) {
      emit(state.copyWith(step: AddPatientV4Step.values[i + 1]));
    }
    return true;
  }

  void back() {
    final i = state.step.index;
    if (i > 0) emit(state.copyWith(step: AddPatientV4Step.values[i - 1]));
  }

  Map<String, dynamic> get requestBody {
    final s = state;
    return {
      if (!s.noId)
        'identifier': {
          'type': s.type.key,
          'value': s.idValue,
          'country': s.type.countryCode ?? 'EG',
        },
      'name': s.name.trim(),
      'age': s.ageYears,
      if (s.born case final born?) 'date_of_birth': DayFirstDate.stored(born),
      'gender': s.gender,
      if (s.phone.isNotEmpty && !s.phoneIsId) 'phone': s.phone,
      if (s.asksCountry && s.country != null) 'country': s.country!.code,
      if (s.department.trim().isNotEmpty) 'department': s.department.trim(),
      'center_id': s.centerId,
      'classifications': [
        for (final k in _createKeys(s)) {'classification_key': k},
      ],
      'consent': {
        'method': s.consent?.name,
        'given_by': s.isMinor ? 'guardian' : 'patient',
        if (s.isMinor) 'guardian_name': s.guardianName.trim(),
        if (s.isMinor) 'guardian_relation': s.guardianRelation.trim(),
      },
    };
  }

  /// Creates the file; on 409 shows the existing file's card. Without an ID
  /// of their own a patient the doctor already has is asked about first;
  /// [another] is the answer that this one is somebody else.
  Future<void> create({bool another = false}) async {
    if (!state.canCreate) return;
    // The search for this ID got no answer: it is asked again now.
    if (!state.noId &&
        const {
          LookupStatus.failed,
          LookupStatus.checking,
          LookupStatus.idle,
        }.contains(state.lookup)) {
      _idTimer?.cancel();
      emit(state.copyWith(creating: true));
      await _lookupId(state.type, state.idValue);
      if (isClosed) return;
      if (state.lookup == LookupStatus.found) {
        emit(
          state.copyWith(creating: false, step: AddPatientV4Step.identity),
        );
        return;
      }
    }
    emit(
      state.copyWith(
        creating: true,
        errors: const {},
        message: () => null,
        duplicate: () => null,
        sameName: () => null,
      ),
    );
    if (state.hasNoUniqueId && !another) {
      final same = await _ownWithSameName();
      if (isClosed) return;
      if (same != null) {
        emit(state.copyWith(creating: false, sameName: () => same));
        return;
      }
    }
    final body = requestBody;
    final earlier = _maybeSaved?['identifier'];
    final now = body['identifier'];
    if (earlier is Map && now is Map && earlier['value'] != now['value']) {
      // Another ID is another patient, not the same create again.
      _newFile();
    }
    try {
      final created = await _api.create({...body, 'client_id': _clientId});
      final id = created.id;
      // The file exists either way; the doctor is told when the photo failed.
      final photoSaved = await uploadConsentPhoto(id);
      if (!isClosed) {
        emit(
          state.copyWith(
            creating: false,
            createdId: () => id,
            photoNotSaved: !photoSaved,
            alreadyCreated: created.existed,
          ),
        );
      }
    } on PatientApiException catch (e) {
      if (isClosed) return;
      switch (e.failure) {
        case PatientApiFailure.duplicate:
          emit(
            state.copyWith(
              creating: false,
              duplicate: () => e.card,
              step: AddPatientV4Step.identity,
            ),
          );
        case PatientApiFailure.invalid:
          final errors = {
            for (final entry in e.errors.entries)
              if (entry.value.isNotEmpty) entry.key: entry.value.first,
          };
          emit(
            state.copyWith(
              creating: false,
              errors: errors,
              message: () => e.message,
              step: _stepFor(errors.keys),
            ),
          );
        default:
          switch (e.failure) {
            case PatientApiFailure.offline || PatientApiFailure.failed:
              _maybeSaved ??= body;
            case PatientApiFailure.notFound:
              // Made by an earlier try and deleted since: the next is new.
              _newFile();
            default:
          }
          emit(
            state.copyWith(
              creating: false,
              // Without an ID nothing else tells the doctor about the file.
              message: () => state.noId && e.unanswered
                  ? maybeCreatedMessage
                  : switch (e.failure) {
                      PatientApiFailure.offline => 'Saving needs internet',
                      PatientApiFailure.signedOut =>
                        'Your sign-in has ended. Sign in again.',
                      _ => e.message ?? "Couldn't save. Try again.",
                    },
            ),
          );
          final training = e.training;
          if (e.failure == PatientApiFailure.forbidden && training != null) {
            onTrainingRequired?.call(training);
          }
      }
    } catch (_) {
      _maybeSaved ??= body;
      if (!isClosed) {
        emit(
          state.copyWith(
            creating: false,
            message: () => "Couldn't save. Try again.",
          ),
        );
      }
    }
  }

  /// The doctor's own patient with this name and (within a year) this age;
  /// null when there is none or the search got no answer.
  Future<PatientListItem?> _ownWithSameName() async {
    final name = _plainName(state.name);
    final age = state.ageYears;
    try {
      final own = await _api.ownPatients(state.name.trim());
      return own
          .where(
            (p) =>
                p.isOwner &&
                p.name != null &&
                _plainName(p.name!) == name &&
                (p.age == null || age == null || (p.age! - age).abs() <= 1),
          )
          .firstOrNull;
    } catch (_) {
      return null;
    }
  }

  /// A name as it is compared: one case, one space, and the letters that
  /// are typed either way in Arabic (أحمد and احمد) made one.
  static String _plainName(String name) => name
      .trim()
      .toLowerCase()
      .replaceAll(RegExp('[\u064B-\u0652\u0640]'), '')
      .replaceAll(RegExp('[\u0623\u0625\u0622]'), '\u0627')
      .replaceAll('\u0649', '\u064A')
      .replaceAll('\u0629', '\u0647')
      .replaceAll(RegExp(r'\s+'), ' ');

  void clearSameName() => emit(state.copyWith(sameName: () => null));

  void _newFile() {
    _clientId = const Uuid().v4();
    _maybeSaved = null;
  }

  /// Uploads the picked consent photo to the file [id]; false when it
  /// failed. Also the retry, which can run after this cubit is closed.
  Future<bool> uploadConsentPhoto(String id) async {
    final photo = state.consentPhoto;
    if (photo == null) return true;
    try {
      await _api.uploadConsent(
        id,
        fields: {
          'kind': 'registry',
          'method': 'written',
          'given_by': state.isMinor ? 'guardian' : 'patient',
          // Required by the server under 18.
          if (state.isMinor) 'guardian_name': state.guardianName.trim(),
          if (state.isMinor) 'guardian_relation': state.guardianRelation.trim(),
        },
        filePath: photo,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  void clearDuplicate() => emit(state.copyWith(duplicate: () => null));

  /// The doctor chose to open the file that already has this ID.
  void openedExisting() => _track('existing_file_opened', const {});

  static AddPatientV4Step _stepFor(Iterable<String> keys) {
    for (final k in keys) {
      if (k.startsWith('identifier') ||
          const {
            'name',
            'age',
            'date_of_birth',
            'gender',
            'phone',
            'department',
          }.contains(k)) {
        return AddPatientV4Step.identity;
      }
    }
    for (final k in keys) {
      if (k.startsWith('classifications')) return AddPatientV4Step.registries;
    }
    return AddPatientV4Step.consent;
  }

  Map<String, String> _without(String key) => state.errors.containsKey(key)
      ? ({...state.errors}..remove(key))
      : state.errors;

  @override
  Future<void> close() {
    _idTimer?.cancel();
    _phoneTimer?.cancel();
    return super.close();
  }
}
