import 'dart:convert';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_cases/data/case_models.dart';
import 'package:egy_akin/features/v4_cases/data/week_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'cases_harness.dart';

void main() {
  test('reads the preview', () {
    final p = CaseCardPreview.fromResponse(contract('case-card-preview.json'))!;
    expect(p.card.ageBand, '40-49');
    expect(p.card.sex, 'male');
    expect(p.card.classification!.text(arabic: false), 'Acute kidney injury');
    expect(p.card.complaints.single.values.single.text(arabic: true), 'قيء');
    expect(p.card.labs.single.points.map((x) => x.day), [1, 3, null]);
    expect(p.card.labs.single.points.last.atDischarge, isTrue);
    expect(p.card.medicines.single.name.en, 'FUROSEMIDE');
    expect(p.rareKeys, {'q24'});
    expect(p.maxText, 3000);
  });

  test('a post carries its case, also after it was stored', () {
    final post = casePost();
    expect(post.casePost!.isCase, isTrue);
    expect(post.casePost!.week!.status, WeekStatus.live);
    expect(post.casePost!.week!.myOptionId, 402);
    final stored = PostCommunityModel.fromJson(
      jsonDecode(jsonEncode(post)) as Map<String, dynamic>,
    );
    expect(stored.casePost, post.casePost);
  });

  test('a v3 post, and a post while the features are off, has no case', () {
    expect(PostCommunityModel.fromJson(const {'id': 1}).casePost, isNull);
    expect(
      PostCommunityModel.fromJson(const {
        'id': 1,
        'is_case': false,
        'case_card': null,
        'case_card_locked': false,
        'case_of_week': null,
      }).casePost,
      isNull,
    );
  });

  test('a locked case keeps no card', () {
    final post = casePost(fixture: 'feed-post-case-locked.json').casePost!;
    expect(post.locked, isTrue);
    expect(post.card, isNull);
  });

  test('odd shapes never throw', () {
    expect(CaseCard.fromJson('x'), isNull);
    final card = CaseCard.fromJson({
      'complaints': [
        3,
        {'key': 'q1', 'values': 'x'},
      ],
      'labs': {'a': 1},
      'medications': [
        {'key': 'm'},
      ],
    })!;
    expect(card.isEmpty, isTrue);
    expect(CaseOfWeek.fromJson({'id': 1, 'status': 'later'}), isNull);
    expect(WeekCase.fromJson(contract('case-of-week-none.json')['data']), null);
  });

  test('the news say nothing while the feature is off', () async {
    final api = FakeCasesApi()..weekError = httpError(404);
    expect(await WeekCaseNews.load(api), isNull);
    expect(api.calls, ['week']);
  });

  test('the choice is sent as the server reads it', () {
    expect(
      const CaseCardChoice(
        episodeId: '7',
        includeOutcome: true,
        exclude: {'q24', 'labs'},
      ).toBody(),
      {
        'episode_id': 7,
        'include_outcome': true,
        'exclude': ['q24', 'labs'],
      },
    );
  });
}
