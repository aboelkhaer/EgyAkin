import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:flutter_test/flutter_test.dart';

dynamic _fixture(String name) =>
    jsonDecode(File('test/fixtures/api/v4/$name').readAsStringSync());

void main() {
  test('a new reading can go to the open top-level episodes only', () {
    const o = PatientOverview(
      id: '45',
      isOwner: true,
      episodes: [
        PatientEpisode(id: '1', name: 'AKI', stageLabel: 'Stage 2'),
        PatientEpisode(id: '2', name: 'CKD'),
        PatientEpisode(id: '3', name: 'Pregnancy', isPopulation: true),
        PatientEpisode(id: '4', name: 'Stage', parentEpisodeId: '1'),
        PatientEpisode(id: '5', name: 'HD', status: EpisodeStatus.submitted),
      ],
    );
    expect(o.readingEpisodes, [
      (id: '1', name: 'AKI · Stage 2'),
      (id: '2', name: 'CKD'),
    ]);
  });

  test('reads the full overview', () {
    final o = PatientOverview.fromResponse(_fixture('patient-overview.json'));
    expect(o.id, '45');
    expect(o.isOwner, isTrue);
    expect(o.age, 54);
    expect(o.lastEgfr, 38.2);
    expect(o.lastEgfrDate, DateTime(2026, 12, 15));
    expect(o.flags.first.kind, FlagKind.allergy);
    expect(o.episodes, hasLength(2));
    expect(o.episodes.first.stageLabel, 'Stage 2');
    expect(o.episodes.last.isPopulation, isTrue);
    expect(o.mainEpisode?.id, '7');
    expect(o.missingCount, 5);
    expect(o.careTeam.first.isOwner, isTrue);
    expect(o.consentGiven, isTrue);
    expect(o.studies, ['AKI outcomes 2027']);
    expect(o.followUpDue, isTrue);
    expect(o.suggestions.single.key, 'aki_stage');
  });

  test('with no open episode the main one is the newest', () {
    PatientEpisode e(String id, String status, String start, {bool pop = false}) =>
        PatientEpisode.fromJson({
          'id': id,
          'name': 'E$id',
          'status': status,
          'started_at': start,
          'is_population': pop,
        })!;
    String? main(List<PatientEpisode> list) =>
        PatientOverview(id: '1', isOwner: true, episodes: list).mainEpisode?.id;
    expect(
      main([
        e('1', 'ended', '2025-01-01'),
        e('2', 'ended', '2026-01-01'),
        e('3', 'ended', '2026-02-01', pop: true),
      ]),
      '2',
    );
    // Not ended goes before a later one that ended.
    expect(
      main([e('1', 'submitted', '2025-01-01'), e('2', 'ended', '2026-01-01')]),
      '1',
    );
    expect(
      main([e('1', 'ended', '2025-01-01'), e('2', 'open', '2024-01-01')]),
      '2',
    );
  });

  test('early server (fields still null or empty) reads safely', () {
    final o = PatientOverview.fromResponse(
      _fixture('patient-overview-early.json'),
    );
    expect(o.isOwner, isFalse);
    expect(o.name, isNull);
    expect(o.lastEgfr, isNull);
    expect(o.episodes, isEmpty);
    expect(o.mainEpisode, isNull);
    expect(o.missingCount, 0);
    expect(o.consentGiven, isNull);
    expect(o.followUpDue, isFalse);
    expect(o.careTeam.single.name, 'Dr. Mona');
  });

  test('server contract: owner overview', () {
    final o = PatientOverview.fromResponse(
      _contract('patient-overview-owner.json'),
    );
    expect(o.id, '45');
    expect(o.isOwner, isTrue);
    expect(o.canEdit, isTrue);
    expect(o.updatedAt, DateTime.utc(2026, 11, 30, 12, 5));
    expect(o.lastEgfr, 38.2);
    expect(o.episodes.map((e) => e.id), ['7', '9', '10']);
    expect(o.episodes[1].status, EpisodeStatus.submitted);
    expect(o.episodes[2].isPopulation, isTrue);
    expect(o.episodes[2].parentEpisodeId, '9');
    expect(o.episodes.first.registryNo, 'CKD-0412');
    expect(o.mainEpisode?.id, '7');
    expect(o.missingCount, 11);
    expect(o.careTeam.map((m) => m.isOwner), [true, false]);
    expect(o.consentGiven, isTrue);
    expect(o.studies, ['AKI outcomes thesis 2026']);
    expect(o.followUpDate, DateTime(2027, 1, 18));
    expect(o.suggestions.single.key, 'ckd_stage_change');
  });

  test('server contract: contributor overview is masked', () {
    final o = PatientOverview.fromResponse(
      _contract('patient-overview-contributor.json'),
    );
    expect(o.isOwner, isFalse);
    expect(o.name, isNot(contains('Ahmed')));
  });

  test('server contract: journey', () {
    final j = JourneyItem.listFromResponse(_contract('patient-journey.json'));
    expect(j, isNotEmpty);
  });

  test('a body without data is an error', () {
    expect(
      () => PatientOverview.fromResponse({'value': false}),
      throwsFormatException,
    );
  });

  test('journey', () {
    final j = JourneyItem.listFromResponse(_fixture('patient-journey.json'));
    expect(j.map((e) => e.state), [
      JourneyState.done,
      JourneyState.suggested,
      JourneyState.due,
    ]);
    expect(j.first.episodeId, '7');
    expect(JourneyItem.listFromResponse({'data': null}), isEmpty);
  });
}

dynamic _contract(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());
