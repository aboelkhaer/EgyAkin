import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/features/v4_research/data/research_me_api.dart';
import 'package:flutter_test/flutter_test.dart';

/// Laravel P5-L8 contract fixtures (copied from EGYAKINAPP).
dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

void main() {
  test('certificates and progress', () {
    final s = CertificateStatus.fromResponse(_c('certificates.json'));
    expect(s.certificates.single.code, 'K7MZ4QW9TB');
    expect(s.certificates.single.qualityPct, isNull);
    expect(s.certificates.single.checkUrl, contains('/certificates/'));
    expect([s.completeCases, s.requiredCases, s.minCompleteness], [11, 10, 80]);
    expect(s.eligible, isFalse);
    expect(s.publicContributor, isFalse);
  });

  test('issued certificate and the not-eligible progress', () {
    final body = _c('certificate-issued.json') as Map;
    final cert = Certificate.fromJson(body['data'])!;
    expect(cert.code, 'K7MZ4QW9TB');
    expect(cert.isRevoked, isFalse);

    final not = CertificateStatus.fromResponse(
      _c('certificate-not-eligible.json'),
    );
    expect(not.completeCases, 6);
    expect(not.eligible, isFalse);
  });

  test('training and answers', () {
    final t = Training.fromResponse(_c('training.json'))!;
    expect(t.key, 'first_case');
    expect(t.required, isTrue);
    expect(t.completed, isFalse);
    expect(t.questions, hasLength(2));
    expect(t.questions.first.optionsFor('ar').first, 'الهاتف');
    // No Arabic options: falls back to English.
    expect(t.questions.last.optionsFor('ar').first, 'Leave it empty');
    expect(t.questions.last.textFor('ar'), 'A lab you could not get?');

    final failed = TrainingResult.fromResponse(
      _c('training-answer-failed.json'),
    );
    expect(failed.passed, isFalse);
    expect(failed.score, 50);
    expect(failed.correct, {'3': 1, '4': 1});

    final passed = TrainingResult.fromResponse(
      _c('training-answer-passed.json'),
    );
    expect(passed.passed, isTrue);
    expect(passed.correct, isEmpty);
  });
}
