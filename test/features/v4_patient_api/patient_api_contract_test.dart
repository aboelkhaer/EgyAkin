import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:egy_akin/features/splash/data/models/get_app_settings_model_response.dart';
import 'package:egy_akin/features/v4_completeness/domain/completeness.dart';
import 'package:egy_akin/features/v4_form/domain/patient_calculations.dart';
import 'package:egy_akin/features/v4_labs/domain/lab_trends.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:flutter_test/flutter_test.dart';

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

PatientApiException _error(String fixture, int status) =>
    PatientApiException.fromDio(
      DioException(
        requestOptions: RequestOptions(path: '/x'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/x'),
          statusCode: status,
          data: _c(fixture),
        ),
      ),
    );

void main() {
  test('every contract fixture is covered here', () {
    final index = (_c('index.json') as Map)['fixtures'] as List;
    final covered = {
      'identifier-types.json',
      // P4-L4
      'patient-calculations.json', 'patient-labs.json', 'patient-lab.json',
      'patient-lab-empty.json',
      'patients-lookup-found.json', 'patients-lookup-none.json',
      'patients-lookup-throttled.json', 'patients-create.json',
      'patients-create-duplicate.json', 'patients-create-invalid.json',
      'patients-list.json', 'patient-overview-owner.json',
      'patient-overview-contributor.json', 'patient-forbidden.json',
      'patient-not-found.json', 'patient-journey.json',
      'patient-observations.json', 'patient-observation-saved.json',
      'patient-classification-added.json',
      'patient-classification-ended.json',
      'patient-classification-end-invalid.json',
      'patient-episode-submitted.json', 'patient-completeness.json',
      'patient-episode-reopen-requested.json',
      'patient-consent.json', 'patient-care-team.json',
      'classifications.json', 'centers.json', 'center-invite.json',
      // P2-L6. center-counts.json: lead/admin only, no app screen yet.
      'me-centers.json', 'center-created.json', 'center-invite-preview.json',
      'center-invite-expired.json', 'center-invite-accepted.json',
      'center-counts.json',
      'dictionary-items.json', 'studies.json',
      // Provisional: modelled by their screen packages once final.
      'patient-summary.json', 'patient-files.json', 'patient-file-added.json',
      'patient-form.json',
      'patient-answers-save.json', 'patient-answers-out-of-range.json',
      // P3-L1: parsed in test/features/v4_registries (the app uses the
      // bulk accept/dismiss; the single-row ones share the same shape).
      'registries-mine.json', 'patient-suggestions.json',
      'patient-suggestions-accept.json', 'patient-suggestions-dismiss.json',
      'patient-suggestion-accepted.json', 'patient-suggestion-dismissed.json',
    };
    final files = index.map((e) => (e as Map)['file']).toSet();
    expect(files.difference(covered), isEmpty);
  });

  test('identifier types (P2-L5)', () {
    final types = IdentifierType.listFromResponse(_c('identifier-types.json'));
    expect(types.map((t) => t.key), ['eg_national_id', 'passport', 'phone']);
    final id = types.first;
    expect(id.name, 'Egyptian national ID');
    expect(id.nameAr, 'الرقم القومي المصري');
    expect(id.countryCode, 'EG');
    expect(id.regex, r'^[23][0-9]{13}$');
    expect(id.minLength, 14);
    expect(id.maxLength, 14);
    expect(id.unique, isTrue);
    expect(types.last.unique, isFalse);
    expect(types[1].countryCode, isNull);
  });

  test('calculations (P4-L4)', () {
    final list = PatientCalculation.listFromResponse(
      _c('patient-calculations.json'),
    );
    expect(list.map((c) => c.key), ['aki_stage_kdigo_cr', 'kfre_4v', 'map']);
    final aki = list.first;
    expect(aki.questionId, isNull);
    expect(aki.nameFor('ar'), 'مرحلة الفشل الكلوي الحاد (KDIGO)');
    expect(aki.value.calculable, isTrue);
    final lines = {for (final d in aki.value.detailLines) d.label: d.value};
    expect(lines['Baseline creatinine'], '1');
    expect(lines['Baseline from'], 'Basal creatinine');
    expect(lines['Peak creatinine'], '2.4 · 2 Dec 2026');
    expect(lines['Current creatinine'], '1.6 · 5 Dec 2026');
    expect(lines['Ratio to baseline'], '×2.4');
    expect(lines.containsKey('Dialysis (KRT)'), isFalse);
    final kfre = list[1];
    expect(kfre.questionId, '541');
    expect(kfre.sectionId, '31');
    expect(kfre.value.detailLines.map((d) => '${d.label}: ${d.value}'), [
      '2-year risk: 6.1%',
      '5-year risk: 21.4%',
      'eGFR used: 20.6',
    ]);
    final map = list.last;
    expect(map.value.calculable, isFalse);
    expect(map.value.message, 'Missing: DBP');
  });

  test('labs index and series (P4-L4)', () {
    final labs = LabIndexItem.listFromResponse(_c('patient-labs.json'));
    expect(labs.map((l) => l.code), ['71', 'ckd_cystatin_c']);
    expect(labs.first.count, 6);
    expect(labs.first.latestValue, 2.1);
    expect(labs.first.latestOutOfRange, OutOfRange.high);
    expect(labs.last.latestOutOfRange, isNull);

    final na = LabSeries.fromResponse(_c('patient-lab.json'), code: '231');
    expect(na.label, 'Serum Na mEq/L');
    expect(na.questionId, '231');
    expect(na.unitChoices, ['mEq/L', 'mmol/L']);
    expect((na.refMin, na.refMax), (135, 145));
    expect(na.points.map((p) => p.value), [131, 135, 139]);
    expect(na.outOf(na.points.first), OutOfRange.low);
    expect(na.outOf(na.points.last), isNull);
    expect(na.bands, isEmpty);

    final empty = LabSeries.fromResponse(
      _c('patient-lab-empty.json'),
      code: 'ckd_cystatin_c',
    );
    expect(empty.isEmpty, isTrue);
    expect(empty.hasRange, isFalse);
  });

  test('patients list with paging', () {
    final page = PatientListPage.fromResponse(_c('patients-list.json'));
    expect(page.items, isNotEmpty);
    final first = page.items.first;
    expect(first.id, '45');
    expect(first.episodes.first.stageLabel, 'G3b');
    expect(first.completeness?.missingCount, 9);
    expect(page.meta.hasMore, isTrue);
    expect(page.meta.total, 47);
  });

  test('lookup found, none and throttled', () {
    final found = LookupResult.fromResponse(_c('patients-lookup-found.json'));
    expect(found.exists, isTrue);
    expect(found.card?.patientId, '45');
    expect(found.card?.maskedName, isNot(contains('Ahmed')));
    expect(found.card?.classifications, contains('CKD'));
    expect(found.card?.ownerName, 'Dr. Mona Saleh');
    expect(
      LookupResult.fromResponse(_c('patients-lookup-none.json')).exists,
      isFalse,
    );
    final throttled = _error('patients-lookup-throttled.json', 429);
    expect(throttled.failure, PatientApiFailure.throttled);
    expect(throttled.retryAfter, const Duration(seconds: 60));
  });

  test('create: ok, duplicate with card, invalid with field errors', () {
    final created = PatientOverview.fromResponse(_c('patients-create.json'));
    expect(created.id, '45');
    final dup = _error('patients-create-duplicate.json', 409);
    expect(dup.failure, PatientApiFailure.duplicate);
    expect(dup.card?.patientId, '45');
    final invalid = _error('patients-create-invalid.json', 422);
    expect(invalid.failure, PatientApiFailure.invalid);
    expect(invalid.errors.keys, contains('consent.method'));
  });

  test('forbidden and not found', () {
    expect(
      _error('patient-forbidden.json', 403).failure,
      PatientApiFailure.forbidden,
    );
    final nf = _error('patient-not-found.json', 404);
    expect(nf.failure, PatientApiFailure.notFound);
    expect(nf.message, 'Patient not found.');
  });

  test('offline', () {
    final e = PatientApiException.fromDio(
      DioException(
        requestOptions: RequestOptions(path: '/x'),
        type: DioExceptionType.connectionError,
      ),
    );
    expect(e.failure, PatientApiFailure.offline);
  });

  test('episodes: added, ended, submitted; end without reason', () {
    final added = episodeFromResponse(_c('patient-classification-added.json'));
    expect(added?.isPopulation, isTrue);
    expect(added?.parentEpisodeId, '9');
    final ended = episodeFromResponse(_c('patient-classification-ended.json'));
    expect(ended?.status, EpisodeStatus.ended);
    final submitted = episodeFromResponse(_c('patient-episode-submitted.json'));
    expect(submitted?.status, EpisodeStatus.submitted);
    expect(submitted?.reopenRequestedAt, isNull);
    expect(
      PatientEpisode.fromJson({
        'id': 9,
        'name': 'AKI',
        'reopen': {'can_request': true, 'requested_at': null},
      })?.canRequestReopen,
      isTrue,
    );
    final asked = episodeFromResponse(
      _c('patient-episode-reopen-requested.json'),
    );
    expect(asked?.status, EpisodeStatus.submitted);
    expect(asked?.reopenRequestedAt, isNotNull);
    final invalid = _error('patient-classification-end-invalid.json', 422);
    expect(invalid.errors.keys, containsAll(['ended_at', 'end_reason']));
  });

  test('observations and a saved one with a warning', () {
    final list = Observation.listFromResponse(_c('patient-observations.json'));
    expect(list.first.questionId, '71');
    expect(list.first.value, 2.1);
    expect(list.first.enteredBy, 'Dr. Mona Saleh');
    final saved = Observation.fromResponse(
      _c('patient-observation-saved.json'),
    );
    expect(saved?.warning, contains('unusual'));
  });

  test('completeness per episode, consent, care team', () {
    final r = CompletenessReport.fromResponse(_c('patient-completeness.json'));
    expect(r.percent, 62);
    expect(r.missingCount, 9);
    final consent = ConsentRecord.fromResponse(_c('patient-consent.json'));
    expect(consent?.givenBy, 'guardian');
    expect(consent?.method, 'written');
    final team = careTeamFromResponse(_c('patient-care-team.json'));
    expect(team.first.isOwner, isTrue);
  });

  test('lists: classifications, centers, studies, dictionary', () {
    final tree = ClassificationNode.listFromResponse(
      _c('classifications.json'),
    );
    expect(tree.first.key, 'aki');
    expect(tree.first.nameFor('ar'), isNot('AKI'));
    final centers = Center.listFromResponse(_c('centers.json'));
    expect(centers.first.nameFor('en'), 'Mansoura University Hospital');
    expect(centers.first.verified, isTrue);
    expect(Study.listFromResponse(_c('studies.json')).first.id, '4');
    final items = DictionaryItem.listFromResponse(_c('dictionary-items.json'));
    expect(items.first.code, 'N18');
    expect(items.first.hasChildren, isTrue);
  });

  test('centers, my centers and invites (P2-L6)', () {
    final created = Center.fromResponse(_c('center-created.json'))!;
    expect(created.id, '19');
    expect(created.verified, isFalse);
    final mine = MyCenters.fromResponse(_c('me-centers.json'));
    expect(mine.main!.id, '3');
    expect(mine.centers.map((c) => c.id), containsAll(['3', '18']));
    final accepted = MyCenters.fromResponse(_c('center-invite-accepted.json'));
    expect(accepted.main!.nameFor('en'), 'Mansoura University Hospital');

    final preview = CenterInvite.fromResponse(
      'c7Jx2pQe9LmA',
      _c('center-invite-preview.json'),
    );
    expect(preview.center!.id, '3');
    expect(preview.invitedBy, 'Dr. Mona Saleh');
    expect(preview.expired, isFalse);
    expect(preview.expiresAt, isNotNull);
    // An expired link is a 410: the app treats it as not usable.
    final expired = _error('center-invite-expired.json', 410);
    expect(expired.failure, PatientApiFailure.notFound);
    expect(expired.message, 'This invite link has expired.');
  });

  group('patient_api_version switch', () {
    tearDown(() => PatientApiSwitch.apply(null));

    test('defaults to 3; only 4 opens the new file', () {
      expect(PatientApiSwitch.useV4, isFalse);
      PatientApiSwitch.apply(4);
      expect(PatientApiSwitch.useV4, isTrue);
      PatientApiSwitch.apply(7);
      expect(PatientApiSwitch.version, 3);
    });

    test('settings carry it on v4 and leave it out on v3', () {
      expect(
        GetAppSettingsModelResponse.fromJson({
          'patient_api_version': 4,
        }).patientApiVersion,
        4,
      );
      expect(
        GetAppSettingsModelResponse.fromJson({
          'app_freeze': false,
        }).patientApiVersion,
        isNull,
      );
    });
  });
}
