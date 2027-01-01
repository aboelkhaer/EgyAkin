import 'dart:async';

import 'package:egy_akin/features/v4_patient_file/data/patient_file_repository.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_summary.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/patient_file_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

PatientOverview _patient(String name) => PatientOverview.fromResponse({
  'data': {'id': 45, 'name': name, 'episodes': <Object>[]},
});

class _Repo implements PatientFileRepository {
  final overviews = <Completer<PatientOverview>>[];
  int fileReads = 0;

  @override
  Future<PatientOverview> overview(String patientId) =>
      (overviews..add(Completer())).last.future;

  @override
  Future<List<JourneyItem>> journey(String patientId) async => const [];

  @override
  Future<PatientSummary> summary(String patientId) async => throw Exception();

  @override
  Future<List<PatientFileItem>> files(String patientId) async {
    fileReads++;
    return const [PatientFileItem(id: '1', name: 'a', url: 'u')];
  }
}

void main() {
  Future<(_Repo, PatientFileCubit)> open() async {
    final repo = _Repo();
    final cubit = PatientFileCubit(repo, '45');
    final loaded = cubit.load();
    repo.overviews.single.complete(_patient('First'));
    await loaded;
    return (repo, cubit);
  }

  PatientFileReady ready(PatientFileCubit c) => c.state as PatientFileReady;

  test('a file that answers late does not replace a newer one', () async {
    final (repo, cubit) = await open();
    final older = cubit.refresh();
    final newer = cubit.refresh();
    repo.overviews[2].complete(_patient('Newer'));
    await newer;
    repo.overviews[1].complete(_patient('Older'));
    await older;
    expect(ready(cubit).overview.name, 'Newer');
    await cubit.close();
  });

  test('a late failure leaves a newer file on the screen', () async {
    final (repo, cubit) = await open();
    final older = cubit.load();
    final newer = cubit.load();
    repo.overviews[2].complete(_patient('Newer'));
    await newer;
    repo.overviews[1].completeError(Exception('offline'));
    await older;
    expect(ready(cubit).overview.name, 'Newer');
    await cubit.close();
  });

  test('saving answers keeps the list of files without reading it', () async {
    final (repo, cubit) = await open();
    expect(repo.fileReads, 1);
    final refreshed = cubit.refresh(files: false);
    repo.overviews.last.complete(_patient('Second'));
    await refreshed;
    expect(repo.fileReads, 1);
    expect(ready(cubit).overview.name, 'Second');
    expect(ready(cubit).files, hasLength(1));
    await cubit.close();
  });
}
