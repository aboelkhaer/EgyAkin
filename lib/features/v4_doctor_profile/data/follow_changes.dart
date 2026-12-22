import 'dart:async';

/// The signed-in doctor followed or unfollowed [doctorId].
typedef FollowChange = ({int doctorId, bool following});

/// Tells every open screen about a follow made on another one, so a list
/// and the profile opened from it always agree.
abstract final class FollowChanges {
  static final _changes = StreamController<FollowChange>.broadcast();

  static Stream<FollowChange> get stream => _changes.stream;

  static void add(int doctorId, {required bool following}) =>
      _changes.add((doctorId: doctorId, following: following));
}
