import 'dart:async';

import 'package:egy_akin/features/chat/data/services/chat_block_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// With fewer posts than this left after a block, a list that has more pages
/// loads again: it may be too short to scroll to the next page.
const int kReloadBelowPosts = 5;

/// Drops a doctor's posts or comments from the open list as soon as the
/// signed-in doctor blocks them, from the community or from a chat. The
/// server leaves them out of every later load.
mixin BlockedDoctorListener<S> on Cubit<S> {
  StreamSubscription<int>? _blockedDoctors;

  /// Call once from the constructor.
  void listenForBlockedDoctors() {
    _blockedDoctors ??= ChatBlockService.onBlocked.listen((doctorId) {
      if (!isClosed) removeItemsOfDoctor(doctorId);
    });
  }

  void removeItemsOfDoctor(int doctorId);

  @override
  Future<void> close() {
    _blockedDoctors?.cancel();
    return super.close();
  }
}
