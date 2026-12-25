import 'package:egy_akin/features/agreements/agreements.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../data/ai_draft_api.dart';
import '../data/ai_inputs.dart';
import '../data/pending_ai_draft.dart';
import '../domain/ai_draft.dart';
import 'add_data_sheet.dart';
import 'ai_draft_review_cubit.dart';
import 'ai_draft_review_page.dart';
import 'guided_discharge_page.dart';

/// Everything the Add data entry points share (patient file, quick
/// buttons, section headers).
class AiEntry {
  AiEntry({
    required this.api,
    required this.patientId,
    this.episodes = const [],
    this.episodeId,
    PendingAiDraftStore? store,
    AiRecorder Function()? recorder,
    AiFilePicker? picker,
    this.track = _noTrack,
    this.guided = true,
  }) : store = store ?? const PrefsPendingAiDraftStore(),
       recorder = recorder ?? PluginAiRecorder.new,
       picker = picker ?? const PluginAiFilePicker();

  final AiDraftApi api;
  final String patientId;
  final List<AiEpisodeChoice> episodes;
  final String? episodeId;
  final PendingAiDraftStore store;
  final AiRecorder Function() recorder;
  final AiFilePicker picker;
  final AiTrack track;

  /// Offer guided discharge from the sheet.
  final bool guided;

  /// Add data sheet → review. True once something was applied. With
  /// [sectionIds] only those sections of [episodeId] are filled.
  Future<bool> addData(
    BuildContext context, {
    AddDataOption? option,
    List<String> sectionIds = const [],
    String? episodeId,
  }) async {
    if (!await Agreements.ensure(context, Agreement.ai) || !context.mounted) {
      return false;
    }
    var openGuided = false;
    var kept = false;
    String? guidedEpisode;
    final fixed = sectionIds.isNotEmpty;
    final draft = await showAddDataSheet(
      context,
      api: api,
      patientId: patientId,
      episodes: fixed ? const [] : episodes,
      episodeId: episodeId ?? this.episodeId,
      option: option,
      sectionIds: sectionIds,
      store: store,
      recorder: recorder,
      picker: picker,
      track: track,
      onGuided: guided && !fixed
          ? (episode) {
              openGuided = true;
              guidedEpisode = episode;
            }
          : null,
      onKept: () => kept = true,
    );
    if (!context.mounted) return false;
    if (openGuided) {
      return guidedDischarge(context, episodeId: guidedEpisode);
    }
    if (draft == null) return kept;
    return review(
      context,
      draft: draft,
      startAgain: (context) =>
          addData(context, sectionIds: sectionIds, episodeId: episodeId),
    );
  }

  /// Guided discharge → review.
  Future<bool> guidedDischarge(
    BuildContext context, {
    String? sectionId,
    String? episodeId,
  }) async {
    if (!await Agreements.ensure(context, Agreement.ai) || !context.mounted) {
      return false;
    }
    final draft = await Navigator.of(context).push<AiDraft>(
      MaterialPageRoute(
        builder: (_) => NewLookTheme(
          child: GuidedDischargePage(
            api: api,
            patientId: patientId,
            episodeId: episodeId ?? this.episodeId,
            sectionId: sectionId,
            recorder: recorder,
            store: store,
            track: track,
          ),
        ),
      ),
    );
    if (draft == null || !context.mounted) return false;
    return review(context, draft: draft);
  }

  /// The review screen for [draft], or the kept draft [draftId].
  Future<bool> review(
    BuildContext context, {
    AiDraft? draft,
    String? draftId,
    Future<bool> Function(BuildContext context)? startAgain,
  }) async {
    var again = false;
    final applied = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (page) => NewLookTheme(
          child: BlocProvider(
            create: (_) =>
                AiDraftReviewCubit(api, patientId, store: store, track: track)
                  ..open(draft: draft, draftId: draftId),
            child: AiDraftReviewPage(
              onStartAgain: () {
                again = true;
                Navigator.of(page).pop(false);
              },
            ),
          ),
        ),
      ),
    );
    if (again && context.mounted) {
      return (startAgain ?? addData)(context);
    }
    return applied == true;
  }
}

void _noTrack(String event, Map<String, Object> props) {}

/// "An AI draft is waiting for review" on the patient file, while a kept
/// draft exists (spec 4.1: the doctor can leave and come back).
class PendingAiDraftBanner extends StatefulWidget {
  const PendingAiDraftBanner({
    super.key,
    required this.store,
    required this.patientId,
    required this.onReview,
  });

  final PendingAiDraftStore store;
  final String patientId;
  final Future<void> Function(String draftId) onReview;

  @override
  State<PendingAiDraftBanner> createState() => _PendingAiDraftBannerState();
}

class _PendingAiDraftBannerState extends State<PendingAiDraftBanner> {
  String? _id;

  @override
  void initState() {
    super.initState();
    _read();
  }

  Future<void> _read() async {
    final id = await widget.store.read(widget.patientId);
    if (mounted) setState(() => _id = id);
  }

  @override
  Widget build(BuildContext context) {
    final id = _id;
    if (id == null) return const SizedBox.shrink();
    final c = context.nl;
    final type = context.nlType;
    return Container(
      key: const ValueKey('ai-pending-banner'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.infoFill,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_awesome_outlined, color: c.info, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.tr('An AI draft is waiting for your review.'),
              style: type.body.copyWith(color: c.text),
            ),
          ),
          TextButton.icon(
            key: const ValueKey('ai-pending-review'),
            onPressed: () async {
              await widget.onReview(id);
              await _read();
            },
            icon: const Icon(Icons.fact_check_outlined, size: 18),
            label: Text(
              context.tr('Review'),
              style: type.body.copyWith(
                color: c.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
