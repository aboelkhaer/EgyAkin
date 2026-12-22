import 'doctor_profile_models.dart';

int? _int(dynamic v) => v is num ? v.round() : int.tryParse('${v ?? ''}');

String? _text(dynamic v) {
  final text = v?.toString().trim() ?? '';
  return text.isEmpty || text == 'null' ? null : text;
}

dynamic _data(dynamic body) => body is Map ? body['data'] : null;

List<T> _list<T extends Object>(dynamic raw, T? Function(dynamic) parse) =>
    raw is List ? raw.map(parse).whereType<T>().toList() : const [];

/// How a PubMed search looks for a doctor.
enum PaperSearchBy { orcid, name }

/// What a search starts from, or what one searched for.
class PaperSearchTerms {
  const PaperSearchTerms({
    this.by = PaperSearchBy.name,
    this.orcid,
    this.name,
    this.affiliation,
  });

  final PaperSearchBy by;
  final String? orcid;
  final String? name;

  /// A country, city or hospital that narrows a search by name.
  final String? affiliation;

  static PaperSearchTerms fromJson(dynamic raw) {
    final map = raw is Map ? raw : const {};
    return PaperSearchTerms(
      by: map['by'] == 'orcid' ? PaperSearchBy.orcid : PaperSearchBy.name,
      orcid: _text(map['orcid']),
      name: _text(map['name']),
      affiliation: _text(map['affiliation']),
    );
  }
}

/// The papers I added myself. The registry's papers that used my cases are
/// on the profile only.
class MyPapers {
  const MyPapers({
    this.papers = const [],
    this.search = const PaperSearchTerms(),
    this.types = const [],
    this.max,
    this.message,
  });

  final List<ProfilePaper> papers;
  final PaperSearchTerms search;
  final List<ProfileLabel> types;

  /// How many papers one doctor can list.
  final int? max;

  /// What the server says about a save, e.g. "1 paper added.".
  final String? message;

  bool get isFull => max != null && papers.length >= max!;

  static MyPapers? fromResponse(dynamic body) {
    final data = _data(body);
    if (data is! Map) return null;
    return MyPapers(
      papers: _list(data['papers'], ProfilePaper.fromJson),
      search: PaperSearchTerms.fromJson(data['search']),
      types: _list(data['types'], ProfileLabel.fromJson),
      max: _int(data['max']),
      message: _text((body as Map)['message']),
    );
  }
}

/// A paper on PubMed that may be mine.
class FoundPaper {
  const FoundPaper({
    required this.pmid,
    required this.title,
    this.journal,
    this.year,
    this.authors,
    this.url,
    this.added = false,
  });

  final int pmid;
  final String title;
  final String? journal;
  final int? year;
  final String? authors;
  final String? url;

  /// Already in my list.
  final bool added;

  static FoundPaper? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final pmid = _int(raw['pmid']);
    final title = _text(raw['title']);
    if (pmid == null || title == null) return null;
    return FoundPaper(
      pmid: pmid,
      title: title,
      journal: _text(raw['journal']),
      year: _int(raw['year']),
      authors: _text(raw['authors']),
      url: _text(raw['url']),
      added: raw['added'] == true,
    );
  }
}

class PaperSearchResult {
  const PaperSearchResult({
    this.searched = const PaperSearchTerms(),
    this.papers = const [],
    this.more = false,
  });

  final PaperSearchTerms searched;
  final List<FoundPaper> papers;

  /// PubMed has more than it sent: the search needs narrowing.
  final bool more;

  static PaperSearchResult? fromResponse(dynamic body) {
    final data = _data(body);
    if (data is! Map) return null;
    return PaperSearchResult(
      searched: PaperSearchTerms.fromJson(data['searched']),
      papers: _list(data['papers'], FoundPaper.fromJson),
      more: data['more'] == true,
    );
  }
}

/// What to save for a paper typed by hand. Every field is sent, so a cleared
/// one is cleared on the server too.
class PaperDraft {
  const PaperDraft({
    required this.title,
    required this.type,
    this.journal,
    this.year,
    this.authors,
    this.doi,
    this.url,
  });

  final String title;
  final String type;
  final String? journal;
  final int? year;
  final String? authors;
  final String? doi;
  final String? url;

  Map<String, Object?> toBody() => {
    'title': title.trim(),
    'type': type,
    'journal': _text(journal),
    'year': year,
    'authors': _text(authors),
    'doi': _text(doi),
    'url': _text(url),
  };
}
