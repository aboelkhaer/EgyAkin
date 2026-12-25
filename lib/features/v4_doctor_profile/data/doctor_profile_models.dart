import '../../v4_patient_api/patient_api_models.dart' as v4;

int? _int(dynamic v) => v is num ? v.round() : int.tryParse('${v ?? ''}');

/// Null for a missing or blank value, never the text "null".
String? _text(dynamic v) {
  final text = v?.toString().trim() ?? '';
  return text.isEmpty || text == 'null' ? null : text;
}

DateTime? _date(dynamic v) => v == null ? null : DateTime.tryParse('$v');

List<T> _list<T extends Object>(dynamic raw, T? Function(dynamic) parse) =>
    raw is List ? raw.map(parse).whereType<T>().toList() : const [];

dynamic _data(dynamic body) => body is Map ? body['data'] : null;

/// The parts of a profile a doctor can show or hide.
abstract final class ProfileSection {
  static const about = 'about';
  static const positions = 'positions';
  static const education = 'education';
  static const interests = 'interests';
  static const research = 'research';
  static const papers = 'papers';
  static const certificates = 'certificates';
  static const achievements = 'achievements';
  static const posts = 'posts';

  /// My name on the weekly challenge leaderboard. Shown or hidden like the
  /// parts above, but not a part of the profile page.
  static const leaderboard = 'leaderboard';
}

/// Text the server sends in both languages.
class ProfileLabel {
  const ProfileLabel({required this.key, required this.label, this.labelAr});

  final String key;
  final String label;
  final String? labelAr;

  String labelFor(String lang) => lang == 'ar' ? (labelAr ?? label) : label;

  static ProfileLabel? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final key = _text(raw['code'] ?? raw['key']);
    if (key == null) return null;
    return ProfileLabel(
      key: key,
      label: _text(raw['label']) ?? key,
      labelAr: _text(raw['label_ar']),
    );
  }
}

class ProfileHeader {
  const ProfileHeader({
    required this.fullName,
    this.firstName,
    this.lastName,
    this.image,
    this.headline,
    this.specialty,
    this.job,
    this.highestDegree,
    this.workingPlace,
    this.governorate,
    this.country,
    this.center,
    this.verified = false,
  });

  final String fullName;
  final String? firstName;
  final String? lastName;
  final String? image;
  final String? headline;
  final String? specialty;
  final String? job;
  final String? highestDegree;
  final String? workingPlace;
  final String? governorate;
  final String? country;
  final v4.Center? center;

  /// The syndicate card is verified.
  final bool verified;

  /// The center's name in [lang], else the typed workplace.
  String? workplaceFor(String lang) => center?.nameFor(lang) ?? workingPlace;

  static ProfileHeader fromJson(dynamic raw) {
    final map = raw is Map ? raw : const {};
    final first = _text(map['name']);
    final last = _text(map['lname']);
    return ProfileHeader(
      fullName: _text(map['full_name']) ?? [?first, ?last].join(' '),
      firstName: first,
      lastName: last,
      image: _text(map['image']),
      headline: _text(map['headline']),
      specialty: _text(map['specialty']),
      job: _text(map['job']),
      highestDegree: _text(map['highest_degree']),
      workingPlace: _text(map['working_place']),
      governorate: _text(map['governorate']),
      country: _text(map['country']),
      center: v4.Center.fromJson(map['center']),
      verified: map['verified'] == true,
    );
  }
}

/// One job, now or before.
class ProfilePosition {
  const ProfilePosition({
    required this.id,
    required this.title,
    this.organisation,
    this.center,
    this.fromYear,
    this.toYear,
    this.current = false,
  });

  final int id;
  final String title;
  final String? organisation;
  final v4.Center? center;
  final int? fromYear;
  final int? toYear;
  final bool current;

  String? placeFor(String lang) => center?.nameFor(lang) ?? organisation;

  static ProfilePosition? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _int(raw['id']);
    final title = _text(raw['title']);
    if (id == null || title == null) return null;
    return ProfilePosition(
      id: id,
      title: title,
      organisation: _text(raw['organisation']),
      center: v4.Center.fromJson(raw['center']),
      fromYear: _int(raw['from_year']),
      toYear: _int(raw['to_year']),
      current: raw['current'] == true,
    );
  }
}

class ProfileEducation {
  const ProfileEducation({
    required this.id,
    required this.degree,
    this.institution,
    this.year,
  });

  final int id;
  final String degree;
  final String? institution;
  final int? year;

  static ProfileEducation? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _int(raw['id']);
    final degree = _text(raw['degree']);
    if (id == null || degree == null) return null;
    return ProfileEducation(
      id: id,
      degree: degree,
      institution: _text(raw['institution']),
      year: _int(raw['year']),
    );
  }
}

/// What to save for one job. Every field is sent, so a cleared one is
/// cleared on the server too.
class PositionDraft {
  const PositionDraft({
    required this.title,
    this.organisation,
    this.centerId,
    this.fromYear,
    this.toYear,
    this.current = false,
  });

  final String title;
  final String? organisation;
  final String? centerId;
  final int? fromYear;
  final int? toYear;
  final bool current;

  Map<String, Object?> toBody() => {
    'title': title.trim(),
    'organisation': _text(organisation),
    'center_id': _int(centerId),
    'from_year': fromYear,
    'to_year': current ? null : toYear,
    'current': current,
  };
}

/// What to save for one degree.
class EducationDraft {
  const EducationDraft({
    required this.degree,
    required this.institution,
    this.year,
  });

  final String degree;
  final String institution;
  final int? year;

  Map<String, Object?> toBody() => {
    'degree': degree.trim(),
    'institution': institution.trim(),
    'year': year,
  };
}

class ProfileResearch {
  const ProfileResearch({
    this.cases = 0,
    this.completeCases = 0,
    this.completenessPct,
    this.studies = 0,
    this.certificates,
  });

  final int cases;
  final int completeCases;
  final int? completenessPct;
  final int studies;

  /// Null when the doctor hides certificates.
  final int? certificates;

  static ProfileResearch? fromJson(dynamic raw) => raw is Map
      ? ProfileResearch(
          cases: _int(raw['cases']) ?? 0,
          completeCases: _int(raw['complete_cases']) ?? 0,
          completenessPct: _int(raw['completeness_pct']),
          studies: _int(raw['studies']) ?? 0,
          certificates: _int(raw['certificates']),
        )
      : null;
}

/// A paper on a profile: the registry's (it used the doctor's cases), one
/// the doctor confirmed from PubMed, or one typed by hand.
class ProfilePaper {
  const ProfilePaper({
    required this.title,
    this.id,
    this.source,
    this.type,
    this.journal,
    this.year,
    this.authors,
    this.url,
    this.doi,
    this.ownUrl,
    this.canEdit = false,
  });

  final String title;

  /// Null for a registry paper: the doctor did not add it.
  final int? id;

  /// `registry`, `pubmed` or `manual`.
  final String? source;

  /// `paper`, `poster`, `abstract` or `thesis`.
  final String? type;
  final String? journal;
  final int? year;
  final String? authors;

  /// Where the paper opens: its own link, else the one made from the DOI.
  final String? url;

  /// The rest comes only with my own list, see `MyPapers`.
  final String? doi;

  /// The link the doctor typed.
  final String? ownUrl;

  /// Typed by hand. PubMed's details stay as PubMed has them.
  final bool canEdit;

  bool get usedMyCases => source == 'registry';

  static ProfilePaper? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final title = _text(raw['title']);
    if (title == null) return null;
    return ProfilePaper(
      title: title,
      id: _int(raw['id']),
      source: _text(raw['source']),
      type: _text(raw['type']),
      journal: _text(raw['journal']),
      year: _int(raw['year']),
      authors: _text(raw['authors']),
      url: _text(raw['url']),
      doi: _text(raw['doi']),
      ownUrl: _text(raw['own_url']),
      canEdit: raw['can_edit'] == true,
    );
  }
}

class ProfileCertificate {
  const ProfileCertificate({
    this.kind,
    this.periodFrom,
    this.periodTo,
    this.issuedAt,
    this.checkUrl,
  });

  final String? kind;
  final DateTime? periodFrom;
  final DateTime? periodTo;
  final DateTime? issuedAt;

  /// The public check page; only sent to the certificate's owner.
  final String? checkUrl;

  static ProfileCertificate? fromJson(dynamic raw) => raw is Map
      ? ProfileCertificate(
          kind: _text(raw['kind']),
          periodFrom: _date(raw['period_from']),
          periodTo: _date(raw['period_to']),
          issuedAt: _date(raw['issued_at']),
          checkUrl: _text(raw['check_url']),
        )
      : null;
}

class ProfileAchievement {
  const ProfileAchievement({required this.name, this.description, this.image});

  final String name;
  final String? description;
  final String? image;

  static ProfileAchievement? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final name = _text(raw['name']);
    if (name == null) return null;
    return ProfileAchievement(
      name: name,
      description: _text(raw['description']),
      image: _text(raw['image']),
    );
  }
}

class ProfilePost {
  const ProfilePost({
    required this.id,
    this.content,
    this.hasMedia = false,
    this.likes = 0,
    this.comments = 0,
    this.createdAt,
  });

  final int id;
  final String? content;
  final bool hasMedia;
  final int likes;
  final int comments;
  final DateTime? createdAt;

  static ProfilePost? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _int(raw['id']);
    if (id == null) return null;
    final media = raw['media_path'];
    return ProfilePost(
      id: id,
      content: _text(raw['content']),
      hasMedia: media is List ? media.isNotEmpty : _text(media) != null,
      likes: _int(raw['likes_count']) ?? 0,
      comments: _int(raw['comments_count']) ?? 0,
      createdAt: _date(raw['created_at']),
    );
  }
}

class ProfileCounts {
  const ProfileCounts({
    this.posts,
    this.followers = 0,
    this.following = 0,
    this.points = 0,
  });

  /// Null when the doctor hides community posts.
  final int? posts;
  final int followers;
  final int following;
  final int points;

  ProfileCounts withFollowers(int value) => ProfileCounts(
    posts: posts,
    followers: value < 0 ? 0 : value,
    following: following,
    points: points,
  );

  static ProfileCounts fromJson(dynamic raw) {
    final map = raw is Map ? raw : const {};
    return ProfileCounts(
      posts: _int(map['posts']),
      followers: _int(map['followers']) ?? 0,
      following: _int(map['following']) ?? 0,
      points: _int(map['points']) ?? 0,
    );
  }
}

/// How the signed-in doctor and this doctor follow each other.
class FollowState {
  const FollowState({
    this.isFollowing = false,
    this.followsMe = false,
    this.canFollow = true,
    this.canMessage = true,
  });

  final bool isFollowing;
  final bool followsMe;
  final bool canFollow;

  /// False when this doctor takes messages only from the people they chose.
  final bool canMessage;

  /// An existing follow can always be undone.
  bool get showsButton => canFollow || isFollowing;

  FollowState withFollowing(bool value) => FollowState(
    isFollowing: value,
    followsMe: followsMe,
    canFollow: canFollow,
    canMessage: canMessage,
  );

  static FollowState? fromJson(dynamic raw) => raw is Map
      ? FollowState(
          isFollowing: raw['is_following'] == true,
          followsMe: raw['follows_me'] == true,
          canFollow: raw['can_follow'] != false,
          canMessage: raw['can_message'] != false,
        )
      : null;
}

/// The answer to following or unfollowing a doctor.
class FollowResult {
  const FollowResult({required this.follow, this.followers});

  final FollowState follow;
  final int? followers;

  static FollowResult? fromResponse(dynamic body) {
    final data = _data(body);
    final follow = FollowState.fromJson(data is Map ? data['follow'] : null);
    return follow == null
        ? null
        : FollowResult(follow: follow, followers: _int(data['followers']));
  }
}

/// Who sees what on my own profile.
class ProfileSettings {
  const ProfileSettings({
    this.publicProfile = false,
    this.canPublish = false,
    this.publicUrl,
    this.previewUrl,
    this.privacy = const {},
  });

  final bool publicProfile;

  /// False until the syndicate card is verified.
  final bool canPublish;
  final String? publicUrl;

  /// The public page as it is now, on or off; for the doctor only, one hour.
  final String? previewUrl;

  /// Section key → `app` or `nobody`.
  final Map<String, String> privacy;

  bool isShown(String section) => privacy[section] != 'nobody';

  static ProfileSettings? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final privacy = raw['privacy'];
    return ProfileSettings(
      publicProfile: raw['public_profile'] == true,
      canPublish: raw['can_publish'] == true,
      publicUrl: _text(raw['public_url']),
      previewUrl: _text(raw['preview_url']),
      privacy: {
        if (privacy is Map)
          for (final e in privacy.entries) '${e.key}': '${e.value}',
      },
    );
  }
}

/// How full my own profile is, and what to add next.
class ProfileCompleteness {
  const ProfileCompleteness({required this.percent, this.missing = const []});

  final int percent;

  /// Still to do; the server's next step first.
  final List<ProfileLabel> missing;

  static ProfileCompleteness? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final items = raw['items'];
    final missing = _list(
      items is List
          ? items.where((e) => e is Map && e['done'] != true).toList()
          : null,
      ProfileLabel.fromJson,
    );
    final next = ProfileLabel.fromJson(raw['next']);
    return ProfileCompleteness(
      percent: (_int(raw['percent']) ?? 0).clamp(0, 100),
      missing: [?next, ...missing.where((e) => e.key != next?.key)],
    );
  }
}

/// A doctor's professional profile, mine or another doctor's.
class DoctorProfile {
  const DoctorProfile({
    required this.id,
    required this.header,
    this.isMe = false,
    this.about,
    this.positions = const [],
    this.education = const [],
    this.interests = const [],
    this.research,
    this.orcid,
    this.papers = const [],
    this.certificates = const [],
    this.achievements = const [],
    this.recentPosts = const [],
    this.counts = const ProfileCounts(),
    this.follow,
    this.publicUrl,
    this.settings,
    this.completeness,
  });

  final int id;
  final bool isMe;
  final ProfileHeader header;
  final String? about;
  final List<ProfilePosition> positions;
  final List<ProfileEducation> education;
  final List<ProfileLabel> interests;

  /// Null when hidden, or when the reader's own card is not verified.
  final ProfileResearch? research;
  final String? orcid;
  final List<ProfilePaper> papers;
  final List<ProfileCertificate> certificates;
  final List<ProfileAchievement> achievements;
  final List<ProfilePost> recentPosts;
  final ProfileCounts counts;

  /// Null on my own profile.
  final FollowState? follow;

  /// The page anyone can open; null while it is off.
  final String? publicUrl;

  /// Only on my own profile.
  final ProfileSettings? settings;
  final ProfileCompleteness? completeness;

  DoctorProfile withFollow(FollowState follow, {int? followers}) =>
      DoctorProfile(
        id: id,
        isMe: isMe,
        header: header,
        about: about,
        positions: positions,
        education: education,
        interests: interests,
        research: research,
        orcid: orcid,
        papers: papers,
        certificates: certificates,
        achievements: achievements,
        recentPosts: recentPosts,
        counts: followers == null ? counts : counts.withFollowers(followers),
        follow: follow,
        publicUrl: publicUrl,
        settings: settings,
        completeness: completeness,
      );

  static DoctorProfile? fromResponse(dynamic body) {
    final data = _data(body);
    if (data is! Map) return null;
    final id = _int(data['id']);
    if (id == null) return null;
    return DoctorProfile(
      id: id,
      isMe: data['is_me'] == true,
      header: ProfileHeader.fromJson(data['header']),
      about: _text(data['about']),
      positions: _list(data['positions'], ProfilePosition.fromJson),
      education: _list(data['education'], ProfileEducation.fromJson),
      interests: _list(data['interests'], ProfileLabel.fromJson),
      research: ProfileResearch.fromJson(data['research']),
      orcid: _text(data['orcid']),
      papers: _list(data['papers'], ProfilePaper.fromJson),
      certificates: _list(data['certificates'], ProfileCertificate.fromJson),
      achievements: _list(data['achievements'], ProfileAchievement.fromJson),
      recentPosts: _list(data['recent_posts'], ProfilePost.fromJson),
      counts: ProfileCounts.fromJson(data['counts']),
      follow: FollowState.fromJson(data['follow']),
      publicUrl: _text(data['public_url']),
      settings: ProfileSettings.fromJson(data['settings']),
      completeness: ProfileCompleteness.fromJson(data['completeness']),
    );
  }
}

/// One doctor in a list of followers, followed doctors or suggestions.
class DoctorCard {
  const DoctorCard({
    required this.id,
    required this.fullName,
    this.image,
    this.headline,
    this.specialty,
    this.workingPlace,
    this.center,
    this.verified = false,
    this.isMe = false,
    this.isFollowing = false,
  });

  final int id;
  final String fullName;
  final String? image;
  final String? headline;
  final String? specialty;
  final String? workingPlace;
  final v4.Center? center;
  final bool verified;
  final bool isMe;
  final bool isFollowing;

  /// The headline, else what the doctor does and where.
  String? subtitleFor(String lang) {
    if (headline != null) return headline;
    final parts = [?specialty, ?(center?.nameFor(lang) ?? workingPlace)];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  DoctorCard withFollowing(bool value) => DoctorCard(
    id: id,
    fullName: fullName,
    image: image,
    headline: headline,
    specialty: specialty,
    workingPlace: workingPlace,
    center: center,
    verified: verified,
    isMe: isMe,
    isFollowing: value,
  );

  static DoctorCard? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _int(raw['id']);
    if (id == null) return null;
    return DoctorCard(
      id: id,
      fullName: _text(raw['full_name']) ?? '',
      image: _text(raw['image']),
      headline: _text(raw['headline']),
      specialty: _text(raw['specialty']),
      workingPlace: _text(raw['working_place']),
      center: v4.Center.fromJson(raw['center']),
      verified: raw['verified'] == true,
      isMe: raw['is_me'] == true,
      isFollowing: raw['is_following'] == true,
    );
  }

  static List<DoctorCard> listFromResponse(dynamic body) =>
      _list(_data(body), DoctorCard.fromJson);
}

/// One page of doctors.
class DoctorCardPage {
  const DoctorCardPage({
    this.items = const [],
    this.meta = const v4.PageMeta(),
  });

  final List<DoctorCard> items;
  final v4.PageMeta meta;

  static DoctorCardPage fromResponse(dynamic body) => DoctorCardPage(
    items: DoctorCard.listFromResponse(body),
    meta: v4.PageMeta.fromJson(body is Map ? body['meta'] : null),
  );
}

/// What a doctor can pick from when filling the profile.
class ProfileOptions {
  const ProfileOptions({
    this.interests = const [],
    this.sections = const [],
    this.publicSections = const {},
    this.headlineLimit = 120,
    this.aboutLimit = 2000,
    this.interestsLimit = 15,
  });

  final List<ProfileLabel> interests;
  final List<ProfileLabel> sections;

  /// Keys of the sections the public page can show.
  final Set<String> publicSections;
  final int headlineLimit;
  final int aboutLimit;
  final int interestsLimit;

  static ProfileOptions fromResponse(dynamic body) {
    final data = _data(body);
    final map = data is Map ? data : const {};
    final sections = map['sections'];
    final limits = map['limits'] is Map ? map['limits'] as Map : const {};
    return ProfileOptions(
      interests: _list(map['interests'], ProfileLabel.fromJson),
      sections: _list(sections, ProfileLabel.fromJson),
      publicSections: {
        if (sections is List)
          for (final s in sections)
            if (s is Map && s['on_public_page'] == true) '${s['key']}',
      },
      headlineLimit: _int(limits['headline']) ?? 120,
      aboutLimit: _int(limits['about']) ?? 2000,
      interestsLimit: _int(limits['interests']) ?? 15,
    );
  }
}
