/// My link for inviting colleagues to EGYAKIN, and what came of it.
class DoctorInvite {
  const DoctorInvite({
    required this.url,
    required this.text,
    this.joined = 0,
    this.verified = 0,
    this.points,
  });

  final String url;

  /// The words to share, with the link in them.
  final String text;
  final int joined;

  /// Colleagues whose card was accepted.
  final int verified;

  /// Null while points for invites are off: then nothing is said of them.
  final InvitePoints? points;

  static DoctorInvite? fromResponse(Object? body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map) return null;
    final url = '${data['url'] ?? ''}'.trim();
    if (url.isEmpty) return null;
    final text = '${data['text'] ?? ''}'.trim();
    return DoctorInvite(
      url: url,
      text: text.isEmpty ? url : text,
      joined: _count(data['joined']),
      verified: _count(data['verified']),
      points: InvitePoints._fromJson(data['points']),
    );
  }
}

class InvitePoints {
  const InvitePoints({
    required this.perColleague,
    this.monthlyCap,
    this.rewardedThisMonth = 0,
  });

  final int perColleague;

  /// Colleagues a month that bring points; null when there is no limit.
  final int? monthlyCap;
  final int rewardedThisMonth;

  static InvitePoints? _fromJson(Object? json) {
    if (json is! Map) return null;
    final each = _count(json['per_colleague']);
    if (each <= 0) return null;
    return InvitePoints(
      perColleague: each,
      monthlyCap: int.tryParse('${json['monthly_cap']}'),
      rewardedThisMonth: _count(json['rewarded_this_month']),
    );
  }
}

/// The doctor behind an invite link, shown before sign-up.
class DoctorInviter {
  const DoctorInviter({
    required this.name,
    this.headline,
    this.image,
    this.verified = false,
  });

  final String name;
  final String? headline;
  final String? image;
  final bool verified;

  static DoctorInviter? fromResponse(Object? body) {
    final data = body is Map ? body['data'] : null;
    final json = data is Map ? data['inviter'] : null;
    if (json is! Map) return null;
    String? text(String key) {
      final value = '${json[key] ?? ''}'.trim();
      return value.isEmpty ? null : value;
    }

    final name = text('name');
    if (name == null) return null;
    return DoctorInviter(
      name: name,
      headline: text('headline'),
      image: text('image'),
      verified: json['verified'] == true,
    );
  }
}

int _count(Object? value) => int.tryParse('$value') ?? 0;
