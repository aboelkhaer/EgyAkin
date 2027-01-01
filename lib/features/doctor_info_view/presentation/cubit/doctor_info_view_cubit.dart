import 'package:dartz/dartz.dart' show Either;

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

  /// A change is on its way to the server; the switches wait for it.
  bool isChanging = false;

  /// The page shows a change only once the server made it. Answers what went
  /// wrong, or null when it was made. [changed] gives the doctor after it.
  Future<String?> _change<T>(
    Future<Either<Failure, T>> Function() send,
    DoctorModel Function(DoctorModel doctor) changed,
  ) async {
    if (isChanging || updatedDoctor.data == null) return null;
    isChanging = true;
    _showDoctor();
    final Either<Failure, T> result;
    try {
      result = await send();
    } finally {
      isChanging = false;
    }
    final problem = result.fold((failure) => failure.message, (_) => null);
    if (problem == null) {
      final doctor = changed(updatedDoctor.data!);
      updatedDoctor = updatedDoctor.copyWith(data: doctor);
      _readSwitches(doctor);
    }
    _showDoctor();
    return problem;
  }

  void _readSwitches(DoctorModel doctor) {
    isSyndicateCardVerified = doctor.isSyndicateCardRequired == 'Verified';
    doctorBlocked = doctor.blocked == true;
    doctorVerifiedEmail = doctor.emailVerifiedAt != null;
  }

  void _showDoctor() {
    if (isClosed) return;
    changesCounter++;
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) => DoctorInfoViewState.loaded(
          updatedDoctor,
          value.isLoadingAchievements,
          value.isLoadedAchievements,
          '',
          value.achievements,
          changesCounter,
        ),
      ),
    );
  }

  Future<String?> verifyDoctorEmail(String doctorId) {
    final now = doctorVerifiedEmail ? null : DateTime.now().toIso8601String();
    return _change(
      () => _verifyUserEmailUsecase.execute(
        VerifyUserEmailUsecaseInput(doctorId: doctorId, timestamp: now),
      ),
      (doctor) => doctor.copyWith(emailVerifiedAt: now),
    );
  }

  Future<String?> changeBlockUserStatus(String doctorId) {
    final blocked = !doctorBlocked;
    return _change(
      () => _blockUserUsecase.execute(
        BlockUserUsecaseInput(status: blocked, doctorId: doctorId),
      ),
      (doctor) => doctor.copyWith(blocked: blocked),
    );
  }

  Future<String?> rejectSyndicateCard(String doctorId) => _setCard(
    doctorId,
    'Required',
    (doctor) => doctor.copyWith(
      isSyndicateCardRequired: 'Required',
      syndicateCard: null,
    ),
  );

  Future<String?> changeSyndicateCardStatus(String doctorId) {
    final status = isSyndicateCardVerified ? 'Required' : 'Verified';
    return _setCard(
      doctorId,
      status,
      (doctor) => doctor.copyWith(isSyndicateCardRequired: status),
    );
  }

  Future<String?> _setCard(
    String doctorId,
    String status,
    DoctorModel Function(DoctorModel doctor) changed,
  ) async {
    var made = false;
    final problem = await _change(
      () => _changeSyndicateCardStatusUsecase.execute(
        ChangeSyndicateCardStatusUsecaseInput(
          status: status,
          doctorId: doctorId,
        ),
      ),
      (doctor) {
        made = true;
        return changed(doctor);
      },
    );
    if (made) {
      // No longer among the cards that wait on Home.
      await _homeCubit.removeDoctorInDoctorsActivation(doctorId);
      clampDoctorInfoScroll();
    }
    return problem;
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
        _readSwitches(doctorInfo.data!);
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
