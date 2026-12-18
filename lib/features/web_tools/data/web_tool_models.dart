// Shapes of the v4 tool-page endpoints (P1-L1). Kept in one file so a
// contract change is one edit.

/// One row of `GET v4/site-tools`.
class SiteTool {
  const SiteTool({
    required this.key,
    required this.path,
    required this.titleEn,
    required this.titleAr,
    this.level,
    this.canOpen = true,
  });

  final String key;
  final String path;
  final String titleEn;
  final String titleAr;
  final String? level;
  final bool canOpen;

  /// Title in the app language; Arabic falls back to English.
  String titleFor(String? languageCode) =>
      languageCode == 'ar' && titleAr.isNotEmpty ? titleAr : titleEn;

  factory SiteTool.fromJson(Map<String, dynamic> json) {
    final en = (json['title_en'] ?? json['title'] ?? '').toString();
    return SiteTool(
      key: (json['key'] ?? '').toString(),
      path: (json['path'] ?? '').toString(),
      titleEn: en,
      titleAr: (json['title_ar'] ?? '').toString(),
      level: json['level']?.toString(),
      canOpen: json['can_open'] != false,
    );
  }

  /// `{"value": true, "data": [ ... ]}`.
  static List<SiteTool> listFromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => SiteTool.fromJson(Map<String, dynamic>.from(e)))
        .where((t) => t.key.isNotEmpty)
        .toList();
  }
}

/// `POST v4/web-tools/code` → `{"value": true, "data": {...}}`.
class WebToolCode {
  const WebToolCode({
    required this.url,
    required this.tool,
    required this.titleEn,
    required this.titleAr,
    this.expiresIn = 60,
  });

  /// Open exactly as returned (it already carries code, inapp, theme, lang).
  final String url;
  final String tool;
  final String titleEn;
  final String titleAr;
  final int expiresIn;

  String titleFor(String? languageCode) =>
      languageCode == 'ar' && titleAr.isNotEmpty ? titleAr : titleEn;

  static WebToolCode? fromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map) return null;
    final url = (data['url'] ?? '').toString();
    if (url.isEmpty) return null;
    return WebToolCode(
      url: url,
      tool: (data['tool'] ?? '').toString(),
      titleEn: (data['title_en'] ?? data['title'] ?? '').toString(),
      titleAr: (data['title_ar'] ?? '').toString(),
      expiresIn: int.tryParse('${data['expires_in']}') ?? 60,
    );
  }
}

/// Why a tool page could not open. Each maps to native wording; the user is
/// never told the page is a website.
enum WebToolFailure {
  offline,
  signedOut,
  forbidden,
  notFound,
  failed,
}
