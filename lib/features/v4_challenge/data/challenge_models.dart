import '../../v4_patient_api/patient_api_models.dart' as v4;

int? _int(dynamic v) => v is num ? v.round() : int.tryParse('${v ?? ''}');

String? _text(dynamic v) {
  final text = v?.toString().trim() ?? '';
  return text.isEmpty || text == 'null' ? null : text;
}

DateTime? _date(dynamic v) => v == null ? null : DateTime.tryParse('$v');

dynamic _data(dynamic body) => body is Map ? body['data'] : null;

List<T> _list<T extends Object>(dynamic raw, T? Function(dynamic) parse) =>
    raw is List ? raw.map(parse).whereType<T>().toList() : const [];

enum ChallengeStage {
  /// Not opened yet: the questions are not sent.
  ready,

  /// Opened: the server's clock is running.
  started,

  /// Marked: my answers, the right ones and the explanations are here.
  finished,
}

class ChallengeQuestion {
  const ChallengeQuestion({
    required this.id,
    required this.text,
    required this.options,
    this.textAr,
    this.optionsAr = const [],
    this.myAnswer,
    this.correct,
    this.explanation,
    this.explanationAr,
  });

  final int id;
  final String text;
  final String? textAr;
  final List<String> options;
  final List<String> optionsAr;

  /// Places in [options], 0 for the first; null until it is marked, and
  /// [myAnswer] also when I left the question out.
  final int? myAnswer;
  final int? correct;
  final String? explanation;
  final String? explanationAr;

  bool get isRight => correct != null && myAnswer == correct;

  /// The question has no text in [lang], so it shows in English.
  bool isEnglishIn(String lang) => lang == 'ar' && textAr == null;

  String textFor(String lang) => lang == 'ar' ? textAr ?? text : text;

  /// Arabic only when every option has it, so an index always means the
  /// same option.
  List<String> optionsFor(String lang) =>
      lang == 'ar' && optionsAr.length == options.length ? optionsAr : options;

  String? explanationFor(String lang) =>
      lang == 'ar' ? explanationAr ?? explanation : explanation;

  static ChallengeQuestion? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _int(raw['id']);
    final text = _text(raw['question']);
    final options = raw['options'];
    if (id == null || text == null || options is! List) return null;
    final arabic = raw['options_ar'];
    return ChallengeQuestion(
      id: id,
      text: text,
      textAr: _text(raw['question_ar']),
      options: [for (final o in options) '$o'],
      optionsAr: [
        if (arabic is List)
          for (final o in arabic) '$o',
      ],
      myAnswer: _int(raw['my_answer']),
      correct: _int(raw['correct']),
      explanation: _text(raw['explanation']),
      explanationAr: _text(raw['explanation_ar']),
    );
  }
}

class ChallengeResult {
  const ChallengeResult({
    required this.score,
    required this.total,
    this.seconds = 0,
    this.points = 0,
    this.rank,
  });

  /// Right answers.
  final int score;
  final int total;
  final int seconds;

  /// Added to my score in the app; 0 while the doctor's points rule is off.
  final int points;

  /// Null with no right answer, or while my name is hidden.
  final int? rank;

  static ChallengeResult? fromJson(dynamic raw) => raw is Map
      ? ChallengeResult(
          score: _int(raw['score']) ?? 0,
          total: _int(raw['total']) ?? 0,
          seconds: _int(raw['seconds']) ?? 0,
          points: _int(raw['points']) ?? 0,
          rank: _int(raw['rank']),
        )
      : null;
}

/// This week's challenge, as it stands for me.
class Challenge {
  const Challenge({
    required this.id,
    required this.title,
    required this.stage,
    this.titleAr,
    this.sourceNote,
    this.sourceUrl,
    this.endsAt,
    this.startedAt,
    this.questionsCount = 0,
    this.players = 0,
    this.result,
    this.questions = const [],
  });

  final int id;
  final String title;
  final String? titleAr;
  final ChallengeStage stage;

  /// The guideline the questions come from, and its page on the website.
  final String? sourceNote;
  final String? sourceUrl;

  /// The first moment after the last day.
  final DateTime? endsAt;

  /// When I opened the questions: the server's clock runs from here.
  final DateTime? startedAt;
  final int questionsCount;

  /// Doctors who have finished it.
  final int players;
  final ChallengeResult? result;
  final List<ChallengeQuestion> questions;

  String titleFor(String lang) => lang == 'ar' ? titleAr ?? title : title;

  /// The last day it can be answered, on this phone's calendar.
  DateTime? get lastDay =>
      endsAt?.toLocal().subtract(const Duration(minutes: 1));

  bool isOver(DateTime now) => endsAt != null && !now.isBefore(endsAt!);

  /// Null in a week with no approved challenge.
  static Challenge? fromResponse(dynamic body) {
    final data = _data(body);
    if (data is! Map) return null;
    final id = _int(data['id']);
    final title = _text(data['title']);
    final stage = ChallengeStage.values.asNameMap()['${data['state']}'];
    if (id == null || title == null || stage == null) return null;
    final questions = _list(data['questions'], ChallengeQuestion.fromJson);
    return Challenge(
      id: id,
      title: title,
      titleAr: _text(data['title_ar']),
      stage: stage,
      sourceNote: _text(data['source_note']),
      sourceUrl: _text(data['source_url']),
      endsAt: _date(data['ends_at']),
      startedAt: _date(data['started_at']),
      questionsCount: _int(data['questions_count']) ?? questions.length,
      players: _int(data['players']) ?? 0,
      result: ChallengeResult.fromJson(data['result']),
      questions: questions,
    );
  }
}

enum LeaderboardPeriod { week, all }

/// One doctor's place.
class LeaderboardPlace {
  const LeaderboardPlace({
    required this.rank,
    required this.doctorId,
    required this.name,
    required this.points,
    required this.seconds,
    this.image,
    this.center,
    this.isMe = false,
  });

  /// Equal results share one; one can be missing.
  final int rank;
  final int doctorId;
  final String name;
  final String? image;
  final v4.Center? center;

  /// Right answers.
  final int points;
  final int seconds;
  final bool isMe;

  static LeaderboardPlace? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final doctor = raw['doctor'];
    final rank = _int(raw['rank']);
    final id = doctor is Map ? _int(doctor['id']) : null;
    if (rank == null || id == null) return null;
    return LeaderboardPlace(
      rank: rank,
      doctorId: id,
      name: _text(doctor['full_name']) ?? '',
      image: _text(doctor['image']),
      center: v4.Center.fromJson(doctor['center']),
      points: _int(raw['points']) ?? 0,
      seconds: _int(raw['seconds']) ?? 0,
      isMe: raw['is_me'] == true,
    );
  }
}

class Leaderboard {
  const Leaderboard({
    this.top = const [],
    this.myRank,
    this.myPoints = 0,
    this.mySeconds = 0,
    this.hidden = false,
    this.hiddenCount = 0,
  });

  final List<LeaderboardPlace> top;

  /// Null while [hidden], or before my first right answer.
  final int? myRank;
  final int myPoints;
  final int mySeconds;

  /// I chose not to show my name.
  final bool hidden;

  /// Doctors with a result who do not show their name, me included.
  final int hiddenCount;

  static Leaderboard? fromResponse(dynamic body) {
    final data = _data(body);
    if (data is! Map) return null;
    final me = data['me'] is Map ? data['me'] as Map : const {};
    return Leaderboard(
      top: _list(data['top'], LeaderboardPlace.fromJson),
      myRank: _int(me['rank']),
      myPoints: _int(me['points']) ?? 0,
      mySeconds: _int(me['seconds']) ?? 0,
      hidden: me['hidden'] == true,
      hiddenCount: _int(data['hidden_count']) ?? 0,
    );
  }
}
