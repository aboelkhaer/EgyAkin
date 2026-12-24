import 'package:egy_akin/features/all_doctors_patients/data/models/get_filters_options_model_response.dart';
import 'package:egy_akin/features/all_doctors_patients/domain/patient_filter_text.dart';
import 'package:flutter_test/flutter_test.dart';

/// The filters of the Patients page: what counts as one in use, how it is
/// sent with a search or a file, and how it reads on its chip.
void main() {
  const stage = GetFiltersOptionsDataModelResponse(
    id: 9904,
    condition: 'CKD stage',
    type: 'multiple',
    options: [
      {'value': 'G4', 'label': 'G4'},
      {'value': 'none', 'label': 'بدون مرحلة'},
    ],
  );

  String text(GetFiltersOptionsDataModelResponse? filter, String raw) =>
      filterValueText(
        filter,
        raw,
        tr: (key) => key,
        date: (day) => '${day.day}/${day.month}/${day.year}',
      );

  test('a range reads and writes the text the server takes', () {
    final range = FilterRange.parse('{from:20,to:60}')!;
    expect((range.from, range.to), ('20', '60'));
    expect(range.raw, '{from:20,to:60}');
    expect(FilterRange.parse('{to:60}')!.raw, '{to:60}');
    expect(FilterRange.parse('{from:,to:}')!.raw, '');
    expect(FilterRange.parse('Cairo'), isNull);
  });

  test('counts only filters in use', () {
    expect(
      patientFiltersInUse({
        'only_my_patients': 'true',
        '2': ' ',
        '7': '{from:}',
        '7_from': '20',
        '8': 'Male',
        '9903': '{from:2026-12-24}',
      }).keys,
      ['8', '9903'],
    );
  });

  test('goes with a search as lists and ends, without what is no filter', () {
    expect(
      patientFilterSheet(
        {
          'only_my_patients': 'true',
          '9904': 'G4,none',
          '9906': '{to:30}',
          '8': 'Male',
        },
        const [stage],
      ),
      {
        '9904': ['G4', 'none'],
        '9906': {'to': '30'},
        '8': 'Male',
      },
    );
  });

  test('says what a filter is set to', () {
    expect(text(stage, 'G4,none'), 'G4, بدون مرحلة');
    expect(text(null, '{from:2026-12-24}'), 'from 24/12/2026');
    expect(text(null, '{to:30}'), 'up to 30');
    expect(text(null, '{from:18,to:60}'), '18 – 60');
    expect(text(null, 'Cairo'), 'Cairo');
  });
}
