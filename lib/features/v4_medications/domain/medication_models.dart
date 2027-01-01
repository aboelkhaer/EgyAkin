// Shapes of the v4 medicines (P4-L3: `/patients/{id}/medications`,
// `/medication-options`) and drug directory (P4-L2: `/drugs`,
// `/drugs/generics/{id}`). Read leniently: a field the admin hides is
// simply absent.

import '../../v4_completeness/domain/completeness.dart' show ReviewWarning;

num? _num(dynamic v) => v is num ? v : num.tryParse('${v ?? ''}');

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

DateTime? _date(dynamic v) => DateTime.tryParse('${v ?? ''}');

List<T> _list<T>(dynamic raw, T? Function(dynamic) read) =>
    raw is List ? raw.map(read).whereType<T>().toList() : <T>[];

dynamic _data(dynamic body) => body is Map ? body['data'] : null;

String _day(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// The name with its strength, once: a directory name often holds it already
/// ("CIDOPHAGE 1000MG 20 F.C. TABS", "1000 mg").
String medicineTitle(String name, String? strength) {
  if (strength == null) return name;
  // "1000 mg" and "1000MG" are one.
  String plain(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'(?<=[0-9])\s+(?=[a-z])'), '').trim();
  final said = RegExp(
    '(?<![0-9.,])${RegExp.escape(plain(strength))}(?![0-9a-z])',
  ).hasMatch(plain(name));
  return said ? name : '$name $strength';
}

/// Whether [dose] can be a dose: it starts with a number, a part ("1/2") or a
/// range ("5-10"). The server also knows the units that may follow.
bool isDoseText(String dose) =>
    RegExp(r'^\s*[0-9\u0660-\u0669\u06F0-\u06F9½¼¾]').hasMatch(dose);

/// Where the medicine is taken. Order is the order of the cards.
enum MedicationSetting {
  current('current'),
  inHospital('in_hospital'),
  icu('icu'),
  discharge('discharge');

  const MedicationSetting(this.value);

  final String value;

  static MedicationSetting? parse(dynamic raw) {
    for (final s in values) {
      if (s.value == raw) return s;
    }
    return null;
  }
}

class Medication {
  const Medication({
    required this.id,
    required this.setting,
    required this.name,
    this.drugId,
    this.genericId,
    this.strength,
    this.form,
    this.route,
    this.dose,
    this.doseUnit,
    this.frequency,
    this.startDate,
    this.endDate,
    this.ongoing = false,
    this.stoppedUndated = false,
    this.indicationCode,
    this.indicationLabel,
    this.indicationText,
    this.adherence,
    this.stopReason,
    this.source,
    this.enteredBy,
    this.episodeId,
    this.locked = false,
  });

  final String id;
  final MedicationSetting setting;

  /// `name_text`: the product's name, or free text.
  final String name;
  final String? drugId;
  final String? genericId;
  final String? strength;
  final String? form;
  final String? route;
  final String? dose;
  final String? doseUnit;
  final String? frequency;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool ongoing;

  final String? indicationCode;

  /// What [indicationCode] stands for.
  final String? indicationLabel;
  final String? indicationText;
  final String? adherence;
  final String? stopReason;
  final String? source;
  final String? enteredBy;

  /// `patient_classification_id`; null at patient level.
  final String? episodeId;

  /// Not taken any more, and nobody knows since when.
  final bool stoppedUndated;

  /// A discharge medicine of a submitted case: this doctor can't change it.
  final bool locked;

  /// Still taken, as the server counts it: one that ends today is stopped, one
  /// that ends later is not yet.
  bool get isActive {
    final end = endDate;
    if (stoppedUndated) return false;
    if (end == null) return stopReason == null;
    final today = DateTime.now();
    return end.isAfter(DateTime(today.year, today.month, today.day));
  }

  String get title => medicineTitle(name, strength);

  /// The doctor's own words first, then the name of the code.
  String? get indication => indicationText ?? indicationLabel ?? indicationCode;

  static Medication? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final setting = MedicationSetting.parse(raw['setting']);
    final name = _str(raw['name_text']) ?? _str(raw['name']);
    if (id == null || setting == null || name == null) return null;
    final by = raw['entered_by'];
    return Medication(
      id: id,
      setting: setting,
      name: name,
      drugId: _str(raw['drug_id']),
      genericId: _str(raw['generic_id']),
      strength: _str(raw['strength']),
      form: _str(raw['form']),
      route: _str(raw['route']),
      dose: _str(raw['dose']),
      doseUnit: _str(raw['dose_unit']),
      frequency: _str(raw['frequency']),
      startDate: _date(raw['start_date']),
      endDate: _date(raw['end_date']),
      ongoing: raw['ongoing'] == true,
      stoppedUndated: raw['stopped_undated'] == true,
      indicationCode: _str(raw['indication_icd10']),
      indicationLabel: _str(raw['indication_label']),
      indicationText: _str(raw['indication_text']),
      adherence: _str(raw['adherence']),
      stopReason: _str(raw['stop_reason']),
      source: _str(raw['source']),
      enteredBy: by is Map ? _str(by['name']) : _str(by),
      episodeId: _str(raw['patient_classification_id']),
      locked: raw['locked'] == true,
    );
  }

  static Medication? fromResponse(dynamic body) => fromJson(_data(body));

  static List<Medication> listFromResponse(dynamic body) =>
      _list(_data(body), fromJson);
}

/// A medicine taken off the list because it was added by mistake.
class RemovedMedicine {
  const RemovedMedicine({
    required this.name,
    this.strength,
    this.setting,
    this.by,
    this.at,
  });

  final String name;
  final String? strength;
  final MedicationSetting? setting;
  final String? by;
  final DateTime? at;

  String get title => medicineTitle(name, strength);

  static RemovedMedicine? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final name = _str(raw['name_text']);
    if (name == null) return null;
    final by = raw['removed_by'];
    return RemovedMedicine(
      name: name,
      strength: _str(raw['strength']),
      setting: MedicationSetting.parse(raw['setting']),
      by: by is Map ? _str(by['name']) : null,
      at: _date(raw['removed_at'])?.toLocal(),
    );
  }
}

/// `GET v4/patients/{id}/medications`.
class MedicationList {
  const MedicationList(
    this.items, {
    this.removed = const [],
    this.canRemove = false,
    this.dischargeClosed = false,
    this.alerts = const [],
  });

  final List<Medication> items;

  /// What the rules say about medicines of this list, by their ids.
  final List<ReviewWarning> alerts;

  /// Newest first.
  final List<RemovedMedicine> removed;

  /// The doctor of the case (or an administrator).
  final bool canRemove;

  /// The case was submitted: nothing can be added to the discharge list.
  final bool dischargeClosed;

  factory MedicationList.fromResponse(dynamic body) => MedicationList(
    Medication.listFromResponse(body),
    removed: _list(
      body is Map ? body['removed'] : null,
      RemovedMedicine.fromJson,
    ),
    canRemove: body is Map && body['can_remove'] == true,
    dischargeClosed: body is Map && body['discharge_closed'] == true,
    alerts: _list(
      body is Map ? body['alerts'] : null,
      ReviewWarning.fromJson,
    ),
  );
}

/// `POST …/medications/copy`.
class CopiedMedicines {
  const CopiedMedicines({this.added = const [], this.skipped = const []});

  final List<Medication> added;

  /// Names that were in the other list already.
  final List<String> skipped;

  factory CopiedMedicines.fromResponse(dynamic body) => CopiedMedicines(
    added: Medication.listFromResponse(body),
    skipped: _list(body is Map ? body['skipped'] : null, _str),
  );
}

/// The server's reason when a medicine is still taken in the same list (409).
const medicineAlreadyListed = 'medicine_already_listed';

/// What the editor sends (POST, or PUT for an edit).
class MedicationDraft {
  const MedicationDraft({
    required this.setting,
    required this.name,
    this.drugId,
    this.genericId,
    this.strength,
    this.form,
    this.route,
    this.dose,
    this.doseUnit,
    this.frequency,
    this.startDate,
    this.endDate,
    this.ongoing = true,
    this.indicationCode,
    this.indicationText,
    this.adherence,
    this.episodeId,
    this.addAnyway = false,
    this.stoppedUndated = false,
  });

  final MedicationSetting setting;
  final String name;
  final String? drugId;
  final String? genericId;
  final String? strength;
  final String? form;
  final String? route;
  final String? dose;
  final String? doseUnit;
  final String? frequency;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool ongoing;
  final String? indicationCode;
  final String? indicationText;
  final String? adherence;

  /// `patient_classification_id`; null for current/home medicines.
  final String? episodeId;

  /// The doctor was told that it is in the list already.
  final bool addAnyway;
  final bool stoppedUndated;

  factory MedicationDraft.of(Medication m) => MedicationDraft(
    setting: m.setting,
    name: m.name,
    drugId: m.drugId,
    genericId: m.genericId,
    strength: m.strength,
    form: m.form,
    route: m.route,
    dose: m.dose,
    doseUnit: m.doseUnit,
    frequency: m.frequency,
    startDate: m.startDate,
    endDate: m.endDate,
    ongoing: m.ongoing,
    indicationCode: m.indicationCode,
    indicationText: m.indicationText,
    adherence: m.adherence,
    episodeId: m.episodeId,
    stoppedUndated: m.stoppedUndated,
  );

  Map<String, dynamic> toJson() => {
    'setting': setting.value,
    'name_text': name,
    'drug_id': drugId,
    'generic_id': genericId,
    'strength': strength,
    'form': form,
    'route': route,
    'dose': dose,
    'dose_unit': doseUnit,
    'frequency': frequency,
    'start_date': startDate == null ? null : _day(startDate!),
    'end_date': ongoing || endDate == null ? null : _day(endDate!),
    'ongoing': ongoing,
    'stopped_undated':
        stoppedUndated && !ongoing && endDate == null,
    'indication_icd10': indicationCode,
    'indication_text': indicationText,
    'adherence': adherence,
    'patient_classification_id': episodeId,
    if (addAnyway) 'add_anyway': true,
  };

  /// What `…/medications/check` reads.
  Map<String, dynamic> toCheckJson({String? medicationId}) => {
    'medication_id': ?medicationId,
    'name_text': name,
    'drug_id': ?drugId,
    'generic_id': ?genericId,
    'form': ?form,
    'route': ?route,
    'start_date': ?(startDate == null ? null : _day(startDate!)),
  };
}

class MedicationOption {
  const MedicationOption({
    required this.value,
    required this.label,
    this.labelAr,
    this.registry,
  });

  final String value;
  final String label;
  final String? labelAr;

  /// Offered only while this registry (`hd`) is open.
  final String? registry;

  String labelFor(String lang) =>
      lang == 'ar' && labelAr != null ? labelAr! : label;

  static MedicationOption? fromJson(dynamic raw) {
    if (raw is String) return MedicationOption(value: raw, label: raw);
    if (raw is! Map) return null;
    final value = _str(raw['value']);
    if (value == null) return null;
    return MedicationOption(
      value: value,
      label: _str(raw['label_en']) ?? _str(raw['label']) ?? value,
      labelAr: _str(raw['label_ar']),
      registry: _str(raw['registry']),
    );
  }
}

/// `GET v4/medication-options`, grouped by type. Accepts a map of lists
/// or a flat list whose rows carry `type`.
class MedicationOptions {
  const MedicationOptions(this.byType);

  /// The option [value] stands for, by value or label ("Tablet" is
  /// `tablet`); null when the list does not have it.
  static MedicationOption? find(List<MedicationOption> list, String? value) {
    final v = value?.trim().toLowerCase();
    if (v == null || v.isEmpty) return null;
    for (final o in list) {
      if (o.value.toLowerCase() == v) return o;
    }
    for (final o in list) {
      if (o.label.toLowerCase() == v || o.labelAr?.toLowerCase() == v) {
        return o;
      }
    }
    return null;
  }

  /// What the server takes for a field with this [list]: an option's
  /// value, the text [stored] on the row already (v3 rows), or the chosen
  /// directory drug's [own] value. Anything else is left out, else the whole
  /// save is refused.
  static String? allowed(
    List<MedicationOption> list,
    String? value, {
    String? stored,
    String? own,
  }) => list.isEmpty || value == null || value == stored
      ? value
      : find(list, value)?.value ?? (value == own ? value : null);

  final Map<String, List<MedicationOption>> byType;

  static const empty = MedicationOptions({});

  List<MedicationOption> of(String type) => byType[type] ?? const [];

  List<MedicationOption> get routes => of('routes');
  List<MedicationOption> get frequencies => of('frequencies');

  /// The frequency that ends on the day it starts.
  static const singleDose = 'single_dose';

  /// The frequencies that fit a patient with these open [registries], and the
  /// one chosen before.
  List<MedicationOption> frequenciesFor(
    Set<String> registries, {
    String? chosen,
  }) => [
    for (final o in frequencies)
      if (o.registry == null ||
          registries.contains(o.registry) ||
          o.value == chosen)
        o,
  ];
  List<MedicationOption> get forms => of('forms');
  List<MedicationOption> get doseUnits => of('dose_units');
  List<MedicationOption> get adherence => of('adherence');
  List<MedicationOption> get stopReasons => of('stop_reasons');

  /// Label of [value] in [type], else the value itself.
  String label(String type, String? value, String lang) {
    if (value == null) return '';
    for (final o in of(type)) {
      if (o.value == value) return o.labelFor(lang);
    }
    // A code the list doesn't have ("course_completed") is still words.
    if (!value.contains('_')) return value;
    final words = value.replaceAll('_', ' ').trim();
    return words.isEmpty ? words : words[0].toUpperCase() + words.substring(1);
  }

  static const _plural = {
    'route': 'routes',
    'frequency': 'frequencies',
    'form': 'forms',
    'dose_unit': 'dose_units',
    'stop_reason': 'stop_reasons',
  };

  factory MedicationOptions.fromResponse(dynamic body) {
    final data = _data(body);
    final out = <String, List<MedicationOption>>{};
    if (data is Map) {
      for (final e in data.entries) {
        final key = _plural['${e.key}'] ?? '${e.key}';
        out[key] = _list(e.value, MedicationOption.fromJson);
      }
    } else if (data is List) {
      for (final row in data) {
        if (row is! Map) continue;
        final type = _str(row['type']);
        final o = MedicationOption.fromJson(row);
        if (type == null || o == null) continue;
        (out[_plural[type] ?? type] ??= []).add(o);
      }
    }
    return MedicationOptions(out);
  }
}

// Drug directory (P4-L2)

class DrugProduct {
  const DrugProduct({
    required this.id,
    this.genericId,
    this.tradeNameEn,
    this.tradeNameAr,
    this.strength,
    this.form,
    this.route,
    this.drugClass,
    this.pending = false,
    this.isMine = false,
    this.manufacturer,
    this.brand,
    this.brandAr,
    this.formLabel,
    this.routeLabel,
    this.available = true,
  });

  final String id;
  final String? genericId;

  /// The whole line of the list, "CONCOR 5 MG 30 F.C. TABS."; [brand] is the
  /// name in it.
  final String? tradeNameEn;
  final String? tradeNameAr;
  final String? strength;
  final String? form;
  final String? route;
  final String? drugClass;

  /// Added by a doctor, waiting for admin review.
  final bool pending;
  final bool isMine;
  final String? manufacturer;
  final String? brand;

  /// Only one that a person wrote.
  final String? brandAr;

  /// What [form] and [route] are called, in the app's language.
  final String? formLabel;
  final String? routeLabel;

  /// False: hard to find in pharmacies now.
  final bool available;

  String nameFor(String lang) {
    final english = brand ?? tradeNameEn;
    final arabic = brand == null ? tradeNameAr : brandAr;
    return (lang == 'ar' ? arabic ?? english : english ?? arabic) ?? '';
  }

  /// "Concor 5 mg".
  String titleFor(String lang) => medicineTitle(nameFor(lang), strength);

  static DrugProduct? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    if (id == null) return null;
    return DrugProduct(
      id: id,
      genericId: _str(raw['generic_id']),
      tradeNameEn: _str(raw['trade_name_en']),
      tradeNameAr: _str(raw['trade_name_ar']),
      strength: _str(raw['strength']),
      form: _str(raw['form']),
      route: _str(raw['route']),
      drugClass: _str(raw['drug_class']),
      pending: raw['status'] == 'pending',
      isMine: raw['is_mine'] == true,
      manufacturer: _str(raw['manufacturer']),
      brand: _str(raw['brand']),
      brandAr: _str(raw['brand_ar']),
      formLabel: _str(raw['form_label']),
      routeLabel: _str(raw['route_label']),
      available: raw['available'] != false,
    );
  }

  static DrugProduct? fromResponse(dynamic body) => fromJson(_data(body));
}

class DrugGeneric {
  const DrugGeneric({
    required this.id,
    required this.name,
    this.nameAr,
    this.drugClass,
    this.ingredients = const [],
    this.products = const [],
    this.productsCount = 0,
  });

  final String id;
  final String name;
  final String? nameAr;
  final String? drugClass;
  final List<String> ingredients;
  final List<DrugProduct> products;
  final int productsCount;

  String nameFor(String lang) =>
      lang == 'ar' && nameAr != null ? nameAr! : name;

  static DrugGeneric? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final name = _str(raw['name']);
    if (id == null || name == null) return null;
    final products = _list(raw['products'], DrugProduct.fromJson);
    return DrugGeneric(
      id: id,
      name: name,
      nameAr: _str(raw['name_ar']),
      drugClass: _str(raw['drug_class']),
      ingredients: _list(
        raw['ingredients'],
        (i) => i is Map ? _str(i['name']) : _str(i),
      ),
      products: products,
      productsCount: _num(raw['products_count'])?.toInt() ?? products.length,
    );
  }
}

class DrugSearchResult {
  const DrugSearchResult({
    this.generics = const [],
    this.unlinked = const [],
    this.hasMore = false,
    this.page = 1,
    this.corrected,
  });

  final List<DrugGeneric> generics;

  /// The doctor's own drugs with no generic yet (page 1 only).
  final List<DrugProduct> unlinked;
  final bool hasMore;
  final int page;

  /// The name searched instead of the one typed, which nothing carries.
  final String? corrected;

  bool get isEmpty => generics.isEmpty && unlinked.isEmpty;

  factory DrugSearchResult.fromResponse(dynamic body) {
    final meta = body is Map ? body['meta'] : null;
    final page = meta is Map ? _num(meta['current_page'])?.toInt() ?? 1 : 1;
    final last = meta is Map ? _num(meta['last_page'])?.toInt() ?? 1 : 1;
    return DrugSearchResult(
      generics: _list(_data(body), DrugGeneric.fromJson),
      unlinked: _list(
        body is Map ? body['unlinked_products'] : null,
        DrugProduct.fromJson,
      ),
      hasMore: page < last,
      page: page,
      corrected: meta is Map ? _str(meta['corrected_search']) : null,
    );
  }
}

/// A patient number on the drug card (eGFR CKD-EPI, CrCl Cockcroft-Gault).
class DrugPatientValue {
  const DrugPatientValue({
    required this.value,
    this.unit,
    this.method,
    this.creatinine,
    this.creatinineDate,
    this.weightKg,
    this.weightDate,
  });

  final num value;
  final String? unit;
  final String? method;
  final num? creatinine;
  final DateTime? creatinineDate;
  final num? weightKg;
  final DateTime? weightDate;

  static DrugPatientValue? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final value = _num(raw['value']);
    if (value == null) return null;
    return DrugPatientValue(
      value: value,
      unit: _str(raw['unit']),
      method: _str(raw['method']),
      creatinine: _num(raw['creatinine']),
      creatinineDate: _date(raw['creatinine_date']),
      weightKg: _num(raw['weight_kg']),
      weightDate: _date(raw['weight_date']),
    );
  }
}

/// `GET v4/drugs/generics/{id}?patient_id=`.
class DrugCardData {
  const DrugCardData({
    required this.generic,
    this.forms = const [],
    this.strengths = const [],
    this.routes = const [],
    this.referenceEn,
    this.referenceAr,
    this.referenceUrl,
    this.referenceQuote,
    this.referenceSource,
    this.referenceNote,
    this.kidneyNote,
    this.doseNote,
    this.egfr,
    this.crcl,
    this.visibleFields,
  });

  final DrugGeneric generic;
  final List<String> forms;
  final List<String> strengths;
  final List<String> routes;
  final String? referenceEn;
  final String? referenceAr;
  final String? referenceUrl;

  /// The label's own words, and the line that names the label.
  final String? referenceQuote;
  final String? referenceSource;

  /// "Quoted from the official label. Not reviewed by a doctor yet."
  final String? referenceNote;

  /// Why the eGFR can't be trusted, or isn't there (AKI, pregnancy).
  final String? kidneyNote;

  /// Doses are not to be worked out from a changing creatinine.
  final String? doseNote;
  final DrugPatientValue? egfr;
  final DrugPatientValue? crcl;

  /// `meta.visible_fields`; null when the server doesn't send it.
  final Set<String>? visibleFields;

  bool get hasReference => referenceEn != null || referenceAr != null;

  String? referenceFor(String lang) {
    final en = referenceQuote ?? referenceEn;
    return lang == 'ar' ? referenceAr ?? en : en ?? referenceAr;
  }

  bool shows(String field) => visibleFields?.contains(field) ?? true;

  factory DrugCardData.fromResponse(dynamic body) {
    final data = _data(body);
    final generic = DrugGeneric.fromJson(data);
    if (data is! Map || generic == null) {
      throw const FormatException('drug card without data');
    }
    final ref = data['renal_reference'];
    final patient = data['patient'];
    final meta = body is Map ? body['meta'] : null;
    final visible = meta is Map ? meta['visible_fields'] : null;
    return DrugCardData(
      generic: generic,
      forms: _list(data['forms'], _str),
      strengths: _list(data['strengths'], _str),
      routes: _list(data['routes'], _str),
      referenceEn: ref is Map ? _str(ref['text_en']) : null,
      referenceAr: ref is Map ? _str(ref['text_ar']) : null,
      referenceUrl: ref is Map ? _str(ref['url']) : null,
      referenceQuote: ref is Map ? _str(ref['quote']) : null,
      referenceSource: ref is Map ? _str(ref['source']) : null,
      referenceNote: ref is Map ? _str(ref['note']) : null,
      kidneyNote: patient is Map ? _str(patient['note']) : null,
      doseNote: patient is Map ? _str(patient['dose_note']) : null,
      egfr: patient is Map ? DrugPatientValue.fromJson(patient['egfr']) : null,
      crcl: patient is Map
          ? DrugPatientValue.fromJson(patient['crcl_cg'])
          : null,
      visibleFields: visible is List ? visible.map((e) => '$e').toSet() : null,
    );
  }
}
