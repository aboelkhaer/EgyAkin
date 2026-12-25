import 'package:dio/dio.dart';
import 'package:egy_akin/features/all_doctors_patients/data/export_status_api.dart';
import 'package:egy_akin/features/all_doctors_patients/domain/usecases/export_patients_usecase.dart';
import 'package:egy_akin/features/authentication/data/datasources/registration_form_cache.dart';
import 'package:egy_akin/features/authentication/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:egy_akin/features/authentication/domain/usecases/sign_in_with_apple_usecase.dart';
import 'package:egy_akin/features/chat/data/services/chat_outbox.dart';
import 'package:egy_akin/features/chat/data/services/kept_chats.dart';
import 'package:egy_akin/features/chat_room/data/datasources/chat_room_datasource.dart';
import 'package:egy_akin/features/chat_room/data/repositories/chat_room_repo_impl.dart';
import 'package:egy_akin/features/chat_room/domain/repositories/chat_room_repo.dart';
import 'package:egy_akin/features/chat_room/presentation/cubit/chat_room_cubit.dart';
import 'package:egy_akin/features/chat/data/services/chat_realtime_service.dart';
import 'package:egy_akin/features/chat/data/services/chat_block_service.dart';
import 'package:egy_akin/features/inbox/data/datasources/inbox_datasource.dart';
import 'package:egy_akin/features/inbox/data/repositories/inbox_repo_impl.dart';
import 'package:egy_akin/features/inbox/domain/repositories/inbox_repo.dart';
import 'package:egy_akin/features/inbox/domain/usecases/get_inbox_usecase.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_cubit.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_member_search_cubit.dart';
import 'package:egy_akin/features/consultation_details/domain/usecases/lock_or_unlock_consultation_usecase.dart';
import 'package:egy_akin/features/create_group_in_community/domain/usecases/update_group_with_header_and_group_image_usecase.dart';
import 'package:egy_akin/features/ai_form_upload/data/datasources/ai_form_upload_datasource.dart';
import 'package:egy_akin/features/ai_form_upload/data/repositories/ai_form_upload_repo_impl.dart';
import 'package:egy_akin/features/ai_form_upload/domain/repositories/ai_form_upload_repo.dart';
import 'package:egy_akin/features/ai_form_upload/domain/usecases/upload_ai_form_files_usecase.dart';
import 'package:egy_akin/features/ai_form_upload/presentation/cubit/ai_form_upload_cubit.dart';
import 'package:egy_akin/features/marked_patients/data/datasources/marked_patients_datasource.dart';
import 'package:egy_akin/features/marked_patients/data/repositories/marked_patients_repo_impl.dart';
import 'package:egy_akin/features/marked_patients/domain/repositories/marked_patients_repo.dart';
import 'package:egy_akin/features/marked_patients/domain/usecases/get_marked_patients_usecase.dart';
import 'package:egy_akin/features/marked_patients/presentation/cubit/marked_patients_cubit.dart';
import 'package:egy_akin/features/more/data/datasource/more_datasource.dart';
import 'package:egy_akin/features/more/data/repositories/more_repo_impl.dart';
import 'package:egy_akin/features/more/domain/repositories/more_repo.dart';
import 'package:egy_akin/features/more/domain/usecases/change_language_usecase.dart';
import 'package:egy_akin/features/record/data/datasources/record_datasource.dart';
import 'package:egy_akin/features/record/data/repositories/record_repo_impl.dart';
import 'package:egy_akin/features/record/domain/repositories/record_repo.dart';
import 'package:egy_akin/features/record/domain/usecases/process_section_images_usecase.dart';
import 'package:egy_akin/features/record/domain/usecases/process_section_record_usecase.dart';
import 'package:egy_akin/features/record/presentation/cubit/record_cubit.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/create_new_medicine_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/create_recommendations_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/delete_patient_recommendation_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/get_recommendations_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/search_for_dose_in_medication_section_usecase.dart';
import 'package:egy_akin/features/patient_section_details/domain/usecases/update_patient_recommendation_usecase.dart';
import 'package:egy_akin/features/patient_sections/domain/usecases/make_mark_patient_usecase.dart';
import 'package:egy_akin/features/patient_sections/domain/usecases/make_unmark_patient_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/add_doctors_for_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/get_members_for_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/invite_external_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/remove_member_from_consultation_usecase.dart';
import 'package:egy_akin/features/show_single_feed/domain/usecases/get_post_by_id_usecase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get_it/get_it.dart';
import 'package:egy_akin/app/services/pending_sign_outs.dart';
import 'package:egy_akin/app/services/kept_drafts.dart';
import 'package:egy_akin/app/services/native_shared_auth.dart';
import 'package:egy_akin/app/services/push_token_sync.dart';
import 'package:egy_akin/app/services/session_vault.dart';
import 'exports.dart';
import 'features/v4_completeness/data/completeness_repository.dart';
import 'features/v4_cases/data/cases_api.dart';
import 'features/v4_patient_api/patient_api_v4.dart';
import 'features/v4_medications/data/medications_api.dart';
import 'features/v4_labs/data/lab_trends_api.dart';
import 'package:egy_akin/features/account_deletion/data/account_deletion_api.dart';
import 'package:egy_akin/features/community_moderation/data/community_report_api.dart';
import 'features/v4_report/data/report_api.dart';
import 'features/v4_report/data/report_links_api.dart';
import 'features/search/data/datasources/own_doses_api.dart';
import 'features/v4_medications/data/templates_api.dart';
import 'features/v4_ai_entry/data/ai_draft_api.dart';
import 'features/v4_insights/data/insights_api.dart';
import 'features/v4_ai/data/ai_api.dart';
import 'features/v4_research/data/research_me_api.dart';
import 'features/v4_research/data/research_api.dart';
import 'features/v4_research/data/my_research_api.dart';
import 'features/consultation/data/datasources/patient_consultations_api.dart';
import 'features/v4_research/data/studies_api.dart';
import 'features/v4_registries/data/registries_api.dart';
import 'features/v4_centers/data/centers_api.dart';
import 'features/v4_challenge/data/challenge_api.dart';
import 'features/v4_case_team/data/case_team_api.dart';
import 'features/v4_invites/data/consultation_invite_api.dart';
import 'features/v4_invites/data/doctor_invite_api.dart';
import 'features/v4_invites/data/my_invite_store.dart';
import 'features/v4_doctor_profile/data/doctor_papers_api.dart';
import 'features/v4_doctor_profile/data/doctor_profile_api.dart';
import 'features/v4_patient_file/data/patient_file_repository.dart';
import 'features/v4_form/data/national_id_repository.dart';
import 'features/web_tools/data/web_tools_repository.dart';
import 'features/chat/data/api/chat_v4_api.dart';
import 'features/community/data/community_api.dart';
import 'features/v4_account/data/account_api.dart';
import 'features/community/data/polls_api.dart';

GetIt sl = GetIt.instance;

/// App-wide HomeCubit. Recreates if a route used `BlocProvider(create:)` and
/// incorrectly closed the lazy singleton on dispose.
HomeCubit resolveHomeCubit() {
  if (!sl.isRegistered<HomeCubit>()) {
    sl.registerLazySingleton(() => HomeCubit(sl(), sl(), sl(), sl(), sl()));
  }
  final current = sl<HomeCubit>();
  if (!current.isClosed) return current;

  sl.unregister<HomeCubit>();
  sl.registerLazySingleton(() => HomeCubit(sl(), sl(), sl(), sl(), sl()));
  return sl<HomeCubit>();
}

/// App-wide ShowSingleFeedCubit. Recreates if a route used `BlocProvider(create:)`
/// and incorrectly closed the lazy singleton on dispose.
ShowSingleFeedCubit resolveShowSingleFeedCubit() {
  if (!sl.isRegistered<ShowSingleFeedCubit>()) {
    sl.registerLazySingleton(
      () => ShowSingleFeedCubit(sl(), sl(), sl(), sl(), sl(), sl()),
    );
  }
  final current = sl<ShowSingleFeedCubit>();
  if (!current.isClosed) return current;

  sl.unregister<ShowSingleFeedCubit>();
  sl.registerLazySingleton(
    () => ShowSingleFeedCubit(sl(), sl(), sl(), sl(), sl(), sl()),
  );
  return sl<ShowSingleFeedCubit>();
}

/// Shared consultation lists so lock/unlock updates My/Received tabs in place.
ConsultationCubit resolveConsultationCubit() {
  if (!sl.isRegistered<ConsultationCubit>()) {
    sl.registerLazySingleton(() => ConsultationCubit(sl(), sl()));
  }
  final current = sl<ConsultationCubit>();
  if (!current.isClosed) return current;

  sl.unregister<ConsultationCubit>();
  sl.registerLazySingleton(() => ConsultationCubit(sl(), sl()));
  return sl<ConsultationCubit>();
}

/// App-wide SavedPostsCubit so save/unsave can add or remove posts in place.
SavedPostsCubit resolveSavedPostsCubit() {
  if (!sl.isRegistered<SavedPostsCubit>()) {
    sl.registerLazySingleton(
      () => SavedPostsCubit(sl(), sl(), sl(), sl()),
    );
  }
  final current = sl<SavedPostsCubit>();
  if (!current.isClosed) return current;

  sl.unregister<SavedPostsCubit>();
  sl.registerLazySingleton(
    () => SavedPostsCubit(sl(), sl(), sl(), sl()),
  );
  return sl<SavedPostsCubit>();
}

/// App-wide MarkedPatientsCubit so mark/unmark can update the list in place.
MarkedPatientsCubit resolveMarkedPatientsCubit() {
  if (!sl.isRegistered<MarkedPatientsCubit>()) {
    sl.registerLazySingleton(() => MarkedPatientsCubit(sl()));
  }
  final current = sl<MarkedPatientsCubit>();
  if (!current.isClosed) return current;

  sl.unregister<MarkedPatientsCubit>();
  sl.registerLazySingleton(() => MarkedPatientsCubit(sl()));
  return sl<MarkedPatientsCubit>();
}

/// Shared My Groups list so join/leave on group details updates the Groups tab.
MyGroupsInCommunityCubit resolveMyGroupsInCommunityCubit() {
  if (!sl.isRegistered<MyGroupsInCommunityCubit>()) {
    sl.registerLazySingleton(() => MyGroupsInCommunityCubit(sl(), sl()));
  }
  final current = sl<MyGroupsInCommunityCubit>();
  if (!current.isClosed) return current;

  sl.unregister<MyGroupsInCommunityCubit>();
  sl.registerLazySingleton(() => MyGroupsInCommunityCubit(sl(), sl()));
  return sl<MyGroupsInCommunityCubit>();
}

/// Shared All Groups list so membership changes apply without refetching.
AllGroupsInCommunityCubit resolveAllGroupsInCommunityCubit() {
  if (!sl.isRegistered<AllGroupsInCommunityCubit>()) {
    sl.registerLazySingleton(() => AllGroupsInCommunityCubit(sl(), sl()));
  }
  final current = sl<AllGroupsInCommunityCubit>();
  if (!current.isClosed) return current;

  sl.unregister<AllGroupsInCommunityCubit>();
  sl.registerLazySingleton(() => AllGroupsInCommunityCubit(sl(), sl()));
  return sl<AllGroupsInCommunityCubit>();
}

CommunityCubit _newCommunityCubit() => CommunityCubit(
      sl(),
      sl(),
      sl(),
      sl(),
      followingFeed: (page) => sl<DoctorProfileApi>().followingFeed(page),
    );

/// Clears the singleton cubits that hold one doctor's lists, so the next login
/// never shows the previous account's groups, feeds, marked patients, saved
/// posts, consultations or open post.
///
/// Only closes instances that were already created — never constructs a lazy
/// singleton just to dispose it (that caused noisy onCreate→onClose logs).
void resetCommunitySessionCubits() {
  void reset<T extends Cubit>(T Function() create) {
    if (sl.isRegistered<T>()) {
      sl.unregister<T>(
        disposingFunction: (T cubit) {
          if (!cubit.isClosed) {
            cubit.close();
          }
        },
      );
    }
    if (!sl.isRegistered<T>()) {
      sl.registerLazySingleton<T>(create);
    }
  }

  reset<CommunityCubit>(_newCommunityCubit);
  reset<TrendingCubit>(() => TrendingCubit(sl()));
  reset<GroupsCubit>(() => GroupsCubit(sl(), sl(), sl(), sl()));
  reset<MyGroupsInCommunityCubit>(() => MyGroupsInCommunityCubit(sl(), sl()));
  reset<AllGroupsInCommunityCubit>(() => AllGroupsInCommunityCubit(sl(), sl()));
  reset<GroupDetailsInCommunityCubit>(
    () => GroupDetailsInCommunityCubit(
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
    ),
  );
  reset<CommunitySearchCubit>(
    () => CommunitySearchCubit(sl(), sl(), sl()),
  );
  reset<MarkedPatientsCubit>(() => MarkedPatientsCubit(sl()));
  reset<SavedPostsCubit>(
    () => SavedPostsCubit(sl(), sl(), sl(), sl()),
  );
  reset<ConsultationCubit>(() => ConsultationCubit(sl(), sl()));
  reset<ShowSingleFeedCubit>(
    () => ShowSingleFeedCubit(sl(), sl(), sl(), sl(), sl(), sl()),
  );
}

const _connectionProbeName = 'connectionProbe';

/// The check that really asks whether there is a connection, for screens that
/// say so and for the chat queue. Requests use the plain `NetworkInfo`, which
/// on phones does not check first.
NetworkInfo connectionProbe() =>
    sl.isRegistered<NetworkInfo>(instanceName: _connectionProbeName)
    ? sl<NetworkInfo>(instanceName: _connectionProbeName)
    : sl<NetworkInfo>();

/// Ends the session on the server, now or once it can be reached.
Future<void> signOutOnServer(SignOutUsecase usecase) async {
  if (sl.isRegistered<PendingSignOuts>()) {
    await sl<PendingSignOuts>().signOut(usecase);
  } else {
    await usecase.execute(NoParams());
  }
}

Future<void> _sendPushToken(String token) async {
  try {
    await sl<ApiServices>().sendFCMToken(token);
  } on DioException catch (e) {
    // 409: the server does not accept this token; asking again won't help.
    if (e.response?.statusCode != 409) rethrow;
  }
}

Future<void> diInit() async {
  //! Core
  final sharedPrefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPrefs);
  sl.registerLazySingleton<AppPreferences>(
    () => AppPreferences(
      sl(),
      vault: kIsWeb
          ? null
          : SessionVault.onPhone(
              sl(),
              // iOS keeps these from before the app was deleted.
              onFreshInstall: () {
                unawaited(NativeSharedAuth.save(null));
                unawaited(sl<KeptDrafts>().clear());
                unawaited(sl<KeptChats>().clear());
              },
            ),
    ),
  );
  sl.registerLazySingleton<KeptDrafts>(
    () => KeptDrafts.onDevice(
      () async => (await sl<AppPreferences>().getDoctorData())?.id,
    ),
  );
  sl.registerLazySingleton<KeptChats>(
    () => KeptChats.onDevice(
      () async => (await sl<AppPreferences>().getDoctorData())?.id,
    ),
  );
  sl.registerLazySingleton<RegistrationFormCache>(
    () => RegistrationFormCache(sl()),
  );
  sl.registerLazySingleton<DioFactory>(() => DioFactory(appPreferences: sl()));
  Dio dio = await sl<DioFactory>().getDio();
  sl.registerLazySingleton(() => dio);
  sl.registerLazySingleton<ApiServices>(() => ApiServices(dio));
  if (kIsWeb) {
    sl.registerLazySingleton<NetworkInfo>(() => BrowserNetworkInfo());
  } else {
    sl.registerLazySingleton(() => InternetConnectionChecker());
    sl.registerLazySingleton<NetworkInfo>(
      () => NetworkInfoImpl(sl()),
      instanceName: _connectionProbeName,
    );
    sl.registerLazySingleton<NetworkInfo>(
      () => UncheckedNetworkInfo(connectionProbe()),
    );
  }
  sl.registerLazySingleton<PushTokenSync>(
    () => PushTokenSync(
      preferences: sl(),
      readToken: () => sl<NotificationServices>().getDeviceToken(),
      send: _sendPushToken,
    ),
  );
  sl.registerLazySingleton<PendingSignOuts>(
    () => PendingSignOuts(
      preferences: sl(),
      connection: connectionProbe(),
    ),
  );
  sl.registerLazySingleton<NotificationServices>(() => NotificationServices());

  //! Cubit
  sl.registerFactory(() => AuthenticationCubit(sl(), sl(), sl(), sl()));
  sl.registerFactory(() => SplashCubit(sl()));
  sl.registerFactory(() => WelcomeCubit());
  sl.registerFactory(() => OnboardingCubit());
  sl.registerFactory(() => ResetPasswordCubit(sl(), sl(), sl()));
  // sl.registerFactory(() => HomeCubit(sl(), sl(), sl()));
  sl.registerLazySingleton(() => HomeCubit(sl(), sl(), sl(), sl(), sl()));

  sl.registerFactory(() => EmailVerificationCubit(sl(), sl()));
  sl.registerFactory(() => NotificationCubit(sl(), sl()));
  sl.registerFactory(() => ProfileCubit(sl(), sl()));
  sl.registerFactory(() => PostDetailsCubit(sl(), sl(), sl()));
  sl.registerFactory(() => AddPatientCubit(sl(), sl()));
  sl.registerFactory(
    () => PatientSectionsCubit(sl(), sl(), sl(), sl(), sl(), sl()),
  );
  sl.registerFactory(() => PatientCommentsCubit(sl(), sl(), sl()));
  sl.registerFactory(() => SearchCubit(sl()));
  sl.registerFactory(() => OutcomeCubit(sl(), sl()));
  sl.registerFactory(() => CurrentDoctorPatientsCubit(sl(), sl(), sl()));
  sl.registerFactory(
    () => PatientSectionDetailsCubit(
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
    ),
  );
  sl.registerFactory(() => AllDoctorsPatientsCubit(sl(), sl(), sl()));
  sl.registerFactory(() => DoctorProfileViewCubit(sl()));
  sl.registerFactory(() => MoreCubit(sl()));
  sl.registerFactory(
    () => DoctorInfoViewCubit(sl(), sl(), sl(), sl(), sl(), sl()),
  );
  sl.registerFactory(() => ContactUsCubit(sl()));
  sl.registerFactory(() => RecordCubit(sl()));
  sl.registerFactory(() => AiFormUploadCubit(sl()));
  sl.registerFactory(() => GfrCalculatorCubit(sl<AppPreferences>()));
  sl.registerFactory(() => ChangePasswordCubit(sl()));
  sl.registerFactory(() => ProfilePatientsCubit(sl()));
  sl.registerFactory(() => ScoreHistoryCubit(sl()));
  sl.registerFactory(() => AboutUsCubit());
  sl.registerLazySingleton(() => ConsultationCubit(sl(), sl()));
  sl.registerFactory(() => ConsultationDetailsCubit(sl(), sl(), sl()));
  sl.registerLazySingleton(_newCommunityCubit);
  sl.registerLazySingleton(
    () => ShowSingleFeedCubit(sl(), sl(), sl(), sl(), sl(), sl()),
  );
  sl.registerFactory(() => ConsultationFromAICubit(sl(), sl()));
  sl.registerFactory(() => CreatePostInCommunityCubit(sl(), sl(), sl(), sl()));
  sl.registerLazySingleton(
    () => GroupsCubit(sl(), sl(), sl(), sl()),
  );
  sl.registerLazySingleton(
    () => GroupDetailsInCommunityCubit(
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
      sl(),
    ),
  );
  sl.registerFactory(() => GroupMembersCubit(sl(), sl(), sl(), sl()));
  sl.registerLazySingleton(() => AllGroupsInCommunityCubit(sl(), sl()));
  sl.registerLazySingleton(() => MyGroupsInCommunityCubit(sl(), sl()));
  sl.registerFactory(
    () => CreateGroupInCommunityCubit(sl(), sl(), sl(), sl(), sl()),
  );
  sl.registerLazySingleton(() => TrendingCubit(sl()));
  sl.registerLazySingleton(
    () => CommunitySearchCubit(sl(), sl(), sl()),
  );
  sl.registerLazySingleton(
    () => SavedPostsCubit(sl(), sl(), sl(), sl()),
  );
  sl.registerLazySingleton(
    () => AllDoctorPostsCubit(sl(), sl(), sl(), sl()),
  );
  sl.registerFactory(() => GroupsInvitationsCubit(sl(), sl(), sl()));
  sl.registerLazySingleton(() => MarkedPatientsCubit(sl()));
  sl.registerLazySingleton(() => InboxCubit(sl(), sl(), sl()));
  sl.registerFactory(() => InboxMemberSearchCubit(sl()));
  sl.registerLazySingleton<ChatOutbox>(
    () => ChatOutbox(
      sl(),
      connectionProbe(),
      doctorId: () async => (await sl<AppPreferences>().getDoctorData())?.id,
    ),
  );
  sl.registerFactory(
    () => ChatRoomCubit(sl(), sl(), connectionProbe(), outbox: sl()),
  );

  //! REMOTE DATASOURCE
  sl.registerLazySingleton<AuthenticationDataSource>(
    () => AuthenticationDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ResetPasswordDataSource>(
    () => ResetPasswordDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<HomeDataSource>(() => HomeDataSourceImpl(sl()));
  sl.registerLazySingleton<NotificationsDataSource>(
    () => NotificationsDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ProfileDataSource>(
    () => ProfileDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<PostDetailsDataSource>(
    () => PostDetailsDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<EmailVerificationDataSource>(
    () => EmailVerificationDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AddPatientDataSource>(
    () => AddPatientDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<PatientSectionsDataSource>(
    () => PatientSectionsDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<PatientCommentsDataSource>(
    () => PatientCommentsDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<SearchDataSource>(() => SearchDataSourceImpl(sl()));
  sl.registerLazySingleton<OutcomeDataSource>(
    () => OutcomeDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<CurrentDoctorPatientsDataSource>(
    () => CurrentDoctorPatientsDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AllDoctorsPatientsDataSource>(
    () => AllDoctorsPatientsDataSourceImpl(sl(), DioExportStatusApi(sl())),
  );
  sl.registerLazySingleton<PatientSectionDetailsDataSource>(
    () => PatientSectionDetailsDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<DoctorProfileViewDataSource>(
    () => DoctorProfileViewDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<DoctorInfoViewDataSource>(
    () => DoctorInfoViewDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ContactUsDataSource>(
    () => ContactUsDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<RecordDataSource>(() => RecordDataSourceImpl(sl()));
  sl.registerLazySingleton<AiFormUploadDatasource>(
    () => AiFormUploadDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<SplashDataSource>(() => SplashDataSourceImpl(sl()));
  sl.registerLazySingleton<ChangePasswordDataSource>(
    () => ChangePasswordDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ProfilePatientsDataSource>(
    () => ProfilePatientsDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<SendConsultationDataSource>(
    () => SendConsultationDataSourceImpl(sl()),
  );

  sl.registerLazySingleton<ConsultationDataSource>(
    () => ConsultationDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ConsultationDetailsDataSource>(
    () => ConsultationDetailsDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<CommunityDatasource>(
    () => CommunityDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<ConsultationFromAIDatasource>(
    () => ConsultationFromAIDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<CreatePostInCommunityDatasource>(
    () => CreatePostInCommunityDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<ShowSingleFeedDatasource>(
    () => ShowSingleFeedDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<GroupDetailsInCommunityDatasource>(
    () => GroupDetailsInCommunityDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<GroupMembersDatasource>(
    () => GroupMembersDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<AllGroupsInCommunityDatasource>(
    () => AllGroupsInCommunityDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<CreateGroupInCommunityDatasource>(
    () => CreateGroupInCommunityDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<CommunitySearchDatasource>(
    () => CommunitySearchDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<SavedPostsDataSource>(
    () => SavedPostsDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AllDoctorPostsDatasource>(
    () => AllDoctorPostsDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<MoreDataSource>(() => MoreDataSourceImpl(sl()));
  sl.registerLazySingleton<MarkedPatientsDataSource>(
    () => MarkedPatientsDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<InboxDataSource>(() => InboxDataSourceImpl(sl()));
  sl.registerLazySingleton<ChatRoomDataSource>(
    () => ChatRoomDataSourceImpl(sl()),
  );
  sl.registerLazySingleton(() => ChatRealtimeService(sl()));
  sl.registerLazySingleton(() => ChatBlockService(sl(), sl()));
  //! Repository
  sl.registerLazySingleton<AuthenticationRepository>(
    () => AuthenticationRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<ResetPasswordRepository>(
    () => ResetPasswordRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<PostDetailsRepository>(
    () => PostDetailsRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<EmailVerificationRepository>(
    () => EmailVerificationRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<AddPatientRepository>(
    () => AddPatientRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<PatientSectionsRepository>(
    () => PatientSectionsRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<PatientCommentsRepository>(
    () => PatientCommentsRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<SearchRepository>(
    () => SearchRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<OutcomeRepository>(
    () => OutcomeRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<CurrentDoctorPatientsRepository>(
    () => CurrentDoctorPatientsRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<AllDoctorsPatientsRepository>(
    () => AllDoctorsPatientsRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<PatientSectionDetailsRepository>(
    () => PatientSectionDetailsRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<DoctorProfileViewRepository>(
    () => DoctorProfileViewRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<DoctorInfoViewRepository>(
    () => DoctorInfoViewRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<ContactUsRepository>(
    () => ContactUsRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<RecordRepository>(
    () => RecordRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<WebToolsRepository>(
    () => DioWebToolsRepository(sl(), sl()),
  );
  sl.registerLazySingleton<CompletenessRepository>(
    () => DioCompletenessRepository(sl()),
  );
  sl.registerLazySingleton<PatientFileRepository>(
    () => DioPatientFileRepository(sl()),
  );
  sl.registerLazySingleton<PatientApiV4>(() => PatientApiV4(sl()));
  sl.registerLazySingleton<CasesApi>(() => DioCasesApi(sl()));
  sl.registerLazySingleton<PollsApi>(() => DioPollsApi(sl()));
  sl.registerLazySingleton<CommunityApi>(() => DioCommunityApi(sl()));
  sl.registerLazySingleton<ChatV4Api>(() => DioChatV4Api(sl()));
  sl.registerLazySingleton<AccountApi>(() => DioAccountApi(sl()));
  sl.registerLazySingleton<CentersApi>(() => PatientApiCenters(sl()));
  sl.registerLazySingleton<MedicationsApi>(() => DioMedicationsApi(sl()));
  sl.registerLazySingleton<LabTrendsApi>(() => DioLabTrendsApi(sl()));
  sl.registerLazySingleton<ReportApi>(() => DioReportApi(sl()));
  sl.registerLazySingleton<ReportLinksApi>(() => DioReportLinksApi(sl()));
  sl.registerLazySingleton<CommunityReportApi>(
    () => DioCommunityReportApi(sl()),
  );
  sl.registerLazySingleton<AccountDeletionApi>(
    () => DioAccountDeletionApi(sl()),
  );
  sl.registerLazySingleton<TemplatesApi>(() => DioTemplatesApi(sl()));
  sl.registerLazySingleton<OwnDosesApi>(() => DioOwnDosesApi(sl()));
  sl.registerLazySingleton<AiDraftApi>(() => DioAiDraftApi(sl()));
  sl.registerLazySingleton<InsightsApi>(() => DioInsightsApi(sl()));
  sl.registerLazySingleton<ResearchMeApi>(() => DioResearchMeApi(sl()));
  sl.registerLazySingleton<ResearchApi>(() => DioResearchApi(sl()));
  sl.registerLazySingleton<MyResearchApi>(() => DioMyResearchApi(sl()));
  sl.registerLazySingleton<StudiesApi>(() => DioStudiesApi(sl()));
  sl.registerLazySingleton<PatientConsultationsApi>(
    () => DioPatientConsultationsApi(sl()),
  );
  sl.registerLazySingleton<AiApi>(() => DioAiApi(sl()));
  sl.registerLazySingleton<DoctorProfileApi>(() => DioDoctorProfileApi(sl()));
  sl.registerLazySingleton<DoctorPapersApi>(() => DioDoctorPapersApi(sl()));
  sl.registerLazySingleton<ChallengeApi>(() => DioChallengeApi(sl()));
  sl.registerLazySingleton<DoctorInviteApi>(() => DioDoctorInviteApi(sl()));
  sl.registerLazySingleton<CaseTeamApi>(() => DioCaseTeamApi(sl()));
  sl.registerLazySingleton<ConsultationInviteApi>(
    () => DioConsultationInviteApi(sl()),
  );
  sl.registerLazySingleton<MyInviteStore>(() => MyInviteStore(sl()));
  sl.registerLazySingleton<NationalIdRepository>(
    () => DioNationalIdRepository(sl()),
  );
  sl.registerLazySingleton<RegistriesApi>(() => DioRegistriesApi(sl()));
  sl.registerLazySingleton<AiFormUploadRepo>(
    () => AiFormUploadRepoImpl(sl(), sl()),
  );
  sl.registerLazySingleton<SplashRepository>(
    () => SplashRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<ChangePasswordRepository>(
    () => ChangePasswordRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<ProfilePatientsRepository>(
    () => ProfilePatientsRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<SendConsultationRepository>(
    () => SendConsultationRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<ConsultationRepository>(
    () => ConsultationRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<ConsultationDetailsRepository>(
    () => ConsultationDetailsRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<CommunityRepository>(
    () => CommunityRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<ConsultationFromAIRepository>(
    () => ConsultationFromAIRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<CreatePostInCommunityRepository>(
    () => CreatePostInCommunityRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<ShowSingleFeedRepository>(
    () => ShowSingleFeedRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<GroupDetailsInCommunityRepository>(
    () => GroupDetailsInCommunityRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<GroupMembersRepository>(
    () => GroupMembersRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<AllGroupsInCommunityRepository>(
    () => AllGroupsInCommunityRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<CreateGroupInCommunityRepository>(
    () => CreateGroupInCommunityRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<CommunitySearchRepository>(
    () => CommunitySearchRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<SavedPostsRepository>(
    () => SavedPostsRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<AllDoctorPostsRepository>(
    () => AllDoctorPostsRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<MoreRepository>(
    () => MoreRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<MarkedPatientsRepository>(
    () => MarkedPatientsRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<InboxRepository>(
    () => InboxRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<ChatRoomRepository>(
    () => ChatRoomRepositoryImpl(sl(), sl()),
  );

  //! USECASES
  if (!GetIt.I.isRegistered<SignInUsecase>()) {
    sl.registerFactory<SignInUsecase>(() => SignInUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<RegisterUsecase>()) {
    sl.registerFactory<RegisterUsecase>(() => RegisterUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<SendEmailForResetPasswordUsecase>()) {
    sl.registerFactory<SendEmailForResetPasswordUsecase>(
      () => SendEmailForResetPasswordUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<VerifyOTPForResetPasswordUsecase>()) {
    sl.registerFactory<VerifyOTPForResetPasswordUsecase>(
      () => VerifyOTPForResetPasswordUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<ChangePasswordForResetPasswordUsecase>()) {
    sl.registerFactory<ChangePasswordForResetPasswordUsecase>(
      () => ChangePasswordForResetPasswordUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetHomeUsecase>()) {
    sl.registerFactory<GetHomeUsecase>(() => GetHomeUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<GetUserMeUsecase>()) {
    sl.registerFactory<GetUserMeUsecase>(() => GetUserMeUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<GetRolePermissionsUsecase>()) {
    sl.registerFactory<GetRolePermissionsUsecase>(
      () => GetRolePermissionsUsecase(sl()),
    );
  }

  if (!GetIt.I.isRegistered<UpdateNotificationUsecase>()) {
    sl.registerFactory<UpdateNotificationUsecase>(
      () => UpdateNotificationUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetAllNotificationUsecase>()) {
    sl.registerFactory<GetAllNotificationUsecase>(
      () => GetAllNotificationUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<UploadProfileImageUsecase>()) {
    sl.registerFactory<UploadProfileImageUsecase>(
      () => UploadProfileImageUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<SignOutUsecase>()) {
    sl.registerFactory<SignOutUsecase>(() => SignOutUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<GetPostCommentsUsecase>()) {
    sl.registerFactory<GetPostCommentsUsecase>(
      () => GetPostCommentsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<DeletePostCommentUsecase>()) {
    sl.registerFactory<DeletePostCommentUsecase>(
      () => DeletePostCommentUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<AddCommentOnPostUsecase>()) {
    sl.registerFactory<AddCommentOnPostUsecase>(
      () => AddCommentOnPostUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<SendEmailForVerificationUsecase>()) {
    sl.registerFactory<SendEmailForVerificationUsecase>(
      () => SendEmailForVerificationUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<SendOTPForEmailVerificationUsecase>()) {
    sl.registerFactory<SendOTPForEmailVerificationUsecase>(
      () => SendOTPForEmailVerificationUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetPatientHistoryForAddPatientUsecase>()) {
    sl.registerFactory<GetPatientHistoryForAddPatientUsecase>(
      () => GetPatientHistoryForAddPatientUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<AddPatientForFirstTimetUsecase>()) {
    sl.registerFactory<AddPatientForFirstTimetUsecase>(
      () => AddPatientForFirstTimetUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetPatientSectionsUsecase>()) {
    sl.registerFactory<GetPatientSectionsUsecase>(
      () => GetPatientSectionsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetPatientCommentsUsecase>()) {
    sl.registerFactory<GetPatientCommentsUsecase>(
      () => GetPatientCommentsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<AddPatientCommentsUsecase>()) {
    sl.registerFactory<AddPatientCommentsUsecase>(
      () => AddPatientCommentsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<DeletePatientCommentsUsecase>()) {
    sl.registerFactory<DeletePatientCommentsUsecase>(
      () => DeletePatientCommentsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetSearchHomeUsecase>()) {
    sl.registerFactory<GetSearchHomeUsecase>(() => GetSearchHomeUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<DeletePatientUsecase>()) {
    sl.registerFactory<DeletePatientUsecase>(() => DeletePatientUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<FinalSubmitUsecase>()) {
    sl.registerFactory<FinalSubmitUsecase>(() => FinalSubmitUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<GetOutcomeUsecase>()) {
    sl.registerFactory<GetOutcomeUsecase>(() => GetOutcomeUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<SubmitOutcomeUsecase>()) {
    sl.registerFactory<SubmitOutcomeUsecase>(() => SubmitOutcomeUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<GetCurrentDoctorPatientsUsecase>()) {
    sl.registerFactory<GetCurrentDoctorPatientsUsecase>(
      () => GetCurrentDoctorPatientsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetAllDoctorsPatientsUsecase>()) {
    sl.registerFactory<GetAllDoctorsPatientsUsecase>(
      () => GetAllDoctorsPatientsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetPatientSectionDetailsUsecase>()) {
    sl.registerFactory<GetPatientSectionDetailsUsecase>(
      () => GetPatientSectionDetailsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<UpdatePatientSectionDetailsUsecase>()) {
    sl.registerFactory<UpdatePatientSectionDetailsUsecase>(
      () => UpdatePatientSectionDetailsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<UpdateDoctorProfileUsecase>()) {
    sl.registerFactory<UpdateDoctorProfileUsecase>(
      () => UpdateDoctorProfileUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetDoctorInfoViewUsecase>()) {
    sl.registerFactory<GetDoctorInfoViewUsecase>(
      () => GetDoctorInfoViewUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<AddContactUsUsecase>()) {
    sl.registerFactory<AddContactUsUsecase>(() => AddContactUsUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<ProcessSectionRecordUsecase>()) {
    sl.registerFactory<ProcessSectionRecordUsecase>(
      () => ProcessSectionRecordUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<ProcessSectionImagesUsecase>()) {
    sl.registerFactory<ProcessSectionImagesUsecase>(
      () => ProcessSectionImagesUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<UploadAiFormFilesUsecase>()) {
    sl.registerFactory<UploadAiFormFilesUsecase>(
      () => UploadAiFormFilesUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<DownloadPatientReportUsecase>()) {
    sl.registerFactory<DownloadPatientReportUsecase>(
      () => DownloadPatientReportUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetAppSettingsUsecase>()) {
    sl.registerFactory<GetAppSettingsUsecase>(
      () => GetAppSettingsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<UploadSyndicateCardUsecase>()) {
    sl.registerFactory<UploadSyndicateCardUsecase>(
      () => UploadSyndicateCardUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<ChangePasswordUsecase>()) {
    sl.registerFactory<ChangePasswordUsecase>(
      () => ChangePasswordUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetProfilePatientsUsecase>()) {
    sl.registerFactory<GetProfilePatientsUsecase>(
      () => GetProfilePatientsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetScoreHistoryUsecase>()) {
    sl.registerFactory<GetScoreHistoryUsecase>(
      () => GetScoreHistoryUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetConsultationSearchUsecase>()) {
    sl.registerFactory<GetConsultationSearchUsecase>(
      () => GetConsultationSearchUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<SendConsultationUsecase>()) {
    sl.registerFactory<SendConsultationUsecase>(
      () => SendConsultationUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetInboxUsecase>()) {
    sl.registerFactory<GetInboxUsecase>(() => GetInboxUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<GetCurrentDoctorConsultationUsecase>()) {
    sl.registerFactory<GetCurrentDoctorConsultationUsecase>(
      () => GetCurrentDoctorConsultationUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetReceivedConsultationUsecase>()) {
    sl.registerFactory<GetReceivedConsultationUsecase>(
      () => GetReceivedConsultationUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetConsultationDetailsUsecase>()) {
    sl.registerFactory<GetConsultationDetailsUsecase>(
      () => GetConsultationDetailsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<AddConsultationReplyUsecase>()) {
    sl.registerFactory<AddConsultationReplyUsecase>(
      () => AddConsultationReplyUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetAchievementsUsecase>()) {
    sl.registerFactory<GetAchievementsUsecase>(
      () => GetAchievementsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<ChangeSyndicateCardStatusUsecase>()) {
    sl.registerFactory<ChangeSyndicateCardStatusUsecase>(
      () => ChangeSyndicateCardStatusUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<BlockUserUsecase>()) {
    sl.registerFactory<BlockUserUsecase>(() => BlockUserUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<VerifyUserEmailUsecase>()) {
    sl.registerFactory<VerifyUserEmailUsecase>(
      () => VerifyUserEmailUsecase(sl()),
    );
  }

  if (!GetIt.I.isRegistered<ApplyPatientsFiltersUsecase>()) {
    sl.registerFactory<ApplyPatientsFiltersUsecase>(
      () => ApplyPatientsFiltersUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetAllFeedsUsecase>()) {
    sl.registerFactory<GetAllFeedsUsecase>(() => GetAllFeedsUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<AddLikeOnPostUsecase>()) {
    sl.registerFactory<AddLikeOnPostUsecase>(() => AddLikeOnPostUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<SaveOrUnsavePostUsecase>()) {
    sl.registerFactory<SaveOrUnsavePostUsecase>(
      () => SaveOrUnsavePostUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetAiConsultationHistoryUsecase>()) {
    sl.registerFactory<GetAiConsultationHistoryUsecase>(
      () => GetAiConsultationHistoryUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<SendAiConsultationRequestUsecase>()) {
    sl.registerFactory<SendAiConsultationRequestUsecase>(
      () => SendAiConsultationRequestUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<DeletePostInFeedsUsecase>()) {
    sl.registerFactory<DeletePostInFeedsUsecase>(
      () => DeletePostInFeedsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<CreatePostWithImageInCommunityUsecase>()) {
    sl.registerFactory<CreatePostWithImageInCommunityUsecase>(
      () => CreatePostWithImageInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<CreatePostWithTextInCommunityUsecase>()) {
    sl.registerFactory<CreatePostWithTextInCommunityUsecase>(
      () => CreatePostWithTextInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetCommentsInCommunityUsecase>()) {
    sl.registerFactory<GetCommentsInCommunityUsecase>(
      () => GetCommentsInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<AddLikeOrUnlikeOnCommentInCommunityUsecase>()) {
    sl.registerFactory<AddLikeOrUnlikeOnCommentInCommunityUsecase>(
      () => AddLikeOrUnlikeOnCommentInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<CreateCommentOnPostInCommunityUsecase>()) {
    sl.registerFactory<CreateCommentOnPostInCommunityUsecase>(
      () => CreateCommentOnPostInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<DeleteCommentOnPostInCommunityUsecase>()) {
    sl.registerFactory<DeleteCommentOnPostInCommunityUsecase>(
      () => DeleteCommentOnPostInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<EditPostWithImageInCommunityUsecase>()) {
    sl.registerFactory<EditPostWithImageInCommunityUsecase>(
      () => EditPostWithImageInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<EditPostWithTextInCommunityUsecase>()) {
    sl.registerFactory<EditPostWithTextInCommunityUsecase>(
      () => EditPostWithTextInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<CreateReplyOnCommentInCommunityUsecase>()) {
    sl.registerFactory<CreateReplyOnCommentInCommunityUsecase>(
      () => CreateReplyOnCommentInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetGroupDetailsInCommunityUsecase>()) {
    sl.registerFactory<GetGroupDetailsInCommunityUsecase>(
      () => GetGroupDetailsInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetGroupsTabUsecase>()) {
    sl.registerFactory<GetGroupsTabUsecase>(() => GetGroupsTabUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<JoinGroupInCommunityUsecase>()) {
    sl.registerFactory<JoinGroupInCommunityUsecase>(
      () => JoinGroupInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<LeaveGroupInCommunityUsecase>()) {
    sl.registerFactory<LeaveGroupInCommunityUsecase>(
      () => LeaveGroupInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetGroupMembersUsecase>()) {
    sl.registerFactory<GetGroupMembersUsecase>(
      () => GetGroupMembersUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetPostLikesUsecase>()) {
    sl.registerFactory<GetPostLikesUsecase>(() => GetPostLikesUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<GetMyGroupsUsecase>()) {
    sl.registerFactory<GetMyGroupsUsecase>(() => GetMyGroupsUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<SendGroupInvitationUsecase>()) {
    sl.registerFactory<SendGroupInvitationUsecase>(
      () => SendGroupInvitationUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<RemoveMemberFromGroupUsecase>()) {
    sl.registerFactory<RemoveMemberFromGroupUsecase>(
      () => RemoveMemberFromGroupUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetAllGroupsUsecase>()) {
    sl.registerFactory<GetAllGroupsUsecase>(() => GetAllGroupsUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<CreateGroupInCommunityUsecase>()) {
    sl.registerFactory<CreateGroupInCommunityUsecase>(
      () => CreateGroupInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<DeleteGroupInCommunityUsecase>()) {
    sl.registerFactory<DeleteGroupInCommunityUsecase>(
      () => DeleteGroupInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetTrendingPostsInCommunityUsecase>()) {
    sl.registerFactory<GetTrendingPostsInCommunityUsecase>(
      () => GetTrendingPostsInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetResponseOfSearchInCommunityUsecase>()) {
    sl.registerFactory<GetResponseOfSearchInCommunityUsecase>(
      () => GetResponseOfSearchInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetAllDoctorPostsUsecase>()) {
    sl.registerFactory<GetAllDoctorPostsUsecase>(
      () => GetAllDoctorPostsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetSavedPostsUsecase>()) {
    sl.registerFactory<GetSavedPostsUsecase>(() => GetSavedPostsUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<UpdateGroupTextsInCommunityUsecase>()) {
    sl.registerFactory<UpdateGroupTextsInCommunityUsecase>(
      () => UpdateGroupTextsInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<UpdateGroupHeaderImageInCommunityUsecase>()) {
    sl.registerFactory<UpdateGroupHeaderImageInCommunityUsecase>(
      () => UpdateGroupHeaderImageInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<UpdateGroupImageInCommunityUsecase>()) {
    sl.registerFactory<UpdateGroupImageInCommunityUsecase>(
      () => UpdateGroupImageInCommunityUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetPollVotersUsecase>()) {
    sl.registerFactory<GetPollVotersUsecase>(() => GetPollVotersUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<GetDoctorInvitationsForGroupsUsecase>()) {
    sl.registerFactory<GetDoctorInvitationsForGroupsUsecase>(
      () => GetDoctorInvitationsForGroupsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<AcceptOrDeclineMemberInGroupUsecase>()) {
    sl.registerFactory<AcceptOrDeclineMemberInGroupUsecase>(
      () => AcceptOrDeclineMemberInGroupUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetPostByIdUsecase>()) {
    sl.registerFactory<GetPostByIdUsecase>(() => GetPostByIdUsecase(sl()));
  }
  if (!GetIt.I.isRegistered<UpdateGroupWithHeaderAndGroupImageUsecase>()) {
    sl.registerFactory<UpdateGroupWithHeaderAndGroupImageUsecase>(
      () => UpdateGroupWithHeaderAndGroupImageUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetRecommendationsUsecase>()) {
    sl.registerFactory<GetRecommendationsUsecase>(
      () => GetRecommendationsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<CreateRecommendationsUsecase>()) {
    sl.registerFactory<CreateRecommendationsUsecase>(
      () => CreateRecommendationsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<SearchForDoseInMedicationSectionUsecase>()) {
    sl.registerFactory<SearchForDoseInMedicationSectionUsecase>(
      () => SearchForDoseInMedicationSectionUsecase(sl()),
    );
  }

  if (!GetIt.I.isRegistered<DeletePatientRecommendationUsecase>()) {
    sl.registerFactory<DeletePatientRecommendationUsecase>(
      () => DeletePatientRecommendationUsecase(sl()),
    );
  }

  if (!GetIt.I.isRegistered<UpdatePatientRecommendationUsecase>()) {
    sl.registerFactory<UpdatePatientRecommendationUsecase>(
      () => UpdatePatientRecommendationUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<CreateNewMedicineUsecase>()) {
    sl.registerFactory<CreateNewMedicineUsecase>(
      () => CreateNewMedicineUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetMembersForConsultationUsecase>()) {
    sl.registerFactory<GetMembersForConsultationUsecase>(
      () => GetMembersForConsultationUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<LockOrUnlockConsultationUsecase>()) {
    sl.registerFactory<LockOrUnlockConsultationUsecase>(
      () => LockOrUnlockConsultationUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<RemoveMemberFromConsultationUsecase>()) {
    sl.registerFactory<RemoveMemberFromConsultationUsecase>(
      () => RemoveMemberFromConsultationUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<AddDoctorsForConsultationUsecase>()) {
    sl.registerFactory<AddDoctorsForConsultationUsecase>(
      () => AddDoctorsForConsultationUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<InviteExternalConsultationUsecase>()) {
    sl.registerFactory<InviteExternalConsultationUsecase>(
      () => InviteExternalConsultationUsecase(sl()),
    );
  }

  // Register SendConsultationCubit after all its dependencies
  if (!GetIt.I.isRegistered<SendConsultationCubit>()) {
    sl.registerFactory<SendConsultationCubit>(
      () => SendConsultationCubit(
        sl<GetConsultationSearchUsecase>(),
        sl<SendConsultationUsecase>(),
        sl<SendGroupInvitationUsecase>(),
        sl<GetMembersForConsultationUsecase>(),
        sl<RemoveMemberFromConsultationUsecase>(),
        sl<AddDoctorsForConsultationUsecase>(),
        sl<InviteExternalConsultationUsecase>(),
      ),
    );
  }

  if (!GetIt.I.isRegistered<ChangeLanguageUsecase>()) {
    sl.registerFactory<ChangeLanguageUsecase>(
      () => ChangeLanguageUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<ExportPatientsUsecase>()) {
    sl.registerFactory<ExportPatientsUsecase>(
      () => ExportPatientsUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<MakeMarkPatientUsecase>()) {
    sl.registerFactory<MakeMarkPatientUsecase>(
      () => MakeMarkPatientUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<MakeUnMarkPatientUsecase>()) {
    sl.registerFactory<MakeUnMarkPatientUsecase>(
      () => MakeUnMarkPatientUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<SignInWithGoogleUsecase>()) {
    sl.registerFactory<SignInWithGoogleUsecase>(
      () => SignInWithGoogleUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<SignInWithAppleUsecase>()) {
    sl.registerFactory<SignInWithAppleUsecase>(
      () => SignInWithAppleUsecase(sl()),
    );
  }
  if (!GetIt.I.isRegistered<GetMarkedPatientsUsecase>()) {
    sl.registerFactory<GetMarkedPatientsUsecase>(
      () => GetMarkedPatientsUsecase(sl()),
    );
  }
}
