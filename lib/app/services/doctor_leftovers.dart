import 'package:egy_akin/app/constants/local_storage_key.dart';
import 'package:egy_akin/app/services/kept_drafts.dart';
import 'package:egy_akin/features/authentication/presentation/kept_sign_up.dart';
import 'package:egy_akin/features/chat/data/services/chat_drafts.dart';
import 'package:egy_akin/features/chat/data/services/chat_outbox.dart';
import 'package:egy_akin/features/chat/data/services/kept_chats.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_pending_send_store.dart';
import 'package:egy_akin/features/v4_centers/data/center_invite_link.dart';
import 'package:egy_akin/features/v4_invites/data/doctor_invite_link.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the app remembers for a doctor between visits: calculator history, AI
/// drafts to review, answers not saved yet, chat messages not sent. It stays through a session that
/// ended, for the same doctor, and never reaches another one.
class DoctorLeftovers {
  DoctorLeftovers._();

  static const _ownerKey = 'leftovers_doctor_id';
  static const _aiDraftPrefix = 'v4_ai_draft_';

  /// [doctorId] is signed in here: clears what another doctor left.
  static Future<void> claim(SharedPreferences settings, int? doctorId) async {
    if (doctorId == null) return;
    KeptSignUp.clear();
    final owner = settings.getInt(_ownerKey);
    if (owner == doctorId) return;
    if (owner != null) {
      await settings.remove(AppLocalStrings.gfrCalculatorHistory);
      for (final key in settings.getKeys().toList()) {
        if (key.startsWith(_aiDraftPrefix)) await settings.remove(key);
      }
      await clearDrafts();
    }
    await settings.setInt(_ownerKey, doctorId);
  }

  /// The doctor signed out on purpose: an invite or a post this doctor opened
  /// does not wait for the next one who signs in here. Not part of
  /// [clearDrafts], which also runs as somebody signs in through an invite.
  static Future<void> clearPendingLinks() async {
    final settings = await SharedPreferences.getInstance();
    for (final key in const [
      AppLocalStrings.pendingInviteToken,
      AppLocalStrings.pendingInviteConsultationId,
      CenterInviteLink.prefsKey,
      DoctorInviteLink.prefsKey,
      'pending_post_id',
    ]) {
      await settings.remove(key);
    }
  }

  /// The doctor signed out on purpose: no patient answers and no chat words
  /// stay behind.
  static Future<void> clearDrafts() async {
    final sl = GetIt.instance;
    if (sl.isRegistered<KeptDrafts>()) await sl<KeptDrafts>().clear();
    if (sl.isRegistered<ChatOutbox>()) sl<ChatOutbox>().stop();
    ChatDrafts.instance.forget(keep: false);
    await ChatPendingSendStore.instance.clearAll();
    if (sl.isRegistered<KeptChats>()) await sl<KeptChats>().clear();
  }
}
