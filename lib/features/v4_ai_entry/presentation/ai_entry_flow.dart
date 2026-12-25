import 'package:egy_akin/features/agreements/agreements.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../../app/services/kept_form.dart';
import '../data/ai_activity.dart';
import '../data/ai_draft_api.dart';
import '../data/ai_inputs.dart';
import '../data/pending_ai_draft.dart';
import '../domain/ai_draft.dart';
import 'add_data_sheet.dart';
import 'ai_draft_review_cubit.dart';
import 'ai_draft_review_page.dart';
import 'guided_discharge_page.dart';

export 'ai_waiting_banner.dart';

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
    this.goToField,
    AiActivity? activity,
  }) : activity = activity ?? AiActivity.of(patientId),
       store = store ?? const PrefsPendingAiDraftStore(),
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

  /// Opens a question of the file, for what Apply could not save.
  final Future<void> Function(
    String? episodeId,
    String? sectionId,
    String questionId,
  )?
  goToField;

  /// What is being read for this patient now.
  final AiActivity activity;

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
      activity: activity,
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
            activity: activity,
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
    AiNotSaved? enter;
    String? episode;
    final applied = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (page) => NewLookTheme(
          child: BlocProvider(
            create: (_) =>
                AiDraftReviewCubit(
                  api,
                  patientId,
                  store: store,
                  track: track,
                  keepAs: (id) => KeptForm('ai-review:$patientId:$id'),
                )..open(draft: draft, draftId: draftId),
            child: Builder(
              builder: (review) => AiDraftReviewPage(
                onStartAgain: () {
                  again = true;
                  Navigator.of(page).pop(false);
                },
                onGoToField: goToField == null
                    ? null
                    : (item) {
                        enter = item;
                        episode = review
                            .read<AiDraftReviewCubit>()
                            .state
                            .draft
                            ?.episodeId;
                        Navigator.of(page).pop(true);
                      },
              ),
            ),
          ),
        ),
      ),
    );
    if (again && context.mounted) {
      return (startAgain ?? addData)(context);
    }
    if (enter case AiNotSaved(:final questionId?, :final sectionId)) {
      // After the caller has started to read the file again.
      unawaited(Future(() => goToField?.call(episode, sectionId, questionId)));
    }
    return applied == true;
  }
}

void _noTrack(String event, Map<String, Object> props) {}
