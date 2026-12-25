import 'dart:convert';

import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_form/domain/computed_details.dart' show displayNumber;
import '../../v4_form/domain/form_models.dart' show AnswerState, OptionLabel;
import '../../v4_form/domain/reading_moment.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../data/my_research_api.dart';

/// A stored value as text. Readings (`{timestamp, value}`) and lists the
/// server sends as JSON read as "value · date", never as raw JSON.
String formatRevisionValue(String raw) {
  final t = raw.trim();
  if (!t.startsWith('{') && !t.startsWith('[')) return raw;
  Object? decoded;
  try {
    decoded = jsonDecode(t);
  } catch (_) {
    return raw;
  }
  String one(Object? e) {
    if (e is Map && e.containsKey('value')) {
      final ts = e['timestamp']?.toString();
      final day = ReadingMoment.isChosen(ts)
          ? ts!.trim().substring(0, 10)
          : null;
      return [displayNumber(e['value']), ?day].join(' · ');
    }
    return e.toString();
  }

  if (decoded is List) return decoded.map(one).join('\n');
  return one(decoded);
}

typedef AnswerHistoryLoader = Future<List<AnswerRevision>> Function();

/// Opens an answer's history (spec 5.3).
Future<void> showAnswerHistory(
  BuildContext context, {
  required String question,
  required AnswerHistoryLoader load,
  Map<String, String> episodes = const {},
  Map<String, OptionLabel> optionLabels = const {},
}) {
  unawaited(AppAnalytics.track('answer_history_opened', const {}));
  return showCentersSheet<void>(
    context,
    builder: (_) => NewLookTheme(
      child: AnswerHistorySheet(
        question: question,
        load: load,
        episodes: episodes,
        optionLabels: optionLabels,
      ),
    ),
  );
}

/// Value, who, when and the source of every change. Values this user may
/// not see show as hidden (the server decides).
class AnswerHistorySheet extends StatefulWidget {
  const AnswerHistorySheet({
    super.key,
    required this.question,
    required this.load,
    this.episodes = const {},
    this.optionLabels = const {},
  });

  /// The shown words of the question's options.
  final Map<String, OptionLabel> optionLabels;

  final String question;
  final AnswerHistoryLoader load;

  /// Names by episode id: the same question is answered once in each.
  final Map<String, String> episodes;

  @override
  State<AnswerHistorySheet> createState() => _AnswerHistorySheetState();
}

class _AnswerHistorySheetState extends State<AnswerHistorySheet> {
  List<AnswerRevision>? _items;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      // The server sends oldest first; the latest change goes on top.
      final items = (await widget.load()).reversed.toList();
      if (mounted) setState(() => _items = items);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  /// Every option in the value with its own words.
  String _shown(String raw) {
    final lang = context.currentLocale?.languageCode ?? 'en';
    return formatRevisionValue(raw)
        .split('\n')
        .map(
          (line) =>
              widget.optionLabels[line]?.of(lang) ??
              line
                  .split(', ')
                  .map((v) => widget.optionLabels[v]?.of(lang) ?? v)
                  .join(', '),
        )
        .join('\n');
  }

  static const _sources = {
    'manual': 'Entered by hand',
    'ai_draft': 'AI draft',
    'query_fix': 'Query fix',
    'migration': 'Moved from the old app',
    'voice': 'Voice entry',
    'carried': 'Carried from an earlier episode',
  };

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final items = _items;
    final date = context.nlDates('d MMM yyyy, HH:mm');
    return SingleChildScrollView(
      key: const ValueKey('answer-history-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('History'),
            style: type.label.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          Text(widget.question, style: type.small.copyWith(color: c.muted)),
          const SizedBox(height: 14),
          if (_failed) ...[
            NLNotice(
              text: context.tr("Couldn't load. Try again."),
              icon: Icons.warning_amber_rounded,
            ),
            const SizedBox(height: 10),
            NLSecondaryButton(
              key: const ValueKey('answer-history-retry'),
              label: context.tr('Retry'),
              icon: Icons.refresh_rounded,
              onPressed: _load,
            ),
          ] else if (items == null)
            for (var i = 0; i < 3; i++)
              Container(
                height: 48,
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: c.segmentTrack,
                  borderRadius: BorderRadius.circular(NewLookMetrics.radius),
                ),
              )
          else if (items.isEmpty)
            Text(
              context.tr('No changes yet.'),
              style: type.body.copyWith(color: c.muted),
            )
          else ...[
            // The list keeps names and IDs hidden for everybody, also the
            // doctor of the case, who would take the stars for the answer.
            if (items.any((r) => '${r.value ?? ''}'.contains('**')))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  context.tr('Names and IDs are partly hidden here.'),
                  key: const ValueKey('answer-history-hidden'),
                  style: type.small.copyWith(color: c.muted),
                ),
              ),
            for (final r in items)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.hairline)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.hidden
                          ? context.tr('Value hidden')
                          : (r.value == null
                                    ? null
                                    : _shown(r.value!)) ??
                                (r.state != null &&
                                        r.state != AnswerState.answered
                                    ? context.tr(AnswerState.label(r.state!))
                                    : context.tr('No answer')),
                      style: type.body.copyWith(
                        color: r.hidden ? c.muted : c.text,
                        fontStyle: r.hidden ? FontStyle.italic : null,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        ?widget.episodes[r.episodeId],
                        ?r.who,
                        if (r.at != null) date.format(r.at!.toLocal()),
                        context.tr(_sources[r.source] ?? r.source),
                      ].join(' · '),
                      style: type.small.copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
