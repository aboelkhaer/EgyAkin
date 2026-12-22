import 'package:flutter/widgets.dart';

import '../../../app/shared/widgets/hashtag_text_editing_controller.dart';
import '../../../injection_container.dart';
import '../../chat/data/models/chat_api_models.dart';
import '../../chat_room/domain/repositories/chat_room_repo.dart';
import '../../v4_invites/data/my_invite_store.dart';
import '../data/mention_source.dart';
import 'mention_picker.dart';

/// Offers every doctor while [text] is written: posts and comments. Null
/// where the app's services are not set up, as in some tests.
MentionPicker? doctorsPicker(
  HashtagTextEditingController text, {
  ValueChanged<String>? onInserted,
}) => sl.isRegistered<MyInviteStore>() && sl.isRegistered<ChatRoomRepository>()
    ? MentionPicker(
        text: text,
        source: AllDoctorsMentions(
          sl<ChatRoomRepository>(),
          sl<MyInviteStore>(),
        ),
        onInserted: onInserted,
      )
    : null;

/// Offers the [members] of a group chat, without [myId].
MentionPicker? membersPicker(
  HashtagTextEditingController text, {
  required List<ChatUserModel> Function() members,
  required int? myId,
  ValueChanged<String>? onInserted,
}) => sl.isRegistered<MyInviteStore>()
    ? MentionPicker(
        text: text,
        source: ChatMembersMentions(
          members: members,
          myId: myId,
          support: sl<MyInviteStore>(),
        ),
        onInserted: onInserted,
      )
    : null;

/// Gives the open offers the arrow keys, Enter and Esc of the text field in
/// [child].
class MentionKeys extends StatelessWidget {
  const MentionKeys({super.key, required this.picker, required this.child});

  final MentionPicker? picker;
  final Widget child;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: (_, event) => picker?.onKey(event) ?? KeyEventResult.ignored,
    child: child,
  );
}
