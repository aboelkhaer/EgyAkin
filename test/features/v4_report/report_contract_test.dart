import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_report/domain/patient_report.dart';
import 'package:egy_akin/features/v4_report/presentation/report_tab.dart';
import 'package:flutter_test/flutter_test.dart';

/// Laravel P4-L5 report contract fixtures (copied from EGYAKINAPP).
dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

void main() {
  test('owner report', () {
    final r = PatientReport.fromResponse(_c('patient-report.json'));
    expect(r.masked, isFalse);
    expect(r.canShare, isTrue);
    expect(r.diagnosis, 'Pre-renal AKI on CKD');
    expect(r.episodeName, 'AKI');
    expect(r.admittedAt, DateTime(2026, 12, 1));
    expect(r.dischargedAt, DateTime(2026, 12, 10));
    expect(r.trendCode, 'egfr');
    expect(r.medications, hasLength(1));
    expect(r.followUpDate, DateTime(2027, 3, 10));
    expect(r.note, 'Repeat creatinine in 1 week.');
    expect(r.noteUpdatedAt, isNotNull);
    expect(r.doctorName, 'Mona Fathy');
  });

  test("an administrator's report: masked, and theirs to export", () {
    final r = PatientReport.fromResponse(_c('patient-report-masked.json'));
    expect(r.masked, isTrue);
    expect(r.canShare, isTrue);
  });

  test('share and email answers', () {
    final s = ReportShare.fromResponse(_c('patient-report-share.json'));
    expect(s.url, startsWith('https://'));
    expect(s.expiresAt, DateTime.utc(2026, 12, 18, 10));
    expect(s.text, contains('Mona Fathy'));
    expect(
      reportEmailExpiry(_c('patient-report-email.json')),
      DateTime.utc(2026, 12, 18, 10),
    );
  });

  test('owner-only and server errors', () {
    final owner = _c('patient-report-owner-only.json') as Map;
    expect(
      reportErrorMessage(
        PatientApiException(
          PatientApiFailure.forbidden,
          message: owner['message'] as String,
        ),
      ),
      startsWith('Only the doctor'),
    );
    expect(
      reportErrorMessage(
        const PatientApiException(
          PatientApiFailure.failed,
          message: 'Server Error',
        ),
      ),
      isNull,
    );
    expect(reportErrorMessage(Exception('x')), isNull);
  });
}
