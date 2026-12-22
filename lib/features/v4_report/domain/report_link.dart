enum ReportLinkStatus {
  /// Opens the report.
  active,

  /// Past its date.
  expired,

  /// Stopped by the patient's doctor.
  revoked,

  /// Who sent it is no longer the patient's doctor.
  stopped,
}

/// One link to a patient's report that was shared or e-mailed. The server
/// keeps neither the link itself nor the address it went to.
class ReportLink {
  const ReportLink({
    required this.id,
    required this.status,
    this.byEmail = false,
    this.code,
    this.episodeName,
    this.sharedBy,
    this.createdAt,
    this.expiresAt,
    this.revokedAt,
  });

  final int id;
  final ReportLinkStatus status;
  final bool byEmail;

  /// Printed on the report's PDF.
  final String? code;

  /// Null when it covers the whole file.
  final String? episodeName;
  final String? sharedBy;
  final DateTime? createdAt;
  final DateTime? expiresAt;
  final DateTime? revokedAt;

  bool get isActive => status == ReportLinkStatus.active;

  static ReportLink? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = int.tryParse('${json['id']}');
    if (id == null) return null;
    final status = ReportLinkStatus.values.asNameMap()['${json['status']}'];
    return ReportLink(
      id: id,
      // A status this app doesn't know offers nothing to stop.
      status: status ?? ReportLinkStatus.expired,
      byEmail: json['channel'] == 'email',
      code: _text(json['code']),
      episodeName: _name(json['episode']),
      sharedBy: _name(json['shared_by']),
      createdAt: _date(json['created_at']),
      expiresAt: _date(json['expires_at']),
      revokedAt: _date(json['revoked_at']),
    );
  }

  static String? _name(Object? json) =>
      json is Map ? _text(json['name']) : null;

  static String? _text(Object? value) {
    final text = '${value ?? ''}'.trim();
    return text.isEmpty ? null : text;
  }

  static DateTime? _date(Object? value) =>
      DateTime.tryParse('${value ?? ''}')?.toLocal();
}
