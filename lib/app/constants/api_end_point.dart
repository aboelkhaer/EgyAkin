import 'package:flutter/foundation.dart';

class ApiEndPoint {
  /// The server every request goes to, and the only place that decides it:
  /// `DioFactory` also points the generated client's requests here.
  ///
  /// Release builds use production and the others the test server, so a store
  /// build cannot go out half on one and half on the other. To use another
  /// server, pass for example `--dart-define=API_HOST=http://127.0.0.1:8000`.
  static const baseUrl = String.fromEnvironment(
    'API_HOST',
    defaultValue: kReleaseMode
        ? 'https://api.egyakin.com'
        : 'https://test.egyakin.com',
  );

  // versioning
  static const versioning = 'v4';

  static const home = '$baseUrl/api/$versioning/homeNew';
  static const signIn = '$baseUrl/api/$versioning/login';
  static const register = '$baseUrl/api/$versioning/register';
  static const emailCheck = '$baseUrl/api/$versioning/email-check';
  static const registrationQuestions =
      '$baseUrl/api/$versioning/registration/questions';
  static const signOut = '$baseUrl/api/$versioning/logout';
  static const allPatients = '$baseUrl/api/$versioning/allPatientsNew';
  static const currentPatientsHome =
      '$baseUrl/api/$versioning/currentPatientsNew';
  static const search = '$baseUrl/api/$versioning/searchNew';
  static const updateProfile = '$baseUrl/api/$versioning/users';
  static const sections = '$baseUrl/api/$versioning/showSections';
  static const getPatientSectionDetails = '$baseUrl/api/$versioning/patient';
  static const deletePatient = '$baseUrl/api/$versioning/patient';
  static const updateSectionDetails = '$baseUrl/api/$versioning/patientsection';
  static const getAddPatientsQuestions = '$baseUrl/api/$versioning/questions';
  static const addPatientForFirstTime = '$baseUrl/api/$versioning/patient';
  static const outcome = '$baseUrl/api/$versioning/patient';
  static const submitOutcome = '$baseUrl/api/$versioning/patientsection';
  static const finalSubmit = '$baseUrl/api/$versioning/submitStatus';
  static const comment = '$baseUrl/api/$versioning/comment';
  static const contactUs = '$baseUrl/api/$versioning/contact';
  static const post = '$baseUrl/api/$versioning/post';
  static const postComments = '$baseUrl/api/$versioning/Postcomments';
  static const showNotification = '$baseUrl/api/$versioning/shownotification';
  static const notification = '$baseUrl/api/$versioning/notification';
  static const oneNotification = '$notification/{id}';
  static const getAllNotifications =
      '$baseUrl/api/$versioning/shownotification';
  static const forgetPassword = '$baseUrl/api/$versioning/forgotpassword';
  static const resetPasswordVerification =
      '$baseUrl/api/$versioning/resetpasswordverification';
  static const changePassword = '$baseUrl/api/$versioning/resetpassword';
  static const sendEmailVerification =
      '$baseUrl/api/$versioning/sendverificationmail';
  static const sendOTPForEmailVerification =
      '$baseUrl/api/$versioning/emailverification';
  static const uploadProfileImage =
      '$baseUrl/api/$versioning/upload-profile-image';
  static const getDoctorInfoView =
      '$baseUrl/api/$versioning/showAnotherProfile';
  static const downloadPatientReport = '$baseUrl/api/$versioning/generatePDF';
  static const appSettings = '$baseUrl/api/$versioning/settings';
  static const uploadSyndicateCard =
      '$baseUrl/api/$versioning/uploadSyndicateCard';
  static const changePasswordFeature =
      '$baseUrl/api/$versioning/changePassword';
  static const getPatientForSpecificDoctor =
      '$baseUrl/api/$versioning/doctorProfileGetPatients';
  static const sendFCMToken = '$baseUrl/api/$versioning/storeFCM';
  static const doctorProfileGetPatients =
      '$baseUrl/api/$versioning/doctorProfileGetPatients';
  static const doctorProfileGetScoreHistory =
      '$baseUrl/api/$versioning/doctorProfileGetScoreHistory';
  static const uploadFileNew = '$baseUrl/api/$versioning/uploadFileNew';
  static const consultationDoctorSearch =
      '$baseUrl/api/$versioning/consultationDoctorSearch';

  /// Same doctor search, minus anyone already in the group or already invited.
  static const groupSearchInvitable = '$baseUrl/api/$versioning/groups';
  static const createConsultation = '$baseUrl/api/$versioning/consultations';
  static const getCurrentDoctorConsultation =
      '$baseUrl/api/$versioning/consultations/sent';
  static const getReceivedConsultation =
      '$baseUrl/api/$versioning/consultations/received';
  static const getConsultationDetails =
      '$baseUrl/api/$versioning/consultations';
  static const addConsultationReply = '$baseUrl/api/$versioning/consultations';
  static String getAchievements(String doctorId) {
    return '$baseUrl/api/$versioning/users/$doctorId/achievements';
  }

  static const syndicateCardVerifyRequest = '$baseUrl/api/$versioning/users';
  static const blockDoctor = '$baseUrl/api/$versioning/users';
  static const verifyDoctorEmail = '$baseUrl/api/$versioning/users';
  static const getPatientFilters = '$baseUrl/api/$versioning/patientFilters';
  static const applyPatientsFilter = '$baseUrl/api/$versioning/patientFilters';
  static const getAllFeeds = '$baseUrl/api/$versioning/feed/posts';
  static const addLikeOnPost = '$baseUrl/api/$versioning/feed/posts';
  static const saveOrUnsavePost = '$baseUrl/api/$versioning/feed/posts';
  static const getAIConsultationHistory =
      '$baseUrl/api/$versioning/AIconsultation-history';
  static const sendAIConsultationRequest =
      '$baseUrl/api/$versioning/AIconsultation';
  static const deletePostInFeeds = '$baseUrl/api/$versioning/feed/posts';
  static const createPostInCommunity = '$baseUrl/api/$versioning/feed/posts';
  static const getCommentsInCommunity = '$baseUrl/api/$versioning/posts';
  static const addLikeAndUnlikeOnCommentInCommunity =
      '$baseUrl/api/$versioning/comments';
  static const createCommentOnPostInCommunity =
      '$baseUrl/api/$versioning/feed/posts';
  static const deleteCommentOnPostInCommunity =
      '$baseUrl/api/$versioning/feed/comments';
  static const editPostInCommunity = '$baseUrl/api/$versioning/feed/posts';
  static const createReplyOnCommentInCommunity =
      '$baseUrl/api/$versioning/feed/posts';
  static const getGroupDetailsInCommunity = '$baseUrl/api/$versioning/groups';
  static const getGroupsTab =
      '$baseUrl/api/$versioning/latest-groups-with-random-posts';
  static const joinGroupInCommunity = '$baseUrl/api/$versioning/groups';
  static const leaveGroupInCommunity = '$baseUrl/api/$versioning/groups';
  static const getGroupMembers = '$baseUrl/api/$versioning/groups';
  static const getPostLikes = '$baseUrl/api/$versioning/posts';
  static const getMyGroups = '$baseUrl/api/$versioning/mygroups';
  static const sendGroupInvitation = '$baseUrl/api/$versioning/groups';
  static const removeMemberFromGroup = '$baseUrl/api/$versioning/groups';
  static const getAllGroups = '$baseUrl/api/$versioning/groups';
  static const createGroupInCommunity = '$baseUrl/api/$versioning/groups';
  static const updateGroupInCommunity = '$baseUrl/api/$versioning/groups';
  static const deleteGroupInCommunity = '$baseUrl/api/$versioning/groups';
  static const getTrendingPostsInCommunity =
      '$baseUrl/api/$versioning/feed/trendingPosts';
  static const getCommunitySearchResponse =
      '$baseUrl/api/$versioning/feed/searchPosts';
  static const getAllDoctorPosts = '$baseUrl/api/$versioning/doctorposts';
  static const getSavedPosts = '$baseUrl/api/$versioning/doctorsavedposts';
  static const addVoteForPollInPosts = '$baseUrl/api/$versioning/polls';
  static const addOptionOnPoll = '$baseUrl/api/$versioning/polls';
  static const getPollVoters = '$baseUrl/api/$versioning/polls';
  static const getDoctorInvitationsForGroups =
      '$baseUrl/api/$versioning/groups/invitations';
  static const acceptOrDeclineMemberInGroup = '$baseUrl/api/$versioning/groups';
  static const getPostById = '$baseUrl/api/$versioning/feed/posts';
  static const getRecommendations = '$baseUrl/api/$versioning/recommendations';
  static const createPatientRecommendation =
      '$baseUrl/api/$versioning/recommendations';
  static const searchForDoseInMedicationSection =
      '$baseUrl/api/$versioning/dose/search';
  static const deletePatientRecommendation =
      '$baseUrl/api/$versioning/recommendations';
  static const updatePatientRecommendation =
      '$baseUrl/api/$versioning/recommendations';
  static const createNewMedicine = '$baseUrl/api/$versioning/dose';
  static const getMembersForConsultation =
      '$baseUrl/api/$versioning/consultations';
  static const lockOrUnlockConsultation =
      '$baseUrl/api/$versioning/consultations';
  static const removeMemberFromConsultation =
      '$baseUrl/api/$versioning/consultations';
  static const addDoctorsForConsultation =
      '$baseUrl/api/$versioning/consultations';

  /// Invite a doctor with no EGYAKIN account by email.
  static const inviteExternalConsultation =
      '$baseUrl/api/$versioning/consultations';
  static const changeLanguage = '$baseUrl/api/$versioning/user/locale';
  static const exportFilteredPatients =
      '$baseUrl/api/$versioning/exportFilteredPatients';
  static const makeMarkPatient = '$baseUrl/api/$versioning/markedPatients';
  static const makeUnMarkPatient = '$baseUrl/api/$versioning/markedPatients';
  static const signInWithGoogle = '$baseUrl/api/$versioning/auth/social/google';
  static const signInWithApple = '$baseUrl/api/$versioning/auth/social/apple';
  static const getMarkedPatients = '$baseUrl/api/$versioning/markedPatients';
  static const getRolePermissions =
      '$baseUrl/api/$versioning/user/role-permissions';

  /// Account state without the home dashboard (needed for `normal` users).
  static const userMe = '$baseUrl/api/$versioning/user/me';
  static const processSection =
      '$baseUrl/api/$versioning/ai-form/process-section';

  // Chat & Inbox (V3)
  static const inbox = '$baseUrl/api/$versioning/inbox';
  static const chatConversations =
      '$baseUrl/api/$versioning/chat/conversations';
  static const chatUsersSearch = '$baseUrl/api/$versioning/chat/users/search';
  static const chatMessagesSearch =
      '$baseUrl/api/$versioning/chat/messages/search';
  static const chatBlockedUsers = '$baseUrl/api/$versioning/chat/blocked-users';

  // Tool pages opened inside the app (v4 only).
  static const webToolsCode = '$baseUrl/api/v4/web-tools/code';
  static const siteTools = '$baseUrl/api/v4/site-tools';

  /// Case completeness and the review before final submit (v4 only).
  static String patientCompleteness(String patientId) =>
      '$baseUrl/api/v4/patients/$patientId/completeness';
  static String patientReview(String patientId) =>
      '$baseUrl/api/v4/patients/$patientId/review';

  /// The v4 patient file (overview) and its journey.
  static String patientFile(String patientId) =>
      '$baseUrl/api/v4/patients/$patientId';
  static String patientJourney(String patientId) =>
      '$baseUrl/api/v4/patients/$patientId/journey';

  /// Overview cards (kidney function, trends, to do, discussion) and the
  /// Reports & files list (v4 only).
  static String patientSummary(String patientId) =>
      '$baseUrl/api/v4/patients/$patientId/summary';
  static String patientFiles(String patientId) =>
      '$baseUrl/api/v4/patients/$patientId/files';
  /// Age, sex and governorate from an Egyptian national ID (v4 only).
  static const nationalIdParse = '$baseUrl/api/v4/national-id/parse';

  /// Ably TokenRequest — app root, not under `/api/v3`.
  static const ablyToken = '$baseUrl/broadcasting/ably-token';
}
