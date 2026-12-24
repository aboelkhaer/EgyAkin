// The v4 medical report (Phase 4 task 26, spec 4.9). Assumed shapes, read
// leniently:
// `GET v4/patients/{id}/report?episode=` → `data: {masked, can_share,
// diagnosis, episode: {name, admitted_at, discharged_at}, trend_code,
// medications: [{name, strength, dose, dose_unit, route, frequency,
// start_date, end_date}], follow_up_date, note: {text, updated_at},
// doctor: {name}}`.
// `POST …/report-note {note, episode_id?}` → `data: {note: {text,
// updated_at}}`; `POST …/report/share {episode_id?}` → `data: {url,
// expires_at, text}`; `POST …/report/email {to, episode_id?}` →
// `data: {expires_at}`. The report is for the case owner and administrators
// (403 for anyone else); an administrator gets it masked (G18).

import 'report_document.dart';

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

DateTime? _date(dynamic v) => DateTime.tryParse('${v ?? ''}');

List<T> _list<T>(dynamic raw, T? Function(dynamic) read) =>
    raw is List ? raw.map(read).whereType<T>().toList() : <T>[];

Map? _data(dynamic body) {
  final d = body is Map ? body['data'] : null;
  return d is Map ? d : null;
}

class ReportMedication {
  const ReportMedication({
    required this.name,
    this.strength,
    this.dose,
    this.doseUnit,
    this.route,
    this.frequency,
    this.startDate,
    this.endDate,
  });

  final String name;
  final String? strength;
  final String? dose;
  final String? doseUnit;
  final String? route;
  final String? frequency;
  final DateTime? startDate;
  final DateTime? endDate;

  /// "1 mg · Oral · Twice daily".
  String get detail => [
    [?dose, ?doseUnit].join(' '),
    ?route,
    ?frequency,
  ].where((s) => s.isNotEmpty).join(' · ');

  static ReportMedication? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final name = _str(raw['name']);
    if (name == null) return null;
    final dose = raw['dose'];
    return ReportMedication(
      name: name,
      strength: _str(raw['strength']),
      dose: dose is num
          ? (dose == dose.truncate() ? '${dose.toInt()}' : '$dose')
          : _str(dose),
      doseUnit: _str(raw['dose_unit']),
      route: _str(raw['route']),
      frequency: _str(raw['frequency']),
      startDate: _date(raw['start_date']),
      endDate: _date(raw['end_date']),
    );
  }
}

class PatientReport {
  const PatientReport({
    this.masked = false,
    this.canShare = false,
    this.diagnosis,
    this.episodeName,
    this.admittedAt,
    this.dischargedAt,
    this.trendCode,
    this.medications = const [],
    this.followUpDate,
    this.note,
    this.noteUpdatedAt,
    this.doctorName,
    this.document,
  });

  /// Identity hidden (an administrator who is not the owner).
  final bool masked;

  /// The report is this doctor's to see and export: the case owner or an
  /// administrator. The server decides; an older one still sends the report
  /// of a case to its whole team, with this off.
  final bool canShare;
  final String? diagnosis;
  final String? episodeName;
  final DateTime? admittedAt;
  final DateTime? dischargedAt;

  /// The lab drawn in the preview (`creatinine`, `egfr`).
  final String? trendCode;
  final List<ReportMedication> medications;
  final DateTime? followUpDate;
  final String? note;
  final DateTime? noteUpdatedAt;
  final String? doctorName;

  /// The full report document (RP-1); null from a server without it.
  final ReportDocument? document;

  PatientReport withNote(String? text, DateTime? updatedAt) => PatientReport(
    masked: masked,
    canShare: canShare,
    diagnosis: diagnosis,
    episodeName: episodeName,
    admittedAt: admittedAt,
    dischargedAt: dischargedAt,
    trendCode: trendCode,
    medications: medications,
    followUpDate: followUpDate,
    note: text,
    noteUpdatedAt: updatedAt,
    doctorName: doctorName,
    document: document,
  );

  factory PatientReport.fromResponse(dynamic body) {
    final d = _data(body);
    if (d == null) throw const FormatException('report without data');
    final episode = d['episode'];
    final note = d['note'];
    final doctor = d['doctor'];
    return PatientReport(
      masked: d['masked'] == true,
      canShare: d['can_share'] == true,
      diagnosis: _str(d['diagnosis']),
      episodeName: episode is Map ? _str(episode['name']) : null,
      admittedAt: episode is Map ? _date(episode['admitted_at']) : null,
      dischargedAt: episode is Map ? _date(episode['discharged_at']) : null,
      trendCode: _str(d['trend_code']),
      medications: _list(d['medications'], ReportMedication.fromJson),
      followUpDate: _date(d['follow_up_date']),
      note: note is Map ? _str(note['text']) : _str(note),
      noteUpdatedAt: note is Map ? _date(note['updated_at']) : null,
      doctorName: doctor is Map ? _str(doctor['name']) : _str(doctor),
      document: ReportDocument.fromJson(d['document']),
    );
  }
}

/// A signed, expiring report link.
class ReportShare {
  const ReportShare({required this.url, this.expiresAt, this.text});

  final String url;
  final DateTime? expiresAt;

  /// The share message from the server (link included), if any.
  final String? text;

  static ReportShare fromResponse(dynamic body) {
    final d = _data(body);
    final url = d == null ? null : _str(d['url']);
    if (url == null) throw const FormatException('share without url');
    return ReportShare(
      url: url,
      expiresAt: _date(d!['expires_at']),
      text: _str(d['text']),
    );
  }
}

/// `POST …/report/email` answer: when the link expires.
DateTime? reportEmailExpiry(dynamic body) => _date(_data(body)?['expires_at']);
