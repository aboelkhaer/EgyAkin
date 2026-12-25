import 'package:egy_akin/app/services/kept_drafts.dart';
import 'package:egy_akin/app/services/session_vault.dart';
import 'package:flutter/foundation.dart';

/// Chat words that are not on the server yet: messages waiting to be sent and
/// unfinished ones. Kept the way [KeptDrafts] keeps answers (encrypted on
/// phones, in the browser tab on web, for one doctor, seven days), in a place
/// of its own so neither pushes the other out.
class KeptChats extends KeptDrafts {
  KeptChats({required super.store, required super.doctorId, super.now})
    : super(limit: maxKept);

  factory KeptChats.onDevice(Future<int?> Function() doctorId) => KeptChats(
    store: kIsWeb
        ? TabDraftStore('egyakin_chat:')
        : PhoneSecretStore('egyakin_chats'),
    doctorId: doctorId,
  );

  static const maxKept = 300;

  static const sendScope = 'send:';
  static const draftScope = 'draft:';
}
