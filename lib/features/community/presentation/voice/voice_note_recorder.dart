import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat/data/services/chat_voice_playback_coordinator.dart';
import 'package:egy_akin/features/community/data/community_media_files.dart';
import 'package:egy_akin/features/v4_ai_entry/data/ai_inputs.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/recording_panel.dart';
import 'package:egy_akin/features/v4_centers/presentation/widgets/choice_row.dart';

/// What the server takes with one post or comment.
abstract final class VoiceNoteLimits {
  static const length = Duration(minutes: 5);
}

/// Records a voice note: listen, record again, then add it. Null when the
/// doctor closed the sheet without one. Nothing is sent from here.
Future<VoiceNoteDraft?> recordVoiceNote(
  BuildContext context, {
  AiRecorder Function() recorder = PluginAiRecorder.new,
}) async {
  // A voice note that plays would be heard in the new one.
  await ChatVoicePlaybackCoordinator.instance.stopActive();
  if (!context.mounted) return null;
  return showCentersSheet<VoiceNoteDraft>(
    context,
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLSheetHead(
            icon: Icons.mic_none_rounded,
            title: sheetContext.tr('Voice note'),
          ),
          const SizedBox(height: 16),
          Flexible(
            child: SingleChildScrollView(
              child: RecordingPanel(
                key: const ValueKey('voice-note-recorder'),
                recorder: recorder,
                limit: VoiceNoteLimits.length,
                pauseInBackground: true,
                doneLabel: 'Add',
                doneIcon: Icons.check_rounded,
                onDone: (file, length) => Navigator.of(
                  sheetContext,
                ).pop(VoiceNoteDraft(file, length)),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
