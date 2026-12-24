import '../data/models/get_filters_options_model_response.dart';

/// Sent beside the filters, never one of them: my patients or all.
const onlyMyPatientsKey = 'only_my_patients';

/// A "from – to" answer as the filter panel keeps it: `{from:20,to:60}`.
class FilterRange {
  const FilterRange({this.from, this.to});

  /// Null when [raw] is not a range.
  static FilterRange? parse(String? raw) {
    final text = raw?.trim() ?? '';
    if (!text.startsWith('{') || !text.endsWith('}')) return null;
    String? end(String key) {
      final found = RegExp(
        '(?:^\\{|,)\\s*$key:([^,}]*)',
      ).firstMatch(text)?.group(1)?.trim();
      return found == null || found.isEmpty ? null : found;
    }

    return FilterRange(from: end('from'), to: end('to'));
  }

  final String? from;
  final String? to;

  bool get isEmpty => from == null && to == null;

  /// Empty text when neither end is given.
  String get raw => isEmpty
      ? ''
      : '{${[if (from != null) 'from:$from', if (to != null) 'to:$to'].join(',')}}';
}

/// Whether the panel's [key] holds a filter in use (its two number boxes
/// and [onlyMyPatientsKey] do not count).
bool isPatientFilterSet(String key, String? value) {
  if (key == onlyMyPatientsKey) return false;
  if (key.endsWith('_from') || key.endsWith('_to')) return false;
  final text = value?.trim() ?? '';
  return text.isNotEmpty && FilterRange.parse(text)?.isEmpty != true;
}

/// The filters in use, by id.
Map<String, String> patientFiltersInUse(Map<String, String> formData) => {
  for (final e in formData.entries)
    if (isPatientFilterSet(e.key, e.value)) e.key: e.value.trim(),
};

/// The filters in use as the lists, the search and the SPSS file take them:
/// many choices as a list, a range as its two ends.
Map<String, Object?> patientFilterSheet(
  Map<String, String> formData,
  List<GetFiltersOptionsDataModelResponse> filters,
) {
  final many = {
    for (final f in filters)
      if (f.type == 'multiple') '${f.id}',
  };
  return {
    for (final e in patientFiltersInUse(formData).entries)
      e.key: switch (FilterRange.parse(e.value)) {
        final range? => {'from': ?range.from, 'to': ?range.to},
        null when many.contains(e.key) => filterChoices(e.value),
        null => e.value,
      },
  };
}

/// The choices of a "many" filter, kept with commas between them.
List<String> filterChoices(String? raw) => [
  for (final part in (raw ?? '').split(','))
    if (part.trim().isNotEmpty) part.trim(),
];

/// The text to show for one [value] of [filter]; the value itself when the
/// server sent no texts.
String filterChoiceLabel(
  GetFiltersOptionsDataModelResponse? filter,
  String value,
) {
  for (final option in filter?.options ?? const <Map<String, dynamic>>[]) {
    if ('${option['value']}' == value) {
      final label = '${option['label'] ?? ''}'.trim();
      if (label.isNotEmpty) return label;
    }
  }
  return value;
}

/// What a filter is set to, in words: "Male", "G3a, G4", "from 24 Dec 2026",
/// "18 – 60". [tr] translates the templates, [date] writes a day.
String filterValueText(
  GetFiltersOptionsDataModelResponse? filter,
  String raw, {
  required String Function(String key) tr,
  required String Function(DateTime day) date,
}) {
  final range = FilterRange.parse(raw);
  if (range != null) {
    String? end(String? value) {
      if (value == null) return null;
      final day = value.contains('-') ? DateTime.tryParse(value) : null;
      return day == null ? value : date(day);
    }

    return switch ((end(range.from), end(range.to))) {
      (final from?, final to?) => '$from – $to',
      (final from?, null) => tr('from {value}').replaceAll('{value}', from),
      (null, final to?) => tr('up to {value}').replaceAll('{value}', to),
      _ => '',
    };
  }
  if (filter?.type == 'multiple') {
    return filterChoices(
      raw,
    ).map((v) => filterChoiceLabel(filter, v)).join(', ');
  }
  return filterChoiceLabel(filter, raw.trim());
}
