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
    this.waiting,
    this.items = const [],
  });

  final String key;
  final String path;
  final String titleEn;
  final String titleAr;
  final String? level;
  final bool canOpen;

  /// How many things wait for this user there (requests to answer, rules to
  /// check); null when nothing ever waits for them on it.
  final int? waiting;

  /// "2 waiting", or null when nothing waits.
  String? waitingText(String Function(String key) tr) => (waiting ?? 0) > 0
      ? tr('{n} waiting').replaceAll('{n}', '$waiting')
      : null;

  /// The pages inside it (the calculators), for a list of the app's own.
  final List<SiteToolItem> items;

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
      waiting: int.tryParse('${json['waiting'] ?? ''}'),
      items: [
        if (json['items'] case final List items)
          for (final item in items)
            if (item is Map) SiteToolItem.fromJson(item),
      ],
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

/// One page inside a tool: a calculator.
class SiteToolItem {
  const SiteToolItem({
    required this.key,
    required this.path,
    required this.titleEn,
    this.titleAr = '',
    this.summaryEn = '',
    this.summaryAr = '',
    this.group = '',
    this.groupEn = '',
    this.groupAr = '',
  });

  final String key;
  final String path;
  final String titleEn;
  final String titleAr;
  final String summaryEn;
  final String summaryAr;

  /// The key of its group, and the group's names.
  final String group;
  final String groupEn;
  final String groupAr;

  static String _in(String? lang, String en, String ar) =>
      lang == 'ar' && ar.isNotEmpty ? ar : en;

  String titleFor(String? lang) => _in(lang, titleEn, titleAr);

  String summaryFor(String? lang) => _in(lang, summaryEn, summaryAr);

  String groupFor(String? lang) => _in(lang, groupEn, groupAr);

  factory SiteToolItem.fromJson(Map json) {
    String text(String key) => '${json[key] ?? ''}'.trim();
    return SiteToolItem(
      key: text('key'),
      path: text('path'),
      titleEn: text('title_en'),
      titleAr: text('title_ar'),
      summaryEn: text('summary_en'),
      summaryAr: text('summary_ar'),
      group: text('group'),
      groupEn: text('group_en'),
      groupAr: text('group_ar'),
    );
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
