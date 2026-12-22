import '../../chat/data/mappers/chat_mappers.dart';
import '../../chat/data/models/chat_api_models.dart';
import '../../chat_room/domain/repositories/chat_room_repo.dart';
import '../../v4_invites/data/my_invite_store.dart';

/// Who can be named while writing.
abstract class MentionSource {
  /// Letters after the `@` before anyone is offered.
  int get minLength;

  /// The doctors whose name has [query] in it. Empty when nobody fits or the
  /// answer failed: writing goes on without the list.
  Future<List<ChatUserModel>> find(String query);

  static bool matches(ChatUserModel user, String query) =>
      ChatMappers.userDisplayName(
        user,
      ).toLowerCase().contains(query.trim().toLowerCase());
}

/// Any doctor on EGYAKIN, for posts and comments.
class AllDoctorsMentions implements MentionSource {
  AllDoctorsMentions(this._chat, this._support);

  final ChatRoomRepository _chat;
  final MyInviteStore _support;

  String? _askedFor;
  List<ChatUserModel> _found = const [];

  @override
  int get minLength => 2;

  @override
  Future<List<ChatUserModel>> find(String query) async {
    // An older server would save the raw `@[id]`.
    if (!await _support.hasV41()) return const [];
    // The server looks in the first and the last name apart, so it is asked
    // for one word and the whole name is checked here.
    final word = query
        .trim()
        .split(RegExp(r'\s+'))
        .reduce((a, b) => b.length > a.length ? b : a);
    if (word.length < minLength) return const [];
    if (word != _askedFor) {
      final answer = await _chat.searchUsers(word);
      final users = answer.fold((_) => null, (r) => r.data);
      if (users == null) return const [];
      _askedFor = word;
      _found = users;
    }
    return [
      for (final user in _found)
        if (user.id != null && MentionSource.matches(user, query)) user,
    ];
  }
}

/// The members of a group chat: anyone else would not see the message.
class ChatMembersMentions implements MentionSource {
  const ChatMembersMentions({
    required this.members,
    required this.myId,
    required MyInviteStore support,
  }) : _support = support;

  final List<ChatUserModel> Function() members;
  final int? myId;
  final MyInviteStore _support;

  @override
  int get minLength => 0;

  @override
  Future<List<ChatUserModel>> find(String query) async {
    if (!await _support.hasV41()) return const [];
    return [
      for (final user in members())
        if (user.id != null &&
            user.id != myId &&
            ChatMappers.userDisplayName(user).isNotEmpty &&
            MentionSource.matches(user, query))
          user,
    ];
  }
}
