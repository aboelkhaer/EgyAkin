String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty || s == 'null' ? null : s;
}

DateTime? _date(dynamic v) =>
    v == null ? null : DateTime.tryParse('$v')?.toLocal();

/// One doctor asked in a consultation, once, however often they wrote.
class AskedDoctor {
  const AskedDoctor({
    required this.id,
    required this.name,
    this.image,
    this.answered = false,
    this.answeredAt,
    this.isRemoved = false,
  });

  final String id;
  final String name;
  final String? image;
  final bool answered;
  final DateTime? answeredAt;

  /// Taken off the consultation; what they wrote stays.
  final bool isRemoved;

  static AskedDoctor? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final name = _str(raw['name']);
    if (id == null || name == null) return null;
    return AskedDoctor(
      id: id,
      name: name,
      image: _str(raw['image']),
      answered: raw['status'] == 'answered',
      answeredAt: _date(raw['answered_at']),
      isRemoved: raw['is_removed'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'image': image,
    'status': answered ? 'answered' : 'waiting',
    'answered_at': answeredAt?.toUtc().toIso8601String(),
    'is_removed': isRemoved,
  };

  /// Null when the server does not send the list (an older one).
  static List<AskedDoctor>? listFromJson(dynamic raw) =>
      raw is List ? raw.map(fromJson).whereType<AskedDoctor>().toList() : null;
}

/// One number of the patient as the asked doctor needs it: "Creatinine 4.2
/// mg/dL · 23 Dec", with a line of its own when it can mislead.
class PatientNumber {
  const PatientNumber({
    required this.label,
    required this.value,
    this.unit,
    this.date,
    this.note,
  });

  final String label;
  final String value;
  final String? unit;
  final DateTime? date;
  final String? note;

  static PatientNumber? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final label = _str(raw['label']);
    final value = _str(raw['value']);
    if (label == null || value == null) return null;
    return PatientNumber(
      label: label,
      value: value,
      unit: _str(raw['unit']),
      date: _date(raw['date']),
      note: _str(raw['note']),
    );
  }

  Map<String, dynamic> toJson() => {
    'label': label,
    'value': value,
    'unit': unit,
    'date': date?.toIso8601String(),
    'note': note,
  };
}

/// What stands beside the question of a consultation: who the patient is,
/// their last numbers and their medicines now.
class ConsultationNumbers {
  const ConsultationNumbers({
    this.age,
    this.gender,
    this.registries = const [],
    this.numbers = const [],
    this.medicines = const [],
  });

  final String? age;
  final String? gender;
  final List<String> registries;
  final List<PatientNumber> numbers;
  final List<String> medicines;

  bool get isEmpty => numbers.isEmpty && medicines.isEmpty;

  static List<String> _strings(dynamic raw) => raw is List
      ? [for (final v in raw) _str(v)].whereType<String>().toList()
      : const [];

  static ConsultationNumbers? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final numbers = raw['numbers'];
    return ConsultationNumbers(
      age: _str(raw['age']),
      gender: _str(raw['gender']),
      registries: _strings(raw['registries']),
      numbers: numbers is List
          ? numbers
                .map(PatientNumber.fromJson)
                .whereType<PatientNumber>()
                .toList()
          : const [],
      medicines: _strings(raw['medicines']),
    );
  }

  static Map<String, dynamic>? toJsonOrNull(ConsultationNumbers? n) => n == null
      ? null
      : {
          'age': n.age,
          'gender': n.gender,
          'registries': n.registries,
          'numbers': [for (final x in n.numbers) x.toJson()],
          'medicines': n.medicines,
        };
}
