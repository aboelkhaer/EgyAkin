import 'package:dio/dio.dart';
import 'package:egy_akin/features/all_doctors_patients/data/models/export_patients_model_response.dart';
import 'package:egy_akin/features/authentication/data/models/authentication_with_google_model_response.dart';
import 'package:egy_akin/features/consultation_details/data/models/lock_or_unlock_consultation_model_response.dart';
import 'package:egy_akin/features/group_members/data/models/get_post_likes_model_response.dart';
import 'package:egy_akin/features/marked_patients/data/models/get_marked_patients_model_response.dart';
import 'package:egy_akin/features/more/data/models/change_language_model_response.dart';
import 'package:egy_akin/features/patient_section_details/data/models/create_new_medicine_model_response.dart';
import 'package:egy_akin/features/patient_section_details/data/models/create_patient_recommendation_model_response.dart';
import 'package:egy_akin/features/patient_section_details/data/models/delete_patient_recommendation_model_response.dart';
import 'package:egy_akin/features/patient_section_details/data/models/get_recommendations_model_response.dart';
import 'package:egy_akin/features/patient_section_details/data/models/search_for_dose_model_response.dart';
import 'package:egy_akin/features/patient_section_details/data/models/update_patient_recommendation_model_response.dart';
import 'package:egy_akin/features/patient_sections/data/models/make_mark_patient_model_response.dart';
import 'package:egy_akin/features/patient_sections/data/models/make_unmark_patient_model_response.dart';
import 'package:egy_akin/features/send_consultation/data/models/add_doctors_for_consultation_model_response.dart';
import 'package:egy_akin/features/send_consultation/data/models/get_members_for_consultation_model_response.dart';
import 'package:egy_akin/features/send_consultation/data/models/invite_external_model_response.dart';
import 'package:egy_akin/features/send_consultation/data/models/remove_member_from_consultation_model_response.dart';
import 'package:egy_akin/features/show_single_feed/data/models/get_post_by_id_model_response.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/chat/data/models/chat_conversations_list_models.dart';
import 'package:egy_akin/features/chat/data/models/chat_media_list_models.dart';
import 'package:egy_akin/features/inbox/data/models/get_inbox_model_response.dart';
import 'package:retrofit/retrofit.dart';
import '../../exports.dart';
part 'api_services.g.dart';

@RestApi(baseUrl: ApiEndPoint.baseUrl)
abstract class ApiServices {
  factory ApiServices(Dio dio, {String baseUrl}) = _ApiServices;

  @POST(ApiEndPoint.signOut)
  Future<SignOutModelResponse> signOut();

  @POST(ApiEndPoint.signIn)
  Future<AuthenticationModelResponse> signIn(
    @Field('email') String email,
    @Field('password') String password,
    @Field('fcmToken') String? fcmToken,
    @Field('deviceId') String deviceId,
  );
  @POST(ApiEndPoint.register)
  Future<AuthenticationModelResponse> register(
    @Body() Map<String, dynamic> doctorModel,
  );

  /// Sign-up, step 1: `data.available` is false when the e-mail already has
  /// an account (no token required).
  @POST(ApiEndPoint.emailCheck)
  Future<Map<String, dynamic>> checkEmail(@Field('email') String email);

  /// Public form schema for sign-up / profile (no token required).
  @GET(ApiEndPoint.registrationQuestions)
  Future<Map<String, dynamic>> getRegistrationQuestions();

  @GET(ApiEndPoint.allPatients)
  Future<GetAllDoctorsPatientsModelResponse> getAllPatients(
    @Query('page') int pageNumber,
    @Query('sort') String? sort,
    @Query('direction') String? direction,
  );

  @GET('${ApiEndPoint.doctorProfileGetPatients}/{doctorId}')
  Future<GetProfilePatientsModelResponse> getProfilePatients(
    @Query('page') int pageNumber,
    @Path('doctorId') String doctorId,
    @Query('sort') String? sort,
    @Query('direction') String? direction,
  );

  @GET(ApiEndPoint.currentPatientsHome)
  Future<GetDoctorPatientsModelResponse> getCurrentPatients(
    @Query('page') int pageNumber,
    @Query('sort') String? sort,
    @Query('direction') String? direction,
  );

  @POST(ApiEndPoint.search)
  Future<GetSearchModelResponse> searchHome(
    @Field('patient') String patient,
    @Field('dose') String dose,
    @Field('doctor') String? doctor,
    @Field('sort') String? sort,
    @Field('direction') String? direction,
  );
  /// Dynamic edit-profile body. Always include `"dynamic_form": true`.
  @PUT(ApiEndPoint.updateProfile)
  Future<UpdateDoctorProfileModelResponse> updateProfile(
    @Body() Map<String, dynamic> body,
  );

  @GET('${ApiEndPoint.sections}/{patientId}')
  Future<GetPatientSectionsModelResponse> getPatientSections(
    @Path('patientId') String patientId,
  );

  @GET('${ApiEndPoint.getPatientSectionDetails}/{sectionId}/{patientId}')
  Future<GetPatientSectionDetailsModelResponse> getSectionDetails(
    @Path('sectionId') String sectionId,
    @Path('patientId') String patientId,
  );

  @DELETE('${ApiEndPoint.deletePatient}/{patientId}')
  Future<DeletePatientModelResponse> deletePatient(
    @Path('patientId') String patientId,
  );

  @PUT('${ApiEndPoint.updateSectionDetails}/{sectionId}/{patientId}')
  // @POST(ApiEndPoint.updateSectionDetails)
  Future<UpdatePatientSectionDetailsModelResponse> updateSectionDetails(
    @Path('sectionId') String sectionId,
    @Path('patientId') String patientId,
    @Body() Map<String, dynamic> map,
  );
  @GET('${ApiEndPoint.getAddPatientsQuestions}/{sectionId}')
  Future<GetPatientHistoryForAddPatientModelResponse>
      getPatientHistoryForAddPatient(
    @Path('sectionId') String sectionId,
  );
  @POST(ApiEndPoint.addPatientForFirstTime)
  Future<AddPatientForFirstTimeModelResponse> addPatientForFirstTime(
    @Body() Map<String, dynamic> map,
  );
  @PUT('${ApiEndPoint.submitOutcome}/{sectionId}/{patientId}')
  Future<SubmitOutcomeModelResponse> submitOutcome(
    @Path('sectionId') String sectionId,
    @Path('patientId') String patientId,
    @Body() Map<String, dynamic> map,
  );

  // @GET('${ApiEndPoint.outcome}/{patientId}')
  // Future<GetOutcomeModelResponse> getOutcome(
  //   @Path("patientId") String patientId,
  // );

  @GET('${ApiEndPoint.outcome}/{sectionId}/{patientId}')
  Future<GetOutcomeModelResponse> getOutcome(
    @Path('sectionId') String sectionId,
    @Path('patientId') String patientId,
  );

  @PUT('${ApiEndPoint.finalSubmit}/{patientId}')
  Future<FinalSubmitModelResponse> finalSubmit(
    @Path('patientId') String patientId,
  );
  @GET('${ApiEndPoint.comment}/{patientId}')
  Future<GetPatientCommentsModelResponse> getPatientComments(
    @Path('patientId') String patientId,
  );
  @POST(ApiEndPoint.comment)
  Future<AddPatientCommentsModelResponse> addComment(
    @Field('patient_id') String patientId,
    @Field('content') String content,
  );
  @DELETE('${ApiEndPoint.comment}/{commentId}')
  Future<DeletePatientCommentsModelResponse> deleteComment(
    @Path('commentId') String commentId,
  );
  @POST(ApiEndPoint.contactUs)
  Future<ContactUsModelResponseModelResponse> addContactUs(
    @Field('message') String message,
  );

  @GET('${ApiEndPoint.postComments}/{postId}')
  Future<PostCommentsModelResponse> getPostComments(
    @Path('postId') String postId,
  );
  @DELETE('${ApiEndPoint.postComments}/{commentId}')
  Future<DeletePostCommentModelResponse> deletePostComment(
    @Path('commentId') String commentId,
  );

  // @GET(ApiEndPoint.notification)
  // Future<NotificationModelResponse> getNotifications();

  @GET(ApiEndPoint.getAllNotifications)
  Future<GetAllNotificationsModelResponse> getAllNotifications(
    @Query('page') int pageNumber,
    @Query('category') String? category,
    @Query('unread') int? unread,
  );

  @PUT(ApiEndPoint.notification)
  Future<UpdateNotificationModelResponse> updateNotifications();

  @PUT(ApiEndPoint.oneNotification)
  Future<UpdateNotificationModelResponse> readNotification(@Path('id') int id);

  @DELETE(ApiEndPoint.oneNotification)
  Future<UpdateNotificationModelResponse> deleteNotification(
    @Path('id') int id,
  );

  @POST(ApiEndPoint.postComments)
  Future<AddCommentOnPostModelResponse> addCommentOnPost(
    @Field('post_id') String postId,
    @Field('content') String content,
  );

  @POST(ApiEndPoint.forgetPassword)
  Future<ResetPasswordModelResponse> sendEmailForForgetPassword(
    @Field('email') String email,
  );
  @POST(ApiEndPoint.resetPasswordVerification)
  Future<ResetPasswordModelResponse> verifyOTP(
    @Field('email') String email,
    @Field('otp') String otp,
  );
  @POST(ApiEndPoint.changePassword)
  Future<ResetPasswordModelResponse> changePassword(
    @Field('email') String email,
    @Field('password') String newPassword,
    @Field('reset_token') String? resetToken,
  );
  @POST(ApiEndPoint.sendEmailVerification)
  Future<SendEmailForVerificationModelResponse> sendEmailVerification();

  @POST(ApiEndPoint.sendOTPForEmailVerification)
  Future<SendOTPForEmailVerificationModelResponse> sendOTPForEmailVerification(
    @Field('otp') String otp,
  );

  @GET(ApiEndPoint.home)
  Future<HomeModelResponse> getHome();

  /// Account flags/counts without dashboard data. Safe for blocked users.
  @GET(ApiEndPoint.userMe)
  Future<UserMeResponse> getUserMe();

  @POST(ApiEndPoint.uploadProfileImage)
  @MultiPart()
  Future<UploadProfileImageModelResponse> uploadProfileImage(
    @Part() MultipartFile image,
  );

  @GET('${ApiEndPoint.getDoctorInfoView}/{doctorId}')
  Future<DoctorInfoViewModelResponse> getDoctorInfoView(
    @Path('doctorId') String doctorId,
  );

  @GET('${ApiEndPoint.downloadPatientReport}/{patientId}')
  Future<DownloadPatientReportModelResponse> downloadPatientReport(
    @Path('patientId') String patientId,
  );

  @GET(ApiEndPoint.appSettings)
  Future<GetAppSettingsModelResponse> getAppSettings();

  @POST(ApiEndPoint.uploadSyndicateCard)
  @MultiPart()
  Future<UploadSyndicateCardModelResponse> uploadSyndicateCard(
    @Part(name: 'syndicate_card') MultipartFile image,
  );

  @POST(ApiEndPoint.changePasswordFeature)
  Future<ChangePasswordModelResponse> changePasswordFeature(
    @Field('current_password') String oldPassword,
    @Field('new_password') String newPassword,
  );
  @POST(ApiEndPoint.sendFCMToken)
  Future<SendFCMTokenModelResponse> sendFCMToken(
    @Field('token') String? fcmToken,
  );

  @GET('${ApiEndPoint.doctorProfileGetScoreHistory}/{doctorId}')
  Future<GetDoctorProfileScoreModelResponse> getDoctorProfileScoreHistory(
    @Query('page') int pageNumber,
    @Path('doctorId') String doctorId,
  );

  @POST('${ApiEndPoint.consultationDoctorSearch}/{searchContent}')
  Future<GetConsultationSearchModelResponse> consultationDoctorSearch(
    @Path('searchContent') String searchContent, {
    @Query('about_patient_id') String? aboutPatientId,
  });

  /// Doctors who can still be invited into [groupId]. Same response shape as
  /// [consultationDoctorSearch], so it parses into the same model.
  @POST('${ApiEndPoint.groupSearchInvitable}/{groupId}/searchInvitable')
  Future<GetConsultationSearchModelResponse> searchInvitableDoctors(
    @Path('groupId') String groupId,
    @Field('query') String query,
  );

  @POST(ApiEndPoint.createConsultation)
  Future<SendConsultationModelResponse> sendConsultation(
    @Field('patient_id') String patientId,
    @Field('consult_message') String message,
    @Field('consult_doctor_ids') List<String> doctorsIDS,
  );

  @GET(ApiEndPoint.getCurrentDoctorConsultation)
  Future<List<GetCurrentDoctorConsultationModelResponse>>
      getCurrentDoctorConsultation();

  @GET(ApiEndPoint.getReceivedConsultation)
  Future<List<GetCurrentDoctorConsultationModelResponse>>
      getReceivedConsultation();

  @GET('${ApiEndPoint.getConsultationDetails}/{consultationId}')
  Future<GetConsultationDetailsModelResponse> getConsultationDetails(
    @Path('consultationId') String consultationId,
  );

  @PUT('${ApiEndPoint.addConsultationReply}/{consultationId}')
  Future<AddConsultationReplyModelResponse> addConsultationReply(
    @Path('consultationId') String consultationId,
    @Field('reply') String reply, {
    @Field('client_id') String? clientId,
  });

  @GET('${ApiEndPoint.updateProfile}/{doctorId}/achievements')
  Future<List<GetAchievementsModelResponse>> getAchievements(
    @Path('doctorId') String doctorId,
  );

  @PUT('${ApiEndPoint.syndicateCardVerifyRequest}/{doctorId}')
  Future<SyndicateCardVerifyModelResponse> changeSyndicateCardStatus(
    @Field('isSyndicateCardRequired') String status,
    @Path('doctorId') String doctorId,
  );

  @PUT('${ApiEndPoint.blockDoctor}/{doctorId}')
  Future<BlockUserModelResponse> blockDoctor(
    @Field('blocked') bool status,
    @Path('doctorId') String doctorId,
  );

  @PUT('${ApiEndPoint.verifyDoctorEmail}/{doctorId}')
  Future<VerifyUserEmailModelResponse> verifyDoctorEmail(
    @Field('email_verified_at') dynamic timestamp,
    @Path('doctorId') String doctorId,
  );

  @POST(ApiEndPoint.applyPatientsFilter)
  Future<ApplyPatientFiltersModelResponse> applyPatientFilters(
    @Body() Map<String, dynamic> map,
    @Query('page') int page,
  );

  @GET(ApiEndPoint.getAllFeeds)
  Future<GetPostsCommunityModelResponse> getAllFeeds(
    @Query('page') int pageNumber,
  );

  @POST('${ApiEndPoint.addLikeOnPost}/{postId}/likeOrUnlikePost')
  Future<AddLikeOnPostModelResponse> addLikeOrUnlikeOnPost(
    @Path('postId') String postId,
    @Field('status') String likeOrUnlike,
  );

  @POST('${ApiEndPoint.saveOrUnsavePost}/{postId}/saveOrUnsavePost')
  Future<SaveOrUnsavePostModelResponse> saveOrUnsavePost(
    @Path('postId') String postId,
    @Field('status') String saveOrUnsave,
  );

  @GET('${ApiEndPoint.getAIConsultationHistory}/{patientId}')
  Future<GetAiConsultationHistoryModelResponse> getAIConsultationHistory(
    @Path('patientId') String patientId,
    @Query('page') int page,
  );

  @POST('${ApiEndPoint.sendAIConsultationRequest}/{patientId}')
  Future<SendAIConsultationRequestModelResponse> sendAIConsultationRequest(
    @Path('patientId') String patientId,
  );

  @DELETE('${ApiEndPoint.deletePostInFeeds}/{postId}')
  Future<DeletePostModelResponse> deletePostInFeeds(
    @Path('postId') String postId,
  );

  @POST(ApiEndPoint.createPostInCommunity)
  @MultiPart()
  Future<CreatePostInCommunityModelResponse> createPostWithImageInCommunity(
    @Part(name: 'content') String? postContent,
    @Part(name: 'media_type') String mediaType,
    @Part(name: 'visibility') String visibility,
    @Part(name: 'group_id') String? groupId,
    @Part(name: 'media_path[]') List<MultipartFile> images,
    @SendProgress() ProgressCallback? onSendProgress,
  );

  /// A post with a voice note, whatever else it has.
  @POST(ApiEndPoint.createPostInCommunity)
  Future<CreatePostInCommunityModelResponse> createPostWithVoiceInCommunity(
    @Body() FormData form,
    @SendProgress() ProgressCallback? onSendProgress,
  );

  @POST(ApiEndPoint.createPostInCommunity)
  Future<CreatePostInCommunityModelResponse> createPostWithTextInCommunity(
    @Field('content') String postContent,
    @Field('media_type') String? mediaType,
    @Field('visibility') String visibility,
    @Field('group_id') String? groupId,
    @Field('poll') Map<String, dynamic>? pollModel,
  );
  @GET('${ApiEndPoint.getCommentsInCommunity}/{postId}/comments')
  Future<GetCommentsInCommunityModelResponse> getCommentsInCommunity(
    @Path('postId') String postId,
    @Query('page') int pageNumber,
  );

  @POST(
      '${ApiEndPoint.addLikeAndUnlikeOnCommentInCommunity}/{commentId}/likeOrUnlikeComment')
  Future<AddLikeOrUnlikeOnCommentInCommunityModelResponse>
      addLikeAndUnlikeOnCommentInCommunity(
    @Path('commentId') String commentId,
    @Field('status') String status,
  );

  @POST('${ApiEndPoint.createCommentOnPostInCommunity}/{postId}/comment')
  Future<CreateCommentOnPostInCommunityModelResponse>
      createCommentOnPostInCommunity(
    @Path('postId') String postId,
    @Field('comment') String comment,
    @Field('parent_id') int? parentId,
  );

  /// A comment or a reply with pictures or a voice note.
  @POST('${ApiEndPoint.createCommentOnPostInCommunity}/{postId}/comment')
  Future<CreateCommentOnPostInCommunityModelResponse>
      createCommentWithFilesInCommunity(
    @Path('postId') String postId,
    @Body() FormData form,
    @SendProgress() ProgressCallback? onSendProgress,
  );

  @DELETE('${ApiEndPoint.deleteCommentOnPostInCommunity}/{commentId}')
  Future<DeleteCommentOnPostInCommunityModelResponse>
      deleteCommentOnPostInCommunity(
    @Path('commentId') String commentId,
  );

  @POST('${ApiEndPoint.editPostInCommunity}/{postId}')
  Future<EditPostInCommunityModelResponse> editPostWithTextInCommunity(
    @Path('postId') String postId,
    @Field('content') String postContent,
    @Field('media_type') String? mediaType,
    @Field('visibility') String visibility,
    @Field('group_id') String? groupId,
    @Field('poll') Map<String, dynamic>? pollModel,
  );

  @POST('${ApiEndPoint.editPostInCommunity}/{postId}')
  @MultiPart()
  Future<EditPostInCommunityModelResponse> editPostWithImageInCommunity(
    @Path('postId') String postId,
    @Part(name: 'content') String? postContent,
    @Part(name: 'media_type') String mediaType,
    @Part(name: 'visibility') String visibility,
    @Part(name: 'group_id') String? groupId,
    @Part(name: 'media_path[]') List<MultipartFile> images,
    @Part(name: 'existing_media_path[]') List<String> existingMediaPath,
    @SendProgress() ProgressCallback? onSendProgress,
  );

  /// An edit that brings another voice note or takes the old one away.
  @POST('${ApiEndPoint.editPostInCommunity}/{postId}')
  Future<EditPostInCommunityModelResponse> editPostWithVoiceInCommunity(
    @Path('postId') String postId,
    @Body() FormData form,
    @SendProgress() ProgressCallback? onSendProgress,
  );

  // @POST('${ApiEndPoint.editPostInCommunity}/{postId}')
  // Future<EditPostInCommunityModelResponse> editPostWithImageLinksInCommunity(
  //   @Path('postId') String postId,
  //   @Field('content') String postContent,
  //   @Field("media_type") String? mediaType,
  //   @Field("visibility") String visibility,
  //   @Field("group_id") String? groupId,
  //   @Field("existing_media_path") String existingMediaPath,
  // );

  @POST('${ApiEndPoint.createReplyOnCommentInCommunity}/{postId}/comment')
  Future<CreateReplyOnCommentInCommunityModelResponse>
      createReplyOnCommentInCommunity(
    @Path('postId') String postId,
    @Field('comment') String comment,
    @Field('parent_id') int? parentId,
  );

  @GET('${ApiEndPoint.getGroupDetailsInCommunity}/{groupId}/detailsWithPosts')
  Future<GetGroupDetailsInCommunityModelResponse> getGroupDetailsInCommunity(
    @Path('groupId') String groupId,
    @Query('page') int pageNumber,
  );

  @GET(ApiEndPoint.getGroupsTab)
  Future<GetGroupsTabModelResponse> getGroupsTab(
    @Query('page') int pageNumber,
  );

  @POST('${ApiEndPoint.joinGroupInCommunity}/{groupId}/join')
  Future<JoinGroupModelResponse> joinGroupInCommunity(
    @Path('groupId') String groupId,
  );
  @POST('${ApiEndPoint.leaveGroupInCommunity}/{groupId}/leave')
  Future<LeaveGroupModelResponse> leaveGroupInCommunity(
    @Path('groupId') String groupId,
  );

  @GET('${ApiEndPoint.getGroupMembers}/{groupId}/members')
  Future<GetGroupMembersModelResponse> getGroupMembers(
    @Query('page') int pageNumber,
    @Path('groupId') String groupId,
  );
  @GET('${ApiEndPoint.getPostLikes}/{postId}/likes')
  Future<GetPostLikesModelResponse> getPostLikes(
    @Query('page') int pageNumber,
    @Path('postId') String postId,
  );
  @GET(ApiEndPoint.getMyGroups)
  Future<GetAllGroupsInCommunityModelResponse> getMyGroup(
    @Query('page') int pageNumber,
    @Query('scope') String scope,
  );

  @POST('${ApiEndPoint.sendGroupInvitation}/{groupId}/invite')
  Future<SendInvitationModelResponse> sendGroupInvitation(
    @Path('groupId') String groupId,
    @Field('message') String message,
    @Field('doctor_ids') List<String> doctorsIDS,
  );

  @POST('${ApiEndPoint.removeMemberFromGroup}/{groupId}/removeMember')
  Future<RemoveMemberFromGroupModelResponse> removeMemberFromGroup(
    @Path('groupId') String groupId,
    @Field('doctor_id') String doctorId,
  );

  @GET(ApiEndPoint.getAllGroups)
  Future<GetAllGroupsInCommunityModelResponse> getAllGroups(
    @Query('page') int pageNumber,
  );

  @POST(ApiEndPoint.createGroupInCommunity)
  @MultiPart()
  Future<CreateGroupInCommunityModelResponse> createGroupInCommunity(
    @Part(name: 'name') String name,
    @Part(name: 'header_picture') MultipartFile? headerImage,
    @Part(name: 'group_image') MultipartFile? groupImage,
    @Part(name: 'description') String description,
    @Part(name: 'privacy') String privacy,
  );

  @DELETE('${ApiEndPoint.getAllGroups}/{groupId}')
  Future<DeleteGroupInCommunityModelResponse> deleteGroupInCommunity(
    @Path('groupId') String groupId,
  );

  @GET(ApiEndPoint.getTrendingPostsInCommunity)
  Future<GetTrendingTabInCommunityModelResponse> getTrendingPostsInCommunity(
    @Query('page') int page,
  );

  @POST(ApiEndPoint.getCommunitySearchResponse)
  Future<GetResponseOfSearchModel> getCommunitySearchResponse(
    @Query('page') int page,
    @Field('query') String searchContent,
  );

  @GET('${ApiEndPoint.getAllDoctorPosts}/{doctorId}')
  Future<GetAllDoctorPostsModelResponse> getAllDoctorPosts(
    @Path('doctorId') String doctorId,
    @Query('page') int pageNumber,
  );

  @GET('${ApiEndPoint.getSavedPosts}/{doctorId}')
  Future<GetSavedPostsModelResponse> getSavedPosts(
    @Path('doctorId') String doctorId,
    @Query('page') int pageNumber,
  );
  @POST('${ApiEndPoint.addVoteForPollInPosts}/{pollId}/vote')
  Future<AddVoteAndUnvoteModelResponse> addVoteForPollInPosts(
    @Path('pollId') String pollId,
    @Field('option_id') int optionId,
  );

  @POST('${ApiEndPoint.addOptionOnPoll}/{pollId}/options')
  Future<AddOptionInPollModelResponse> addOptionOnPoll(
    @Path('pollId') String pollId,
    @Field('option_text') String option,
  );

  @POST('${ApiEndPoint.updateGroupInCommunity}/{groupId}')
  Future<UpdateGroupInCommunityModelResponse> updateGroupTextsInCommunity(
    @Path('groupId') String groupId,
    @Field('name') String name,
    @Field('description') String description,
    @Field('privacy') String privacy,
  );
  @POST('${ApiEndPoint.updateGroupInCommunity}/{groupId}')
  @MultiPart()
  Future<UpdateGroupInCommunityModelResponse> updateGroupHeaderImageInCommunity(
    @Path('groupId') String groupId,
    @Part(name: 'name') String name,
    @Part(name: 'header_picture') MultipartFile headerImage,
    @Part(name: 'description') String description,
    @Part(name: 'privacy') String privacy,
  );

  @POST('${ApiEndPoint.updateGroupInCommunity}/{groupId}')
  @MultiPart()
  Future<UpdateGroupInCommunityModelResponse> updateGroupImageInCommunity(
    @Path('groupId') String groupId,
    @Part(name: 'name') String name,
    @Part(name: 'group_image') MultipartFile groupImage,
    @Part(name: 'description') String description,
    @Part(name: 'privacy') String privacy,
  );

  @POST('${ApiEndPoint.updateGroupInCommunity}/{groupId}')
  @MultiPart()
  Future<UpdateGroupInCommunityModelResponse>
      updateGroupWithHeaderAndGroupImageInCommunity(
    @Path('groupId') String groupId,
    @Part(name: 'name') String name,
    @Part(name: 'group_image') MultipartFile groupImage,
    @Part(name: 'header_picture') MultipartFile headerImage,
    @Part(name: 'description') String description,
    @Part(name: 'privacy') String privacy,
  );

  @GET('${ApiEndPoint.getPollVoters}/{pollId}/options/{optionId}/voters')
  Future<GetPollVotersModelResponse> getPollVoters(
    @Path('pollId') String pollId,
    @Path('optionId') String optionId,
    @Query('page') int page,
  );

  @GET('${ApiEndPoint.getDoctorInvitationsForGroups}/{doctorId}')
  Future<GetDoctorInvitationForGroupsModelResponse>
      getDoctorInvitationsForGroups(
    @Path('doctorId') String doctorId,
    @Query('page') int page,
  );

  @POST('${ApiEndPoint.acceptOrDeclineMemberInGroup}/{groupId}/invitation')
  Future<AcceptOrDeclineMemberModelResponse> acceptOrDeclineMemberInGroup(
    @Path('groupId') String groupId,
    @Field('status') String status,
    @Field('invitation_id') int invitationId,
  );

  @GET('${ApiEndPoint.getPostById}/{postId}')
  Future<GetPostByIdModelResponse> getPostById(
    @Path('postId') String postId,
  );

  @GET('${ApiEndPoint.getRecommendations}/{patientId}')
  Future<GetRecommendationsModelResponse> getRecommendations(
    @Path('patientId') String patientId,
  );

  @POST('${ApiEndPoint.createPatientRecommendation}/{patientId}')
  Future<CreatePatientRecommendationModelResponse> createPatientRecommendation(
    @Path('patientId') String patientId,
    @Body() Map<String, dynamic> body,
  );

  @PUT('${ApiEndPoint.updatePatientRecommendation}/{patientId}')
  Future<UpdatePatientRecommendationModelResponse> updatePatientRecommendation(
    @Path('patientId') String patientId,
    @Body() Map<String, dynamic> body,
  );

  @GET('${ApiEndPoint.searchForDoseInMedicationSection}/{dose}')
  Future<SearchForDoseInMedicationSectionModelResponse>
      searchForDoseInMedicationSection(
    @Path('dose') String dose,
    @Query('page') int page,
  );

  @DELETE('${ApiEndPoint.deletePatientRecommendation}/{patientId}')
  Future<DeletePatientRecommendationModelResponse> deletePatientRecommendation(
    @Path('patientId') String patientId,
    @Body() Map<String, dynamic> ids,
  );

  @POST(ApiEndPoint.createNewMedicine)
  Future<CreateNewMedicineModelResponse> createNewMedicine(
    @Field('title') String title,
    @Field('description') String? description,
    @Field('dose') String dose,
  );
  @GET('${ApiEndPoint.getMembersForConsultation}/{consultationId}/members')
  Future<GetMembersForConsultationModelResponse> getMembersForConsultation(
    @Path('consultationId') String consultationId,
  );

  @PUT('${ApiEndPoint.lockOrUnlockConsultation}/{consultationId}/toggle-status')
  Future<LockOrUnlockConsultationModelResponse> lockOrUnlockConsultation(
    @Path('consultationId') String consultationId,
    @Field('is_open') bool isOpen,
  );
  @DELETE(
      '${ApiEndPoint.removeMemberFromConsultation}/{consultationId}/doctors/{doctorId}')
  Future<RemoveMemberFromConsultationModelResponse>
      removeMemberFromConsultation(
    @Path('consultationId') String consultationId,
    @Path('doctorId') String doctorId,
  );

  @POST('${ApiEndPoint.addDoctorsForConsultation}/{consultationId}/add-doctors')
  Future<AddDoctorsForConsultationModelResponse> addDoctorsForConsultation(
    @Path('consultationId') String consultationId,
    @Field('consult_message') String message,
    @Field('consult_doctor_ids') List<String> doctorsIDS,
  );

  @POST(
      '${ApiEndPoint.inviteExternalConsultation}/{consultationId}/invite-external')
  Future<InviteExternalModelResponse> inviteExternalConsultation(
    @Path('consultationId') String consultationId,
    @Body() Map<String, dynamic> body,
  );

  @POST(ApiEndPoint.changeLanguage)
  Future<ChangeLanguageModelResponse> changeLanguage(
    @Field('locale') String locale,
  );

  @POST(ApiEndPoint.exportFilteredPatients)
  Future<ExportPatientsModelResponse> exportFilteredPatients(
    @Body() Map<String, dynamic> map,
  );

  @POST('${ApiEndPoint.makeMarkPatient}/{patientId}')
  Future<MakeMarkPatientModelResponse> makeMarkPatient(
    @Path('patientId') String patientId,
  );

  @DELETE('${ApiEndPoint.makeUnMarkPatient}/{patientId}')
  Future<MakeUnMarkPatientModelResponse> makeUnMarkPatient(
    @Path('patientId') String patientId,
  );

  @POST(ApiEndPoint.signInWithGoogle)
  Future<AuthenticationWithGoogleModelResponse> signInWithGoogle(
    @Field('access_token') String? accessToken,
    @Field('device_id') String deviceId,
    @Field('fcmToken') String? fcmToken,
  );

  @POST(ApiEndPoint.signInWithApple)
  Future<AuthenticationWithGoogleModelResponse> signInWithApple(
    @Field('identity_token') String? identityToken,
    @Field('authorization_code') String? authorizationCode,
    @Field('device_id') String deviceId,
    @Field('fcmToken') String? fcmToken,
    @Field('user') Map<String, dynamic>? user,
  );

  @GET(ApiEndPoint.getMarkedPatients)
  Future<GetMarkedPatientsModelResponse> getMarkedPatients(
    @Query('page') int pageNumber,
    @Query('per_page') int perPage,
    @Query('sort') String? sort,
    @Query('direction') String? direction,
  );
  @GET(ApiEndPoint.getRolePermissions)
  Future<GetPermissionsModelResponse> getRolePermissions();

  @POST(ApiEndPoint.processSection)
  @MultiPart()
  Future<ProcessSectionModelResponse> processSection(
    @Part(name: 'section_id') String sectionId,
    @Part(name: 'audio') MultipartFile audio,
  );

  @POST(ApiEndPoint.processSection)
  @MultiPart()
  Future<ProcessSectionModelResponse> processSectionFiles(
    @Part(name: 'section_id') String sectionId,
    @Part(name: 'images[]') List<MultipartFile> images,
    @Part(name: 'files[]') List<MultipartFile> files,
  );

  // Chat & Inbox (V3)
  @GET(ApiEndPoint.inbox)
  Future<GetInboxModelResponse> getInbox(
    @Query('filter') String filter,
    @Query('page') int page,
    @Query('per_page') int perPage, {
    @Query('archived') int? archived,
  });

  /// Conversation list — same envelope for normal (`archived` omit/0) and
  /// archived (`archived=1`). Optional `type` / `page` filters.
  @GET(ApiEndPoint.chatConversations)
  Future<ChatConversationsListModelResponse> getChatConversations({
    @Query('archived') int? archived,
    @Query('type') String? type,
    @Query('page') int? page,
  });

  /// Media gallery for a conversation. `type` is `image` or `file`.
  @GET('${ApiEndPoint.chatConversations}/{id}/media')
  Future<ChatMediaListModelResponse> getChatConversationMedia(
    @Path('id') int id, {
    @Query('type') required String type,
    @Query('chat_type') String? chatType,
    @Query('page') int? page,
  });

  /// Path `{id}` = **context_id** (+ `chat_type` query). Default addressing.
  @GET('${ApiEndPoint.chatConversations}/{id}/messages')
  Future<ChatMessagesListModelResponse> getChatMessages(
    @Path('id') int contextId,
    @Query('chat_type') String chatType,
    @Query('before') int? before,
  );

  /// Path `{id}` = **context_id** (+ `chat_type` part).
  @POST('${ApiEndPoint.chatConversations}/{id}/messages')
  @MultiPart()
  Future<ChatMessageEnvelopeModelResponse> sendChatMessage(
    @Path('id') int contextId,
    @Part(name: 'chat_type') String chatType,
    @Part(name: 'content') String? content,
    @Part(name: 'reply_to_id') int? replyToId,
    @Part(name: 'is_forwarded') String? isForwarded,
    @Part(name: 'images[]') List<MultipartFile> images,
    @Part(name: 'voices[]') List<MultipartFile> voices,
    @Part(name: 'voice_durations[]') List<String> voiceDurations,
    @Part(name: 'files[]') List<MultipartFile> files,
    @Part(name: 'client_id') String? clientId,
    @CancelRequest() CancelToken? cancelToken,
  );

  /// Forward a message into another conversation (server copies attachments).
  /// Path `{id}` = **source conversation_id** (not context_id).
  /// Body: `{ "targets": [{ "id": <context_id>, "chat_type": "private" }] }`.
  @POST('${ApiEndPoint.chatConversations}/{id}/messages/{messageId}/forward')
  Future<ChatMessageEnvelopeModelResponse> forwardChatMessage(
    @Path('id') int conversationId,
    @Path('messageId') int messageId,
    @Body() Map<String, dynamic> body,
  );

  /// Path `{id}` = **context_id**.
  @POST('${ApiEndPoint.chatConversations}/{id}/typing')
  Future<ChatEnvelopeModel> sendChatTyping(
    @Path('id') int contextId,
    @Body() Map<String, dynamic> body,
  );

  /// Path `{id}` = **conversation_id** (not context_id).
  @POST('${ApiEndPoint.chatConversations}/{id}/reactions')
  Future<ChatReactionsEnvelopeModelResponse> toggleChatReaction(
    @Path('id') int conversationId,
    @Body() Map<String, dynamic> body,
  );

  /// Delete message for everyone (own messages).
  /// Path `{id}` = **conversation_id** (not context_id).
  @DELETE('${ApiEndPoint.chatConversations}/{id}/messages/{messageId}')
  Future<ChatEnvelopeModel> deleteChatMessageForEveryone(
    @Path('id') int conversationId,
    @Path('messageId') int messageId,
  );

  /// Delete own messages for everyone in one request.
  /// Path `{id}` = **conversation_id** (not context_id).
  /// Body: `{ "message_ids": [101, 102] }` (1–100 ids).
  /// Data: `{ "deleted": [101], "skipped": [{ "id": 102, "reason": "…" }] }`.
  @DELETE('${ApiEndPoint.chatConversations}/{id}/messages')
  Future<ChatEnvelopeModel> deleteChatMessagesForEveryone(
    @Path('id') int conversationId,
    @Body() Map<String, dynamic> body,
  );

  /// Delete message for me only (others' messages).
  /// Path `{id}` = **conversation_id** (not context_id).
  /// Body: `{ "conversation_id": 1, "message_id": 2 }`.
  @DELETE('${ApiEndPoint.chatConversations}/{id}/messages/{messageId}/mine')
  Future<ChatEnvelopeModel> deleteChatMessageForMe(
    @Path('id') int conversationId,
    @Path('messageId') int messageId,
    @Body() Map<String, dynamic> body,
  );

  /// Edit message text (WhatsApp-style).
  /// Path `{id}` = **conversation_id** (not context_id).
  /// Body: `{ "chat_type": "private", "content": "Edited text" }`.
  @PUT('${ApiEndPoint.chatConversations}/{id}/messages/{messageId}')
  Future<ChatMessageEnvelopeModelResponse> editChatMessage(
    @Path('id') int conversationId,
    @Path('messageId') int messageId,
    @Body() Map<String, dynamic> body,
  );

  @GET(ApiEndPoint.chatUsersSearch)
  Future<ChatUsersSearchModelResponse> searchChatUsers(
    @Query('q') String query,
  );

  @GET(ApiEndPoint.chatMessagesSearch)
  Future<ChatMessageSearchModelResponse> searchChatMessages(
    @Query('q') String query,
    @Query('page') int page,
    @Query('per_page') int perPage, {
    @Query('conversation_id') int? conversationId,
  });

  @POST(ApiEndPoint.chatConversations)
  Future<ChatConversationEnvelopeModelResponse> createGroupConversation(
    @Body() Map<String, dynamic> body,
  );

  @GET('${ApiEndPoint.chatConversations}/{id}')
  Future<ChatConversationEnvelopeModelResponse> getChatConversation(
    @Path('id') int id,
    @Query('chat_type') String chatType,
  );

  /// Rename / update group meta. Prefer query `chat_type` (body alone can be ignored).
  /// JSON body: `{ "chat_type": "...", "name": "..." }`.
  @PUT('${ApiEndPoint.chatConversations}/{id}')
  Future<ChatConversationEnvelopeModelResponse> updateChatConversation(
    @Path('id') int id,
    @Query('chat_type') String chatType,
    @Body() Map<String, dynamic> body,
  );

  /// Update group image (multipart).
  /// Uses POST + `_method=PUT` so PHP/Laravel populates the uploaded file
  /// (multipart bodies on real HTTP PUT are ignored).
  @MultiPart()
  @POST('${ApiEndPoint.chatConversations}/{id}')
  Future<ChatConversationEnvelopeModelResponse> updateChatConversationMedia(
    @Path('id') int id,
    @Query('chat_type') String chatType,
    @Part(name: '_method') String method,
    @Part(name: 'chat_type') String chatTypePart,
    @Part(name: 'image') MultipartFile image,
  );

  @POST('${ApiEndPoint.chatConversations}/{id}/participants')
  Future<ChatEnvelopeModel> addChatParticipants(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  @POST('${ApiEndPoint.chatConversations}/{id}/participants/me')
  Future<ChatEnvelopeModel> leaveChatConversation(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('${ApiEndPoint.chatConversations}/{id}/participants/{userId}')
  Future<ChatEnvelopeModel> removeChatParticipant(
    @Path('id') int id,
    @Path('userId') int userId,
    @Query('chat_type') String chatType,
  );

  /// PUT body: `{ "chat_type": "...", "mute": true|false }`.
  @PUT('${ApiEndPoint.chatConversations}/{id}/mute')
  Future<ChatEnvelopeModel> setChatConversationMute(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  /// PUT body: `{ "chat_type": "...", "pinned": true|false }`.
  @PUT('${ApiEndPoint.chatConversations}/{id}/pin')
  Future<ChatEnvelopeModel> setChatConversationPin(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  /// PUT body: `{ "chat_type": "...", "archived": true|false }`.
  @PUT('${ApiEndPoint.chatConversations}/{id}/archive')
  Future<ChatEnvelopeModel> setChatConversationArchive(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  /// PUT body: `{ "chat_type": "...", "hidden": true }`.
  @PUT('${ApiEndPoint.chatConversations}/{id}/hidden')
  Future<ChatEnvelopeModel> setChatConversationHidden(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  /// PUT body: `{ "chat_type": "...", "unread": true|false }`.
  @PUT('${ApiEndPoint.chatConversations}/{id}/unread')
  Future<ChatEnvelopeModel> setChatConversationUnread(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  @POST('${ApiEndPoint.chatConversations}/{id}/receipts/delivered')
  Future<ChatEnvelopeModel> markChatDelivered(
    @Path('id') int id,
    @Query('chat_type') String chatType,
  );

  /// Users the current doctor has blocked in 1:1 chat (not who blocked you).
  @GET(ApiEndPoint.chatBlockedUsers)
  Future<ChatUsersSearchModelResponse> getChatBlockedUsers();

  /// Idempotent — blocking an already-blocked user returns 200.
  @POST('${ApiEndPoint.chatBlockedUsers}/{userId}')
  Future<ChatEnvelopeModel> blockChatUser(@Path('userId') int userId);

  /// Idempotent — safe if the user was not blocked.
  @DELETE('${ApiEndPoint.chatBlockedUsers}/{userId}')
  Future<ChatEnvelopeModel> unblockChatUser(@Path('userId') int userId);

  /// Not under `/api/v3` — Ably auth for chat realtime.
  @POST(ApiEndPoint.ablyToken)
  Future<AblyTokenRequestModel> getAblyToken();
}
