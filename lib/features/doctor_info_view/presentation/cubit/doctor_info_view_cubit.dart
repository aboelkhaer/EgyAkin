import '../../../../exports.dart';

class DoctorInfoViewCubit extends SafeCubit<DoctorInfoViewState> {
  DoctorInfoViewCubit(
    this._getDoctorInfoViewUsecase,
    this._getAchievementsUsecase,
    this._changeSyndicateCardStatusUsecase,
    this._blockUserUsecase,
    this._verifyUserEmailUsecase,
    this._homeCubit,
  ) : super(const DoctorInfoViewState.initial());
  final GetDoctorInfoViewUsecase _getDoctorInfoViewUsecase;
  final GetAchievementsUsecase _getAchievementsUsecase;
  final ChangeSyndicateCardStatusUsecase _changeSyndicateCardStatusUsecase;
  final BlockUserUsecase _blockUserUsecase;
  final VerifyUserEmailUsecase _verifyUserEmailUsecase;
  final HomeCubit _homeCubit;
  static DoctorInfoViewCubit get(context) => BlocProvider.of(context);
  int changesCounter = 0;
  bool isSyndicateCardVerified = false;
  bool doctorBlocked = false;
  bool doctorVerifiedEmail = false;
  ScrollController doctorInfoViewScrollController = ScrollController();
  final GlobalKey syndicateCardSectionKey =
      GlobalKey(debugLabel: 'syndicateCardSection');

  void scrollToSyndicateCardSection({int attempt = 0}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isClosed) return;
      try {
        final target = syndicateCardSectionKey.currentContext;
        if (target != null && target.mounted) {
          Scrollable.ensureVisible(
            target,
            alignment: 0.12,
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
          );
          return;
        }
      } catch (e, st) {
        debugPrint('scrollToSyndicateCardSection failed: $e\n$st');
      }
      if (attempt >= 6) return;
      Future.delayed(const Duration(milliseconds: 120), () {
        if (isClosed) return;
        scrollToSyndicateCardSection(attempt: attempt + 1);
      });
    });
  }

  void clampDoctorInfoScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isClosed) return;
      final scroll = doctorInfoViewScrollController;
      if (!scroll.hasClients) return;
      final position = scroll.position;
      if (!position.hasContentDimensions) return;
      final max = position.maxScrollExtent;
      final min = position.minScrollExtent;
      final offset = position.pixels;
      if (offset > max) {
        scroll.jumpTo(max);
      } else if (offset < min) {
        scroll.jumpTo(min);
      }
    });
  }

  DoctorInfoViewModelResponse updatedDoctor =
      const DoctorInfoViewModelResponse();

  verifyDoctorEmail(String doctorId) async {
    changesCounter++;
    doctorVerifiedEmail = !doctorVerifiedEmail;

    // Update doctorInfo using the copyWith method
    final updatedDoctorModel = updatedDoctor.data!.copyWith(
      emailVerifiedAt:
          doctorVerifiedEmail ? DateTime.now().toIso8601String() : null,
      isSyndicateCardRequired: isSyndicateCardVerified
          ? 'Verified'
          : 'Required', // Use current boolean state
    );
    final updatedDoctorInfo = updatedDoctor.copyWith(
      data: updatedDoctorModel,
    );

    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) => DoctorInfoViewState.loaded(
          updatedDoctorInfo, // Pass the updated doctorInfo here
          value.isLoadingAchievements,
          value.isLoadedAchievements,
          '',
          value.achievements,
          changesCounter,
        ),
      ),
    );

    // Update the reference to maintain consistent state
    updatedDoctor = updatedDoctorInfo;

    final result = await _verifyUserEmailUsecase.execute(
        VerifyUserEmailUsecaseInput(
            doctorId: doctorId,
            timestamp:
                doctorVerifiedEmail ? DateTime.now().toIso8601String() : null));
    // .execute(syndicateCardChangedValue);
    result.fold((l) {
      debugPrint(l.message);
    }, (response) async {
      debugPrint(response.message);
    });
  }

  changeBlockUserStatus(String doctorId) async {
    changesCounter++;
    doctorBlocked = !doctorBlocked;

    // Update doctorInfo using the copyWith method
    final updatedDoctorModel = updatedDoctor.data!.copyWith(
      blocked: doctorBlocked,
      isSyndicateCardRequired: isSyndicateCardVerified
          ? 'Verified'
          : 'Required', // Use current boolean state
      emailVerifiedAt: doctorVerifiedEmail
          ? DateTime.now().toIso8601String()
          : null, // Use current boolean state
    );
    final updatedDoctorInfo = updatedDoctor.copyWith(
      data: updatedDoctorModel,
    );

    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) => DoctorInfoViewState.loaded(
          updatedDoctorInfo, // Pass the updated doctorInfo here
          value.isLoadingAchievements,
          value.isLoadedAchievements,
          '',
          value.achievements,
          changesCounter,
        ),
      ),
    );

    // Update the reference to maintain consistent state
    updatedDoctor = updatedDoctorInfo;

    final result = await _blockUserUsecase.execute(
        BlockUserUsecaseInput(status: doctorBlocked, doctorId: doctorId));
    // .execute(syndicateCardChangedValue);
    result.fold((l) {
      debugPrint(l.message);
    }, (response) async {
      debugPrint(response.message);
    });
  }

  Future<void> rejectSyndicateCard(String doctorId) async {
    changesCounter++;
    isSyndicateCardVerified = false; // Set to false since we're rejecting

    // Update doctorInfo and emit the state in DoctorInfoViewCubit
    final updatedDoctorModel = updatedDoctor.data!.copyWith(
      isSyndicateCardRequired: 'Required',
      syndicateCard: null,
      emailVerifiedAt: doctorVerifiedEmail
          ? DateTime.now().toIso8601String()
          : null, // Use current boolean state
      blocked: doctorBlocked, // Use current boolean state
    );
    final updatedDoctorInfo = updatedDoctor.copyWith(data: updatedDoctorModel);

    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => DoctorInfoViewState.loaded(
        updatedDoctorInfo,
        value.isLoadingAchievements,
        value.isLoadedAchievements,
        '',
        value.achievements,
        changesCounter,
      ),
    ));

    // Update the reference to maintain consistent state
    updatedDoctor = updatedDoctorInfo;
    clampDoctorInfoScroll();

    // Execute your use case to change syndicate card status
    final result = await _changeSyndicateCardStatusUsecase.execute(
      ChangeSyndicateCardStatusUsecaseInput(
          status: 'Required', doctorId: doctorId),
    );

    result.fold((l) {
      debugPrint(l.message);
    }, (response) async {
      // Remove the doctor from HomeCubit's data
      await _homeCubit.removeDoctorInDoctorsActivation(doctorId);
      clampDoctorInfoScroll();
      debugPrint(response.message);
    });
  }

  changeSyndicateCardStatus(String doctorId) async {
    changesCounter++;
    isSyndicateCardVerified = !isSyndicateCardVerified;

    // Update doctorInfo using the copyWith method
    final updatedDoctorModel = updatedDoctor.data!.copyWith(
      isSyndicateCardRequired:
          isSyndicateCardVerified ? 'Verified' : 'Required',
      emailVerifiedAt: doctorVerifiedEmail
          ? DateTime.now().toIso8601String()
          : null, // Use current boolean state
      blocked: doctorBlocked, // Use current boolean state
    );
    final updatedDoctorInfo = updatedDoctor.copyWith(
      data: updatedDoctorModel,
    );

    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) => DoctorInfoViewState.loaded(
          updatedDoctorInfo, // Pass the updated doctorInfo here
          value.isLoadingAchievements,
          value.isLoadedAchievements,
          '',
          value.achievements,
          changesCounter,
        ),
      ),
    );

    // Update the reference to maintain consistent state
    updatedDoctor = updatedDoctorInfo;
    clampDoctorInfoScroll();

    String syndicateCardChangedValue =
        isSyndicateCardVerified ? 'Verified' : 'Required';

    final result = await _changeSyndicateCardStatusUsecase.execute(
        ChangeSyndicateCardStatusUsecaseInput(
            status: syndicateCardChangedValue, doctorId: doctorId));
    // .execute(syndicateCardChangedValue);
    result.fold((l) {
      debugPrint(l.message);
    }, (response) async {
      if (isSyndicateCardVerified) {
        await _homeCubit.removeDoctorInDoctorsActivation(doctorId);
      }
      clampDoctorInfoScroll();
      debugPrint(response.message);
    });
  }

  getDoctorInfo(String doctorId) async {
    emit(const DoctorInfoViewState.loading());

    final result = await _getDoctorInfoViewUsecase.execute(doctorId);
    final loadedDoctor = result.fold<DoctorInfoViewModelResponse?>(
      (l) {
        if (!isClosed) {
          emit(DoctorInfoViewState.error(l.message));
        }
        return null;
      },
      (doctorInfo) {
        if (doctorInfo.data!.isSyndicateCardRequired == 'Verified') {
          isSyndicateCardVerified = true;
        } else {
          isSyndicateCardVerified = false;
        }
        if (doctorInfo.data!.blocked == true) {
          doctorBlocked = true;
        } else {
          doctorBlocked = false;
        }
        if (doctorInfo.data!.emailVerifiedAt != null) {
          doctorVerifiedEmail = true;
        } else {
          doctorVerifiedEmail = false;
        }
        updatedDoctor = doctorInfo;
        if (!isClosed) {
          emit(DoctorInfoViewState.loaded(
            updatedDoctor,
            false,
            false,
            '',
            null,
            changesCounter,
          ));
        }
        return doctorInfo;
      },
    );

    // Load achievements only after doctor info is in state (avoids race).
    if (loadedDoctor != null && !isClosed) {
      await getAchievementsV1(doctorId);
    }
  }

  getAchievementsV2(String doctorId) async {
    emit(DoctorInfoViewState.loaded(
        null, true, false, '', null, changesCounter));

    final result = await _getAchievementsUsecase.execute(doctorId);
    result.fold(
      (l) {
        if (!isClosed) {
          emit(DoctorInfoViewState.error(l.message));
        }
      },
      (achievements) async {
        if (!isClosed) {
          emit(DoctorInfoViewState.loaded(
              null, false, true, '', achievements, changesCounter));
        }
      },
    );
  }

  getAchievementsV1(String doctorId) async {
    if (!isClosed) {
      emit(
        state.maybeMap(
          orElse: () => state,
          loaded: (value) => DoctorInfoViewState.loaded(
            value.doctorInfo,
            true,
            false,
            '',
            null,
            changesCounter,
          ),
        ),
      );
    }

    final result = await _getAchievementsUsecase.execute(doctorId);
    result.fold(
      (l) {
        if (!isClosed) {
          emit(
            state.maybeMap(
              orElse: () => state,
              loaded: (value) => DoctorInfoViewState.loaded(
                value.doctorInfo,
                false,
                true,
                l.message,
                const [],
                changesCounter,
              ),
            ),
          );
        }
      },
      (achievements) {
        if (!isClosed) {
          emit(
            state.maybeMap(
              orElse: () => state,
              loaded: (value) => DoctorInfoViewState.loaded(
                value.doctorInfo,
                false,
                true,
                '',
                achievements,
                changesCounter,
              ),
            ),
          );
        }
      },
    );
  }
}
