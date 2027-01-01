import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/network/page_reads.dart';
import '../../../v4_patient_api/patient_api_exception.dart';
import '../../data/doctor_profile_api.dart';
import '../../data/doctor_profile_models.dart';
import '../../data/follow_changes.dart';

enum DoctorProfileProblem {
  /// This server has no profiles yet: show the older screen.
  unsupported,
  notFound,
  offline,
  failed,
}

class DoctorProfileState {
  const DoctorProfileState({this.profile, this.problem});

  /// Null while loading for the first time, or when [problem] is set.
  final DoctorProfile? profile;
  final DoctorProfileProblem? problem;
}

/// One doctor's profile, or my own when [doctorId] is null.
class DoctorProfileCubit extends Cubit<DoctorProfileState>
    with StopsReads<DoctorProfileState> {
  DoctorProfileCubit(this._api, {this.doctorId})
    : super(const DoctorProfileState()) {
    _follows = FollowChanges.stream.listen(_onFollowChange);
  }

  final DoctorProfileApi _api;
  final String? doctorId;
  late final StreamSubscription<FollowChange> _follows;
  int _request = 0;

  bool get isMine => doctorId == null;

  /// Reads the profile. One already on screen stays there while it is read
  /// again, and also when that fails.
  Future<void> load() async {
    final request = ++_request;
    if (state.profile == null) emit(const DoctorProfileState());
    try {
      final id = doctorId;
      final profile = await reading(
        () => id == null ? _api.myProfile() : _api.profile(id),
      );
      if (isClosed || request != _request) return;
      emit(DoctorProfileState(profile: profile));
    } catch (e) {
      if (isClosed || request != _request || state.profile != null) return;
      emit(DoctorProfileState(problem: _problemOf(e)));
    }
  }

  /// Shows the profile the server answered after a save.
  void show(DoctorProfile profile) {
    _request++;
    emit(DoctorProfileState(profile: profile));
  }

  void _onFollowChange(FollowChange change) {
    final profile = state.profile;
    if (profile == null || isClosed) return;
    if (isMine) {
      unawaited(load());
    } else if (change.doctorId == profile.id) {
      final follow = profile.follow;
      if (follow == null || follow.isFollowing == change.following) return;
      emit(
        DoctorProfileState(
          profile: profile.withFollow(
            follow.withFollowing(change.following),
            followers: profile.counts.followers + (change.following ? 1 : -1),
          ),
        ),
      );
    }
  }

  static DoctorProfileProblem _problemOf(Object error) {
    if (error is! PatientApiException) return DoctorProfileProblem.failed;
    if (error.profilesUnsupported) return DoctorProfileProblem.unsupported;
    return switch (error.failure) {
      PatientApiFailure.notFound => DoctorProfileProblem.notFound,
      PatientApiFailure.offline => DoctorProfileProblem.offline,
      _ => DoctorProfileProblem.failed,
    };
  }

  @override
  Future<void> close() {
    unawaited(_follows.cancel());
    return super.close();
  }
}
