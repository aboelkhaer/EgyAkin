import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart';
import 'package:egy_akin/features/v4_patients_list/presentation/patients_list_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

/// A page of the contract with [total] patients in all.
PatientListPage _page(int number, {required int total}) {
  final body = jsonDecode(
    File('test/fixtures/api/v4/contract/patients-list.json').readAsStringSync(),
  );
  (body['meta'] as Map)
    ..['current_page'] = number
    ..['last_page'] = 2
    ..['total'] = total;
  return PatientListPage.fromResponse(body);
}

void main() {
  test('a slow answer for the old filters does not replace the new', () async {
    final slow = Completer<PatientListPage>();
    final cubit = PatientsListCubit(
      (page, filters) =>
          filters.isEmpty ? slow.future : Future.value(_page(1, total: 2)),
    );
    addTearDown(cubit.close);
    final first = cubit.load();
    await cubit.setFilters({'classification': 'aki'});
    expect(cubit.state.total, 2);
    slow.complete(_page(1, total: 90));
    await first;
    expect(cubit.state.total, 2);
    expect(cubit.state.filters, {'classification': 'aki'});
  });

  test(
    '"Show more" that fails keeps the rows and can be tried again',
    () async {
      var offline = false;
      final cubit = PatientsListCubit((page, _) async {
        if (offline) throw Exception('offline');
        return _page(page, total: 40);
      });
      addTearDown(cubit.close);
      await cubit.load();
      final rows = cubit.state.items.length;
      offline = true;
      await cubit.loadMore();
      expect(cubit.state.moreFailed, isTrue);
      expect(cubit.state.loadingMore, isFalse);
      expect(cubit.state.items, hasLength(rows));

      offline = false;
      await cubit.loadMore();
      expect(cubit.state.moreFailed, isFalse);
      expect(cubit.state.items, hasLength(rows * 2));
    },
  );
}
