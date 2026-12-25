// Discharge templates (Phase 4 task 25, spec 4.8). Assumed shape:
// `GET v4/treatment-templates` → `data: [{id, name, shared, registry:
// {name}|null, note_text, source_note, items: [medication rows as the P4-L3 POST body],
// uses_count}]`. `POST {name, items, include_note}`, `PUT /{id} {name,
// items}`, `DELETE /{id}`, `POST v4/patients/{id}/treatment-templates/
// {t}/apply` → `data: [medications added]`.

import 'medication_models.dart';

num? _num(dynamic v) => v is num ? v : num.tryParse('${v ?? ''}');

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

class TreatmentTemplate {
  const TreatmentTemplate({
    required this.id,
    required this.name,
    this.shared = false,
    this.registryName,
    this.noteText,
    this.sourceNote,
    this.items = const [],
    this.usesCount = 0,
  });

  final String id;
  final String name;

  /// Made by the admin for everyone (read-only here).
  final bool shared;
  final String? registryName;
  final String? noteText;

  /// A shared template's own words, in the app's language, to read before
  /// adding: who reviewed it on the first line, then its limits and source.
  final String? sourceNote;

  /// Rows shaped like the medication POST body.
  final List<Map<String, dynamic>> items;
  final int usesCount;

  /// The rows as medicines of the discharge list.
  List<Medication> get medicines => [
    for (final (n, i) in items.indexed)
      Medication.fromJson({
            ...i,
            'id': 'item-$n',
            'setting': MedicationSetting.discharge.value,
          }) ??
          Medication(
            id: 'item-$n',
            setting: MedicationSetting.discharge,
            name: '',
          ),
  ];

  TreatmentTemplate copyWith({
    String? name,
    List<Map<String, dynamic>>? items,
  }) => TreatmentTemplate(
    id: id,
    name: name ?? this.name,
    shared: shared,
    registryName: registryName,
    noteText: noteText,
    sourceNote: sourceNote,
    items: items ?? this.items,
    usesCount: usesCount,
  );

  static TreatmentTemplate? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final name = _str(raw['name']);
    if (id == null || name == null) return null;
    final registry = raw['registry'];
    final items = raw['items'];
    return TreatmentTemplate(
      id: id,
      name: name,
      shared: raw['shared'] == true,
      registryName: registry is Map ? _str(registry['name']) : _str(registry),
      noteText: _str(raw['note_text']),
      sourceNote: _str(raw['source_note']),
      items: items is List
          ? [
              for (final i in items)
                if (i is Map) Map<String, dynamic>.from(i),
            ]
          : const [],
      usesCount: _num(raw['uses_count'])?.toInt() ?? 0,
    );
  }

  static TreatmentTemplate? fromResponse(dynamic body) =>
      fromJson(body is Map ? body['data'] : null);

  static List<TreatmentTemplate> listFromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    return data is List
        ? data.map(fromJson).whereType<TreatmentTemplate>().toList()
        : const [];
  }

  /// Template rows from discharge medicines (no dates: the doctor sets
  /// them after applying). The drug ids go as numbers, as the server
  /// compares them.
  static List<Map<String, dynamic>> itemsOf(List<Medication> medicines) => [
    for (final m in medicines)
      {
        ...MedicationDraft.of(m).toJson(),
        'drug_id': int.tryParse(m.drugId ?? ''),
        'generic_id': int.tryParse(m.genericId ?? ''),
        'start_date': null,
        'end_date': null,
        'patient_classification_id': null,
      },
  ];
}
