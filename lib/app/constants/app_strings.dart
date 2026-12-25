class AppStrings {
  //! api strings
  static const String success = 'Success';
  static const String badRequestError = 'This could not be done. Check what you entered and try again.';
  static const String noContentError = 'Success with not content';
  static const String unAuthorizedError = 'You need to sign in again.';
  static const String forbiddenError = 'You are not allowed to do this.';
  static const String internalServerError =
      'Some thing went wrong, try again later';
  static const String notFoundError = 'This is not available any more.';
  static const String conflictError = 'Conflict found, try again later';
  static const String timeoutError = 'Time out, try again late';
  static const String defaultError = 'Some thing went wrong, try again later';
  static const String cacheError = 'The saved data could not be read. Try again.';
  static const String noInternetError = 'Please check your internet connection';
  static const String unknownError = 'Some thing went wrong, try again later';

  //! ------------

  // static const String initialEmail = '';
  // static const String initialPassword = '';

  static const int snackBarDelay = 2;
  /// No wait: requests used to be held back 0.3 seconds. Zero keeps the short
  /// gap in which a screen can show its loading state first.
  static const int delayForAPIRequestInMilliseconds = 0;

  static const int apiTimeOut = 300;
  static const int resendTimer = 60;
  static const String applicationJson = 'application/json';
  static const String contentType = 'content-type';
  static const String accept = 'accept';
  static const String appName = 'EgyAkin';
  static const String somethingWentWrong = 'Something went wrong.';
  /// The server's role is `admin`, so this never matches and the admin-only
  /// tools stay out of the app. That is on purpose: admin work is done in the
  /// admin panel. Do not "fix" the spelling without deciding that first.
  static const String roleAdmin = 'Admin';
  static const String roleUser = 'User';

  static const String passwordMustBeAtLeast6Chars =
      'Password must be at least 6 chars';
  static const String questionTypeMultiple = 'multiple';
  static const String questionTypeString = 'string';
  static const String questionTypeSelect = 'select';
  static const String questionTypeDate = 'date';
  static const String questionTypeFiles = 'files';
  static const String questionTypeDouble = 'double';
  static const String questionTypeRepeatable = 'repeatable';

  static const String pleaseEnterYourEmail = 'Please enter your email';
  static const String pleaseEnterAVlidEmail = 'Please enter a valid email';
  static const String fullRegisterationNumber =
      'Registration Number (رقم القيد الخاص بالنقابة)';

  static const String addComment = 'Add comment';
  static const String ok = 'OK';

  static const String confirmPassword = 'Confirm password';
  static const String password = 'Password';

  static const String comments = 'Comments';

  static const String cancel = 'Cancel';
  static const String writeComment = 'Write comment';
  static const String toAddCommentYouMustVerifyYourEmailAddress =
      'To add comment you must verify your email address';
  static const String toAddConsultationYouMustVerifyYourEmailAddress =
      'To add consultation you must verify your email address';
  static const String toAddConsultationYouMustVerifyYourSyndicateCard =
      'To add consultation you must verify your syndicate card';
  static const String toAddCommentYouMustVerifyYourSyndicateCard =
      'To add comment you must verify your syndicate card';
  static const String verify = 'Verify';
  static const String empty = '';
  static const String yourPatients = 'Your Patients';
  static const String comment = 'Comment';
  static const String successfully = 'Successfully';
  static const String error = 'Error';
  static const String required = 'Required';

  static const String pressAndHoldToViewAllText =
      'Press and hold to view all text.';
  static const String noRouteFound = 'No page found.';

  static const String getStarted = 'Get Started';
  static const String welcomeTitle = 'Welcome To EgyAkin';
  static const String welcomeDescription =
      'Analysis of kidney disease data\nin Egypt';
  static const String onboardingTitle1 = 'Understanding Kidney Health';
  static const String onboardingTitle2 = 'Access to reflux treatment';
  static const String onboardingTitle3 = 'Managing Kidney Conditions';
  static const String onboardingDescription1 =
      'Explore essential information about kidney functions and common issues.';
  static const String onboardingDescription2 =
      'Collecting kidney disease data, analyzing it, and arriving at radical solutions.';
  static const String onboardingDescription3 =
      'Learn about effective strategies for managing kidney conditions and seeking support';
  static const String createAccount = 'Create Account';
  static const String signIn = 'Sign In';
  static const String message = 'Message';
  static const String joinUs = 'Join us';
  static const String dotMark = '.';
  static const String asteriskMark = '*';
  static const String exclamationMark = '!';
  static const String thisFieldIsRequired = 'This field is required.';
  static const String answerHere = 'Answer here';
  static const String filledByAi = 'Filled by AI';
  static const String toAddOutcomeYouMustVerifyYourEmailAddress =
      'To add outcome you must verify your email address';
  static const String submit = 'Submit';
  static const String submitBy = 'Submitted by';
  static const String finalSubmit = 'Final Submit';
  static const String nationalID = 'National ID';
  static const String mobile = 'Mobile';
  static const String string = 'string';
  static const String selectType = 'select';
  static const String multipleType = 'multiple';
  static const String date = 'date';
  static const String addDate = 'Add date';
  static const String enterAllRequiredFieldsPlease =
      'Enter all required fields, please';
  static const String others = 'Others';
  static const String otherField = 'other_field';
  static const String answers = 'answers';
  static const String chooseAtLeastOnOption = 'Choose at least one option';

  static const String alreadyHaveAnAccount = 'Already have an account?';
  static const String register = 'Register';
  static const String signInNow = 'Sign in now!';

  static const String dontHaveAnAccount = 'Don\'t have an account?';
  static const String forgotPassword = 'Forgot Password ?';
  static const String registerNow = 'Register now!';

  static const String notification = 'Notification';

  static const String addPatient = 'Add Patient';
  static const String search = 'Search';
  static const String allPatients = 'All patients';
  static const String ooops = 'Ooops!';
  static const String noInternetConnectionFoundCheckYourConnection =
      'No Internet Connection Found\nCheck Your Connection';
  static const String tryAgain = 'Try Again';
  static const String pleaseWaitAMoment = 'Please wait a moment';
  static const String heightAndWeight = 'Height & weight';
  static const String genderAndAge = 'Gender & age';
  static const String primaryRaceFreeEquation =
      'Primary race-free equation (2021)';
  static const String sobhEquationLabel = 'Sobh Equation';
  static const String mdrdEquationSubtitle = '4-variable IDMS equation';

  static const String feedback = 'Feedback';
  static const String send = 'Send';

  static const String confirm = 'Confirm';
  static const String resend = 'Resend';

  static const String newPatient = 'New Patient';
  static const String outcome = 'Outcome';

  static const String resetPassword = 'Reset Password';
  static const String resetPasswordEnterEmailTitle = 'Enter your email';
  static const String resetPasswordEnterEmailSubtitle =
      'We\'ll send a verification code to reset your password.';
  static const String resetPasswordSetNewTitle = 'Create new password';
  static const String resetPasswordSetNewSubtitle =
      'Choose a strong password to secure your account.';
  static const String continueText = 'Continue';
  static const String back = 'Back';
  static const String content = 'Content';
  static const String exploreCommunity = 'Explore Community';
  static const String topDoctors = 'Top Doctors';
  static const String general = 'General';
  static const String gfrCalculator = 'GFR Calculator';
  static const String privacySecurity = 'Privacy & Security';
  static const String changePassword = 'Change Password';
  static const String changePasswordSubtitle =
      'Keep your account secure with a strong new password.';
  static const String changePasswordFormHint =
      'Enter your current password, then choose a new one that meets the requirements below.';
  static const String changePasswordRequirementsTitle = 'Password requirements';
  static const String changePasswordSecurityTip =
      'Never share your password. Use a unique password you don\'t use elsewhere.';
  static const String emailVerification = 'Email Verification';
  static const String waitingForApproval = 'Waiting for approval...';
  static const String syndicateCardVerification = 'Syndicate card verification';
  static const String privacyPolicy = 'Privacy Policy';
  static const String support = 'Support';
  static const String contactUs = 'Contact us';
  static const String contactUsSubtitle =
      'We\'d love to hear from you. Send feedback or reach our team directly.';
  static const String contactUsSendFeedback = 'Send Feedback';
  static const String contactUsFeedbackHint =
      'Share your questions, suggestions, or report an issue…';
  static const String contactUsEmailSupport = 'Email Support';
  static const String contactUsVisitWebsite = 'Visit Website';
  static const String contactUsSupportEmail = 'Darsh1980@mans.edu.eg';
  static const String contactUsWebsiteUrl = 'https://egyakin.com';
  static const String aboutUs = 'About us';
  static const String account = 'Account';
  static const String consultation = 'Consultation';
  static const String achievements = 'Achievements';
  static const String signOut = 'Sign out';
  static const String manageYourPersonalInfo = 'Manage your personal info.';
  static const String initateOrViewConsultations =
      'Initiate or view consultations.';
  static const String exploreYourAccomplishments =
      'Explore your accomplishments.';
  static const String myPatients = 'My patients';
  static const String verifiedAccount = 'Verified account';
  static const String emailAndSyndicateCardConfirmed =
      'Email & syndicate card confirmed';
  static const String settingsAndMore = 'Settings & more';
  static const String settingsAndMoreSubtitle =
      'Calculator, analytics, privacy...';
  static const String settingsAndMoreCommunitySubtitle =
      'Calculator, language, privacy...';
  static const String settingsAndMoreHeaderSubtitle =
      'Tools, privacy, support, and preferences';
  static const String clinicalTools = 'Clinical tools';
  static const String insightsAndReports = 'Insights and reports';
  static const String accountSecurity = 'Account security';
  static const String verifyYourEmail = 'Verify your email';
  static const String verifyNow = 'Verify now';
  static const String emailVerified = 'Email verified';
  static const String emailNotVerified = 'Email not verified';
  static const String yourEmailIsVerified = 'Your email address is verified';
  static const String tapToVerifyYourEmail = 'Tap to verify your email';
  static const String verifyYourSyndicateCard = 'Verify your syndicate card';
  static const String tapToUploadSyndicateCard =
      'Tap to upload your syndicate card';
  static const String legalInformation = 'Legal information';
  static const String getInTouch = 'Get in touch';
  static const String aboutEgyAkin = 'About EgyAkin';
  static const String preferences = 'Preferences';
  static const String pendingReview = 'Pending review';
  static const String uploadSyndicateCard = 'Upload syndicate card';
  static const String appearance = 'Appearance';
  static const String appLanguage = 'App language';
  static const String profile = 'Profile';
  static const String home = 'Home';
  static const String community = 'Community';
  static const String inbox = 'Chats';
  static const String patient = 'Patient';
  static const String score = 'Score';
  static const String savedPosts = 'Saved Posts';
  static const String allPosts = 'All Posts';
  static const String browseYourPublishedPosts = 'Browse your published posts.';
  static const String editProfile = 'Edit Profile';
  static const String firstName = 'First name';
  static const String lastName = 'Last name';
  static const String email = 'Email';
  static const String phone = 'Phone';
  static const String age = 'Age';
  static const String job = 'Job';
  static const String workplace = 'Workplace';
  static const String highestDegree = 'Highest Degree';
  static const String choose = 'Choose';
  static const String save = 'Save';
  static const String equationType = 'Equation type';
  static const String close = 'Close';
  static const String opened = 'Opened';
  static const String closed = 'Closed';
  static const String height = 'Height';
  static const String heightCm = 'Height/cm';
  static const String pleaseEnterHeight = 'Please enter height';
  static const String weight = 'Weight';
  static const String weightKg = 'Weight/kg';
  static const String pleaseEnterWeight = 'Please enter weight';
  static const String blackRace = 'Black Race';
  static const String yes = 'Yes';
  static const String no = 'No';
  static const String pleaseEnterAge = 'Please enter age';
  static const String creatinineMgDl = 'Creatinine (mg/dL)';
  static const String creatinineUmolL = 'Creatinine (µmol/L)';
  static const String creatinineUnitMgDl = 'mg/dL';
  static const String creatinineUnitUmolL = 'µmol/L';
  static const String cystatinCMgL = 'Cystatin C (mg/L)';
  static const String pleaseEnterCreatinineLevel =
      'Please enter creatinine level';
  static const String pleaseEnterCreatinineOrCystatin =
      'Enter creatinine and/or cystatin C';
  static const String pleaseEnterCystatinLevel =
      'Please enter cystatin C level';
  static const String nkfEgfrCalculator = 'CKD-EPI';
  static const String nkfBiomarker = 'Biomarker';
  static const String nkfUseCreatinine = 'Creatinine';
  static const String nkfUseCystatin = 'Cystatin C';
  static const String nkfUseBoth = 'Both';
  static const String ckdEpiCreatinine2021 =
      'CKD-EPI creatinine equation (2021)';
  static const String ckdEpiCreatinineCystatin2021 =
      'CKD-EPI creatinine-cystatin equation (2021)';
  static const String ckdEpiCystatinC2012 =
      'CKD-EPI cystatin C equation (2012)';
  static const String egfrUnitIndexed = 'mL/min/1.73m²';
  static const String gender = 'Gender';
  static const String male = 'Male';
  static const String female = 'Female';
  static const String calculate = 'Calculate';
  static const String temporaryHistory = 'Temporary History';
  static const String estimatedGfr = 'Estimated eGFR';
  static const String gfrNoHistoryYet =
      'No calculations yet. Results appear here after you calculate.';
  static const String gfrClearAllHistory = 'Clear all';
  static const String gfrClearAllHistoryConfirm =
      'Are you sure you want to clear all GFR calculation history?';
  static const String gfrResult = 'GFR Result';
  static const String yourEstimatedGfrIs = 'Your estimated GFR is';
  static const String inputError = 'Input Error';
  static const String pleaseEnterValidInputValues =
      'Please enter valid input values.';
  static const String oldPassword = 'Old Password';
  static const String newPassword = 'New Password';

  // Password validation messages
  static const String passwordValidationUppercase =
      'password_validation_uppercase';
  static const String passwordValidationSpecial = 'password_validation_special';
  static const String newPasswordRule =
      'Use at least {n} characters, with a capital letter (A-Z), a number and a symbol.';

  // About Us page translations
  static const String welcomeToEgyAkin = 'Welcome to EgyAkin';
  static const String egyAkinDescription =
      'EgyAkin is a comprehensive kidney health management platform dedicated to empowering Egypt\'s fight against kidney failure. We provide cutting-edge data collection, insightful analytics, and robust community support to help healthcare professionals and patients effectively manage and monitor kidney health.';
  static const String ourMission = 'Our Mission';
  static const String ourMissionDescription =
      'Our mission is to improve kidney health outcomes in Egypt by offering a comprehensive platform for managing patient data, calculating key health metrics, and tracking patient progress over time. We strive to provide valuable insights and support to both healthcare providers and patients, fostering a collaborative approach to combating kidney failure.';
  static const String keyFeatures = 'Key Features';
  static const String patientDataManagement = 'Patient Data Management';
  static const String patientDataManagementDesc =
      'Add and manage patients with structured clinical sections, advanced filters, export options, and role-based access for your practice.';
  static const String gfrCalculation = 'eGFR Calculator';
  static const String gfrCalculationDesc =
      'Our program uses the 2021 race-free CKD-EPI equation as the primary eGFR method according to NKF/ASN recommendations, while MDRD and Sobh equations are retained for comparison and research purposes only.';
  static const String aboutRepeatableReadings = 'Repeatable Clinical Readings';
  static const String aboutRepeatableReadingsDesc =
      'Record serial lab values such as creatinine with date and time, edit or remove entries, and review reading history within patient sections.';
  static const String historicalDataTracking = 'Historical Data Tracking';
  static const String historicalDataTrackingDesc =
      'Monitor kidney health over time with longitudinal patient data, section updates, and progress across visits.';
  static const String aboutMedicalCommunity = 'Medical Community & Groups';
  static const String aboutMedicalCommunityDesc =
      'Share posts and images, join specialty groups, create polls, explore trending topics, and collaborate with peers across Egypt.';
  static const String aboutDoctorConsultations = 'Doctor Consultations';
  static const String aboutDoctorConsultationsDesc =
      'Send and respond to clinical consultations between verified doctors, with threaded replies and case follow-up.';
  static const String aiPoweredConsultations = 'AI-Powered Consultations';
  static const String aiPoweredConsultationsDesc =
      'Get AI-assisted clinical guidance and consultation history tailored for nephrology workflows.';
  static const String aboutAiFormAnalysis = 'AI Medical Form Analysis';
  static const String aboutAiFormAnalysisDesc =
      'Upload clinical forms and documents for AI-assisted extraction and analysis to support faster documentation.';
  static const String aboutSecureMessaging = 'Secure Doctor Messaging';
  static const String aboutSecureMessagingDesc =
      'Chat in real time with colleagues in dedicated rooms, with media sharing for coordinated patient care.';
  static const String communitySupport = 'Community Support';
  static const String communitySupportDesc =
      'Connect with healthcare professionals and patients through our community platform for knowledge sharing and support.';
  static const String healthInsights = 'Health Insights';
  static const String healthInsightsDesc =
      'Gain valuable insights to improve kidney health outcomes.';
  static const String disclaimer = 'Disclaimer';
  static const String disclaimerText =
      'This app is intended for informational purposes only and should not be used as a substitute for professional medical advice, diagnosis, or treatment. Always seek the advice of your physician or another qualified health provider with any questions you may have regarding a medical condition.';
  static const String privacyPolicyText =
      'Your privacy is important to us. Please review our Privacy Policy to understand how we collect, use, and protect your information.';
  static const String contactUsText =
      'For support, questions, or feedback, please contact us at:';
  static const String visitOurWebsite = 'Visit our website:';
  static const String supervisorAndResponsible = 'Supervisor and responsible';
  static const String mostafaAbdelsalam = 'Mostafa Abdelsalam (MD, FRCP)';
  static const String mostafaAbdelsalamDesc =
      'Professor of Medicine and Nephrology, Mansoura University and the leader of EgyAkin team.';
  static const String developerInformation = 'Developer Information';
  static const String mohamedIbrahiem = 'Mohamed Ibrahiem';
  static const String mohamedIbrahiemDesc =
      'Software Engineer specializing in backend development. Mohamed is responsible for the backend architecture and integration of the application, contact with';
  static const String moatzAboElyazed = 'Moatz AboElyazed';
  static const String moatzAboElyazedDesc =
      'Software Engineer with expertise in mobile application development. Moatz focuses on the mobile app\'s frontend, user experience, and overall performance, contact with';
  static const String thankYouForChoosingEgyAkin =
      'Thank you for choosing EgyAkin.';
  static const String myConsultations = 'My Consultations';
  static const String received = 'Received';
  static const String patients = 'Patients';
  static const String youShouldVerifyYourSyndicateCardAtFirst =
      'You should verify your syndicate card at first.';
  static const String information = 'Information';
  static const String feeds = 'Feeds';
  static const String trending = 'Trending';
  static const String groups = 'Groups';
  static const String edit = 'Edit';
  static const String delete = 'Delete';
  static const String deletePost = 'Delete Post';
  static const String deletePostQuestion = 'Delete post?';
  static const String areYouSureYouWantToDeleteThisPost =
      'Are you sure you want to delete this post?';
  static const String joinGroup = 'Join Group';
  static const String seeAll = 'See All';
  static const String createFirstGroupInCommunity =
      'Create first group in community';
  static const String postedAt = 'Posted at';
  static const String join = 'Join';
  static const String myGroups = 'My Groups';
  static const String groupInvitationsWithNewLine = 'Group\nInvitations';
  static const String allGroups = 'All Groups';
  static const String leaveGroup = 'Leave Group';
  static const String leaveGroupQuestion =
      'Do you want to leave this group? You will not get its messages anymore.';
  static const String deleteGroup = 'Delete Group';
  static const String fromMembers = 'FromMembers';
  static const String created = 'Created';
  static const String seeMore = 'See more';
  static const String seeLess = 'See less';
  static const String invite = 'Invite';
  static const String decline = 'Decline';
  static const String acceptInvitation = 'Accept invitation';
  static const String joined = 'Joined';
  static const String sendConsultation = 'Send Consultation';
  static const String inviteMembers = 'Invite Members';
  static const String invitation = 'Invitation';
  static const String pleaseSelectAtLeastOneDoctorToProceed =
      'Please select at least one doctor to proceed.';
  static const String writeNoteForChosenDoctors =
      'Write note for chosen doctors.';
  static const String youAreDone = 'You are done?';
  static const String searchWithDoctorNameOrEmail =
      'Search with doctor name or email...';
  static const String noDoctorsFound = 'No doctors found';
  static const String tryDifferentSearchTerms =
      'Try different search terms or check your spelling';
  static const String peopleJoinedCommunity = 'People joined community';
  static const String postLikes = 'Post Likes';
  static const String groupMembers = 'Group Members';
  static const String adminOfGroup = 'Admin';
  static const String ownerOfGroup = 'Owner';
  static const String memberOfGroup = 'Member';
  static const String noData = 'No Data';
  static const String workPlace = 'Work place';
  static const String specialty = 'Specialty';
  static const String id = 'ID';
  static const String registrationNumber = 'Registration number';
  static const String syndicateCardStatus = 'Syndicate card status';
  static const String syndicateCard = 'Syndicate card';
  static const String reject = 'Reject';
  static const String noSyndicateCard = 'No syndicate card yet.';
  static const String blocked = 'Blocked';
  static const String lockConsultation = 'Lock Consultation';
  static const String unlockConsultation = 'Unlock Consultation';
  static const String consultationLocked = 'Consultation Locked';
  static const String consultationUnlocked = 'Consultation Unlocked';
  static const String adminSide = 'Admin side';
  static const String dose = 'Dose';
  static const String createFilter = 'Create filter';
  static const String reset = 'Reset';
  static const String apply = 'Apply';
  static const String scoreHistory = 'Score History';
  static const String points = 'Points';
  static const String point = 'Point';
  static const String posts = 'Posts';
  static const String replyTo = 'Reply to';
  static const String attention = 'Attention';
  static const String areYouSureToDeleteComment =
      'Are you sure to delete comment?';
  static const String deleteCommentQuestion = 'Delete comment?';
  static const String deleteReplyQuestion = 'Delete reply?';
  static const String thisReplyWillBePermanentlyRemoved =
      'This reply will be permanently removed from the thread.';
  static const String areYouSureYouWantToDelete =
      'Are you sure you want to delete';
  static const String requestReport = 'Request report';
  static const String reportReady = 'Report ready';
  static const String reportUrlSelectableHint =
      'Tap the box below to copy the link, or use Open to view it.';
  static const String reportLinkCopied = 'Link copied to clipboard';
  static const String openWith = 'Open with';
  static const String open = 'Open';
  static const String deletePoll = 'Delete Poll';
  static const String areYouSureYouWantToDeleteThisPoll =
      'Are you sure you want to delete this poll?';
  static const String youLeftSomeSectionsInBinding =
      'You left some sections in binding, continue?';
  static const String egyAkinFeed = 'EgyAkin Feed';
  static const String failedToShare = 'Failed to share';
  static const String saveImage = 'Save image';
  static const String imageSaved = 'Image saved';
  static const String failedToSaveImage = 'Failed to save image';
  static const String share = 'Share';
  static const String checkOutThisPostOnEgyAkin =
      'Check out this post on EgyAkin!';
  static const String openInApp = 'Open in app';
  static const String dontHaveTheAppYet = 'Don\'t have the app yet?';
  static const String sharePost = 'Share post';
  static const String shareVia = 'Share via';
  static const String copyLink = 'Copy link';
  static const String copied = 'Copied';
  static const String linkReady = 'Ready to paste';
  static const String tapToContinue = 'Tap to continue';
  static const String startTypingToSearchForPosts =
      'Start typing to search for posts';
  static const String createPost = 'Create Post';
  static const String editPost = 'Edit Post';
  static const String whatsOnYourMind = 'What\'s on your mind?';
  static const String poll = 'Poll';
  static const String allowMultipleChoices = 'Allow multiple choices';
  static const String allowAddOptions = 'Allow members to add options';
  static const String gallery = 'Gallery';
  static const String camera = 'Camera';
  static const String document = 'Document';
  static const String albums = 'Albums';
  static const String addACaption = 'Add a caption...';
  static const String photoAccessNeeded =
      'Photo access is needed to share images in chat.';
  static const String openSettings = 'Open Settings';
  static const String noPhotosYet = 'No photos yet';
  static const String hdQuality = 'HD';
  static const String selectedCount = '{count} selected';
  static const String createPoll = 'Create Poll';
  static const String askAQuestion = 'Ask a question (optional)';
  static const String options = 'Options';
  static const String pleaseEnterAnOption = 'Please enter an option';
  static const String optionMaxLength =
      'Option must be at most {count} characters';
  static const String addAnotherOption = 'Add another option';
  static const String settings = 'Settings';
  static const String option = 'Option';
  static const String failedToPickImages = 'Failed to pick images';
  static const String writeSomethingToPublish = 'Write something to publish.';
  static const String noPostDataAvailableForEditing =
      'No post data available for editing.';
  static const String youMustSelectAtLeastOneChoice =
      'You must select at least one choice.';
  static const String youMustAddOthersFieldIn =
      'You must add "Others" field in';
  static const String thisQuestionIsRequired = 'This question is required';
  static const String nameShouldContainOnlyEnglishLetters =
      'Name should contain only English letters';
  static const String nationalIDShouldHave14Digits =
      'National ID should have 14 digits';
  static const String ageShouldBeLessThan120 = 'Age should be less than 120';
  static const String phoneShouldHave11Digits = 'Phone should have 11 digits';
  static const String youShouldUpdateAnyDataToSubmit =
      'You should update any data to submit.';
  static const String file = 'File';
  static const String exceedsThe2MBLimit = 'exceeds the 2MB limit.';
  static const String totalSizeOfSelectedFilesExceeds10MB =
      'Total size of selected files exceeds 10MB.';
  static const String uploadingFiles = 'Uploading files...';
  static const String choosingFiles = 'Choosing files...';
  static const String thisOptionAlreadyExistsForThePoll =
      'This option already exists for the poll';
  static const String sOutcome = 's Outcome';
  static const String toAddOutcomeYouMustVerifyYourSyndicateCard =
      'To add outcome you must verify your syndicate card.';
  static const String patientComments = 'Patient comments';
  static const String requestConsultation = 'Request Consultation';
  static const String sections = 'Sections';
  static const String fromDoctor = 'From Doctor';
  static const String fromAi = 'From AI';
  static const String aiOpinions = 'AI Opinions';
  static const String requestAiOpinion = 'Request AI Opinion';
  static const String youHave = 'You have';
  static const String remainingTrial = 'remaining trial(s).';
  static const String clinicalInsightsFromPatientRecord =
      'Clinical insights generated from this patient record';
  static const String leftLabel = 'left';
  static const String requestAiInsight = 'Request AI insight';
  static const String noTrialsLeft = 'No trials left';
  static const String request = 'Request';
  static const String aiClinicalOpinion = 'AI Clinical Opinion';
  static const String addRecommendation = 'Add Recommendation';
  static const String addANewRecommendationNote =
      'Add a new recommendation note';
  static const String recommendation = 'Recommendation';
  static const String pleaseEnterRecommendation = 'Please enter recommendation';
  static const String addNewDose = 'Add New Dose';
  static const String pleaseEnterDose = 'Please enter dose';
  static const String route = 'Route';
  static const String pleaseEnterRoute = 'Please enter route';
  static const String frequency = 'Frequency';
  static const String pleaseEnterFrequency = 'Please enter frequency';
  static const String duration = 'Duration';
  static const String pleaseEnterDuration = 'Please enter duration';
  static const String addMedicine = 'Add Medicine';
  static const String medicine = 'Medicine';
  static const String areYouSureYouWantToDeleteThis =
      'Are you sure you want to delete this';
  static const String thisActionCannotBeUndone = 'This action cannot be undone';
  static const String editMedication = 'Edit Medication';
  static const String editRecommendation = 'Edit Recommendation';
  static const String editRecommendationNote = 'Edit Recommendation Note';
  static const String unknown = 'Unknown';
  static const String updateMedication = 'Update Medication';
  static const String updateRecommendation = 'Update Recommendation';
  static const String updateRecommendationNote = 'Update Recommendation Note';
  static const String noChanges = 'No Changes';
  static const String createNewMedicine = 'Create New Medicine';
  static const String addANewMedicine = 'Add a new medicine';
  static const String medicineName = 'Medicine Name';
  static const String pleaseEnterMedicineName = 'Please enter medicine name';
  static const String description = 'Description';
  static const String creatingMedicine = 'Creating Medicine...';
  static const String pleaseWaitWhileWeSaveYourMedicine =
      'Please wait while we save your medicine';
  static const String createMedicine = 'Create Medicine';
  static const String searching = 'Searching...';
  static const String typeAtLeastOneCharacterToSearch =
      'Start typing: the results show here';
  static const String noMedicationsFound = 'No medications found';
  static const String createNewDose = 'Create New Dose';
  static const String loadingMore = 'Loading more...';
  static const String loadMore = 'Load More';
  static const String searchWithMedication = 'Search with medication...';
  static const String pleaseEnterAMedicationName =
      'Please enter a medication name';
  static const String noDataAvailable = 'No data available';
  static const String noMedicationsAvailable = 'No medications available';
  static const String deleting = 'Deleting...';
  static const String thePatient = 'The Patient';
  static const String consultations = 'Consultations';
  static const String writeConsultation = 'Write consultation';
  static const String youMustVerifyYourEmailAddressToEnjoyAllFeatures =
      'Verify it to add patients, comment and join consultations.';
  static const String toAddPatientsYouMustVerifyYourSyndicateCard =
      'To add patients, you must verify your syndicate card';
  static const String theSyndicateCardIsBeingProcessedForVerification =
      'The Syndicate card is being processed for verification.';
  static const String filter = 'Filter';
  static const String sort = 'Sort';
  static const String direction = 'Direction';
  static const String ascending = 'Ascending';
  static const String descending = 'Descending';
  static const String applySort = 'Apply';
  static const String chooseSortOption = 'Choose how to order patients';
  static const String sortingPatients = 'Sorting patients…';
  static const String sortingPatientsHint = 'Reordering your list';
  static const String sortByLastUpdated = 'Last Updated';
  static const String sortByRegistrationDate = 'Registration Date';
  static const String sortByPatientName = 'Patient Name';
  static const String sortByHospital = 'Hospital';
  static const String sortByAge = 'Age';
  static const String sortByDoctorName = 'Doctor Name';
  static const String sortByDateMarked = 'Date Marked';
  static const String addDoctorsToConsultation = 'Add doctors to consultation';
  static const String updateGroup = 'Update Group';
  static const String create = 'Create';
  static const String update = 'Update';
  static const String privacy = 'Privacy';
  static const String public = 'Public';
  static const String private = 'Private';
  static const String title = 'Title';
  static const String addDoctor = 'Add Doctor';
  static const String completed = 'Completed';
  static const String pending = 'Pending';
  static const String attentionFilesWillUploadDirectlyTotalsShouldBeMaximum5MB =
      'Attention: Files will upload directly.\nTotals should be maximum 5MB.\nSingle file size maximum 2MB.';
  static const String joinOurGroups = 'JOIN OUR GROUPS';
  static const String verificationCode = 'Verification code';
  static const String enterThe4DigitCode = 'Enter the 4-digit code';
  static const String sendingVerificationCode = 'Sending verification code…';
  static const String weHaveSentTheCodeVerificationTo =
      'We have sent the code verification to';
  static const String changeYourEmail = 'Change your email?';
  static const String resendCodeAfter = 'Resend code after';
  static const String iHaveReadAndAgreeToThe = 'I have read and agree to the';
  static const String passwordUpdatedSuccessfully =
      'Password updated successfully.';
  static const String analytics = 'Analytics';
  static const String doctors = 'Doctors';
  static const String invitedDoctors = 'Invited Doctors';
  static const String thisContentIsNoLongerAvailable =
      'This content is no longer available.';
  static const String loading = 'Loading';
  static const String addPost = 'Add Post';
  static const String addGroup = 'Add Group';
  static const String addANewOption = 'Add a new option';
  static const String pleaseEnterYourPassword = 'Please enter your password';
  static const String pleaseEnterAVlidPassword =
      'Please enter a valid password';
  static const String provideAValidNamePlease = 'Provide a valid name, please';
  static const String arabicCharactersOnly = 'Arabic characters only';
  static const String unsupportedFileType = 'Unsupported file type';
  static const String noPostsFoundFor = 'No posts found for';
  static const String searchInCommunity = 'Search in community';
  static const String emailVerifiedSuccessfully =
      'Email verified successfully!';
  static const String of = 'of';
  static const String youAreBlocked = 'You are blocked!';
  static const String pleaseContactSupportIfYouThinkThisIsAMistake =
      'Please contact support if you think this is a mistake.';
  static const String couldNotOpenEmailClient = 'Could not open email client';
  static const String supportEmailCopied =
      'No email app available. Support email copied to clipboard.';
  static const String chooseDegree = 'Choose Degree';
  static const String passwordNotMatch = 'Password not match';
  static const String provideThisFieldPlease = 'Provide this field, please';
  static const String confirmYourPasswordPlease =
      'Confirm your password, please';
  static const String enterAVaildNumber = 'Enter a valid number';
  static const String youMustAgreeToThePrivacyPolicy =
      'You must agree to the Privacy Policy.';
  static const String sorryCanTDoThatYouAreAdmin =
      'Sorry can\'t do that! You are admin.';
  static const String voters = 'Voters';

  // Update Dialog strings
  static const String whatsNew = 'What\'s New';
  static const String updateDialogContent = 'update_dialog_content';
  static const String newRelease = 'New release';
  static const String appFullyRedesignedTitle = 'app_fully_redesigned_title';
  static const String appFullyRedesignedSubtitle =
      'app_fully_redesigned_subtitle';
  static const String gotItExploreTheApp = 'got_it_explore_the_app';
  static const String updateFeatureChatTitle = 'update_feature_chat_title';
  static const String updateFeatureChatBody = 'update_feature_chat_body';
  static const String updateFeatureCaseGroupChatTitle =
      'update_feature_case_group_chat_title';
  static const String updateFeatureCaseGroupChatBody =
      'update_feature_case_group_chat_body';
  static const String updateFeatureSocialGroupChatTitle =
      'update_feature_social_group_chat_title';
  static const String updateFeatureSocialGroupChatBody =
      'update_feature_social_group_chat_body';
  static const String updateFeatureNotificationsTitle =
      'update_feature_notifications_title';
  static const String updateFeatureNotificationsBody =
      'update_feature_notifications_body';
  static const String updateFeatureSharePostsTitle =
      'update_feature_share_posts_title';
  static const String updateFeatureSharePostsBody =
      'update_feature_share_posts_body';
  static const String updateFeatureDesignTitle = 'update_feature_design_title';
  static const String updateFeatureDesignBody = 'update_feature_design_body';
  static const String updateFeatureBugFixesTitle =
      'update_feature_bug_fixes_title';
  static const String updateFeatureBugFixesBody =
      'update_feature_bug_fixes_body';
  static const String clearUpdateMessageToShowItAgain =
      'Clear Update Message to show it again';
  static const String adminOnlyClearUpdateMessageFlag =
      'Admin Only - Clear Update Message Flag';
  static const String updateMessageFlagClearedSuccessfully =
      'Update message flag cleared successfully!';
  static const String failedToClearUpdateMessageFlag =
      'Failed to clear update message flag';
  static const String verified = 'Verified';

  // Social Login strings
  static const String or = 'or';
  static const String continueWithGoogle = 'Continue with Google';
  static const String continueWithApple = 'Continue with Apple';
  static const String onlineNow = 'Online now';
  static const String offline = 'Offline';
  static const String today = 'Today';
  static const String reply = 'Reply';
  static const String oneReplyCount = '1 reply';
  static const String repliesCountLabel = '{count} replies';
  static const String forward = 'Forward';
  static const String forwarded = 'Forwarded';
  static const String copy = 'Copy';
  static const String star = 'Star';
  static const String moreOptions = 'More...';
  static const String messageCopied = 'Message copied';
  static const String reactions = 'Reactions';
  static const String oneReaction = '1 reaction';
  static const String reactionsCount = '{count} reactions';
  static const String reactedWith = 'Reacted with {emoji}';
  static const String unknownUser = 'Unknown user';
  static const String comingSoon = 'Coming Soon';
  static const String socialLoginComingSoon =
      'Social login features are coming soon!';

  static const String from = 'from';
  static const String selectDate = 'Select Date';
  static const String to = 'to';
  static const String youDontHavePermissionToDeletePatients =
      'You don\'t have permission to delete patients.';
  static const String youDontHavePermissionToUnmarkPatients =
      'You don\'t have permission to unmark patients.';
  static const String youDontHavePermissionToMarkPatients =
      'You don\'t have permission to mark patients.';
  static const String youDontHavePermissionToViewPatientComments =
      'You don\'t have permission to view patient comments.';
  static const String youDontHavePermissionToDeletePatientComments =
      'You don\'t have permission to delete patient comments.';
  static const String youDontHavePermissionToFinalSubmitPatients =
      'You don\'t have permission to final submit patients.';
  static const String youDontHavePermissionToSearchDoses =
      'You don\'t have permission to search doses.';
  static const String youDontHavePermissionToUploadPatientFiles =
      'You don\'t have permission to upload patient files.';
  static const String youDontHavePermissionToViewDoctorProfiles =
      'You don\'t have permission to view doctor profiles.';
  static const String youDontHavePermissionToVoteInPolls =
      'You don\'t have permission to vote in polls.';
  static const String youDontHavePermissionToAddPollOptions =
      'You don\'t have permission to add poll options.';
  static const String youDontHavePermissionToViewPollVoters =
      'You don\'t have permission to view poll voters.';
  static const String youDontHavePermissionToViewFeedComments =
      'You don\'t have permission to view feed comments.';
  static const String youDontHavePermissionToDeleteFeedComments =
      'You don\'t have permission to delete feed comments.';
  static const String youDontHavePermissionToLikeFeedComments =
      'You don\'t have permission to like feed comments.';
  static const String youDontHavePermissionToReplyOnFeeds =
      'You don\'t have permission to reply on feeds.';
  static const String failedToStartAppleSignInPleaseTryAgain =
      'Failed to start Apple Sign-In. Please try again.';
  static const String member = 'Community only';
  static const String researchMember = 'I follow patients';
  static const String yourOtherAnswer = 'Your other answer';
  static const String oldAnswer = 'Old Answer';
  static const String youDontHavePermissionToJoinGroups =
      'You don\'t have permission to join groups.';
  static const String youDontHavePermissionToCreateRecommendations =
      'You don\'t have permission to create recommendations.';
  static const String showCurrentUserPermissions =
      'Show current user permissions';
  static const String currentUserPermissions = 'Current user permissions';
  static const String searchPermissions = 'Search permissions…';
  static const String permissionsTotal = 'permissions';
  static const String noPermissionsMatchSearch =
      'No permissions match your search';
  static const String addReading = 'Add Reading';
  static const String editReading = 'Edit Reading';
  static const String addReadingTitle = 'Add Reading';
  static const String noReadingsAddedYet =
      'No readings added yet. Tap Add Reading to start.';
  static const String readingSaved = 'Reading saved';
  static const String readingUpdated = 'Reading updated';
  static const String undo = 'Undo';
  static const String fieldDate = 'DATE';
  static const String fieldTimeOptional = 'TIME - optional';
  static const String fieldValue = 'VALUE';
  static const String yesterday = 'Yesterday';
  static const String twoDaysAgo = '2 days ago';
  static const String now = 'Now';
  static const String oneHourAgo = '1h ago';
  static const String twoHoursAgo = '2h ago';
  static const String pleaseFillRequiredFieldsBeforeSaving =
      'Please fill in the required fields before saving';

  // Home / dashboard / shared UI
  static const String goodMorning = 'Good morning';
  static const String goodAfternoon = 'Good afternoon';
  static const String goodEvening = 'Good evening';
  static const String searchPatientsByNameOrId =
      'Search patients by name, case number or ID';
  static const String searchPatientsDoctorsAndDoses =
      'Search patients, doctors and doses';
  static const String searchDoctorsAndDoses = 'Search doctors and doses';
  static const String tools = 'Tools';
  static const String gfrCalc = 'GFR Calc';
  static const String consults = 'Consults';
  static const String marked = 'Marked';
  static const String updatedJustNow = 'Updated just now';
  static const String pendingConsultations = 'Pending consultations';
  static const String openChat = 'Open chat';
  static const String caseChat = 'Case chat';
  static const String caseChatSubtitle =
      'Discuss this patient with the care team';
  static const String seeAllLower = 'See all';
  static const String noPatientsYet = 'No patients yet';
  static const String addYourFirstPatient = 'Add your first patient';
  static const String addFirstPatientSubtitle =
      'Create your first patient to start tracking cases, outcomes, and consultations.';
  static const String addOutcomes = 'Add outcomes';
  static const String viewAll = 'View all';
  static const String pendingUpper = 'PENDING';
  static const String plusOutcome = '+ Outcome';
  static const String resumeDrafts = 'Resume drafts';
  static const String inProgress = 'in progress';
  static const String ofSections = 'of';
  static const String sectionsLabel = 'sections';
  static const String nextPrefix = 'Next:';
  static const String resumeThisCase = 'Resume this case';
  static const String lastSavedJustNow = 'Last saved just now';
  static const String thisWeek = 'This week';
  static const String outcomes = 'Outcomes';
  static const String newPatients = 'New patients';
  static const String networkInsights = 'Network insights';
  static const String researchUpper = 'RESEARCH';
  static const String deIdentified = 'de-identified';
  static const String hospitals = 'hospitals';
  static const String akiIncidence = 'AKI incidence';
  static const String thisQuarter = '% this quarter';
  static const String mostCommonCause = 'Most common cause';
  static const String percentOfCases = '% of cases';
  static const String avgEgfrAtAdmission = 'Avg eGFR at admission';
  static const String vsPriorPeriod = 'vs prior period';
  static const String doctorsActivation = 'Doctors activation';
  static const String reviewSyndicateCard = 'Review card';
  static const String pendingSyndicateApprovals =
      'Doctors awaiting syndicate verification';
  static const String done = 'Done';
  static const String noMatchingPatients = 'No matching patients';
  static const String noPatientsMatchThisFilter =
      'No patients match this filter';
  static const String pendingOutcomesLabel = 'Pending outcomes';
  static const String filteredLabel = 'Filtered';
  static const String clear = 'Clear';
  static const String download = 'Download';
  static const String searchPatients = 'Search patients';
  static const String cannotOpenUrl = 'Could not open the file';
  // Desktop home
  static const String needsYourAttention = 'Needs your attention';
  static const String nothingNeedsYourAttention = 'Nothing needs your attention';
  static const String draftsLabel = 'Drafts';
  static const String submittedLabel = 'Submitted';
  static const String draftLabel = 'Draft';
  static const String resumeLabel = 'Resume';
  static const String addOutcomeLabel = 'Add outcome';
  static const String egfrLabel = 'eGFR';
  static const String statusLabel = 'Status';
  static const String updatedLabel = 'Updated';
  static const String consultationsWaiting = 'Consultations waiting';
  static const String seeAllPatients = 'See all patients';
  static const String commentLabel = 'Comment';
  static const String pointsLabel = 'points';
  static const String noPatientsToShow = 'No patients to show';

  // Desktop patient page
  static const String kidneyFunction = 'Kidney function';
  static const String egfrUnit = 'eGFR mL/min';
  static const String currentLabel = 'Current';
  static const String basalLabel = 'Basal';
  static const String dischargeLabel = 'Discharge';
  static const String markPatient = 'Mark patient';
  static const String unmarkPatient = 'Unmark patient';
  static const String moreActions = 'More actions';
  static const String sectionLabel = 'Section';
  static const String fillByVoice = 'Fill by voice';
  static const String fillFromImage = 'Fill from an image';

  // Desktop patients list
  static const String doctorLabel = 'Doctor';
  static const String actionsLabel = 'Actions';
  static const String exportFiltered = 'Export filtered';
  static const String filteredBy = 'Filtered by';
  static const String showingOfTotal = 'Showing {shown} of {total}';
  static const String patientsYouAdded = 'Patients you added';
  static const String allPatientsInNetwork = 'All patients in the network';
  static const String patientsYouMarked = 'Patients you marked to follow';
  static const String sectionsDoneOfTotal = '{done} of {total}';
  static const String finalSubmitFilter = 'Final submit';
  static const String outcomeFilter = 'Outcome added';

  // Desktop add patient
  static const String patientHistoryFirst =
      'Patient history first. The other sections open once the patient is created.';
  static const String patientHistoryStep = 'Patient History';
  static const String fillingNow = 'Filling now';
  static const String otherSectionsAfterCreating =
      'The other sections open after the patient is created.';
  static const String requiredFields = 'Required fields';
  static const String filledLabel = 'filled';
  static const String missingLabel = 'Missing';
  static const String createPatientAndContinue = 'Create patient and continue';

  // Desktop community
  static const String browse = 'Browse';
  static const String errorOpeningFile = 'Error opening file';
  static const String markedPatients = 'Marked Patients';

  // Inbox
  static const String newMessage = 'New message';
  static const String startChatWithMember = 'Chat with member';
  static const String startChatWithMemberSubtitle =
      'Start a direct conversation';
  static const String chat = 'Chat';
  static const String startGroupChat = 'Group chat';
  static const String startGroupChatSubtitle = 'Chat with multiple people';
  static const String searchMemberToChat = 'Search by doctor name or email';
  static const String typeAtLeastTwoCharactersToSearch =
      'Type at least 2 characters to search';
  static const String chatNotReady =
      'Chat is not ready yet. Please wait a moment.';
  static const String chatMessageTooLong =
      'This message is too long. A message holds up to 5,000 letters.';
  static const String chatTooManyFiles =
      'A message holds up to 10 pictures or files. Remove some and send the rest in another message.';
  static const String chatNotSent = 'Not sent';
  static const String draft = 'Draft';
  static const String chatWriteAgain = 'Write it again';
  static const String chatFilesNotKept =
      'The pictures or files of this message were not kept on this device. Choose them again.';
  static const String chatRemoveUnsentTitle = 'Remove this message?';
  static const String chatRemoveUnsentWords =
      'It was not sent. Its words go back to where you write; its pictures and files do not.';
  static const String chatRemoveUnsentFiles =
      'It was not sent, and its pictures and files are not kept.';
  static const String chatKeepPageOpen =
      'Keep this page open until it is sent. Pictures and files are lost if it is closed or refreshed.';
  static const String deleteMessageQuestion = 'Delete this message?';
  static const String deleteMessagesQuestion = 'Delete {count} messages?';
  static const String deleteMessageForMeOnly =
      'This message will be deleted for you only. Other people in the chat will still see it.';
  static const String deleteMessagesForMeOnly =
      'These messages will be deleted for you only. Other people in the chat will still see them.';
  static const String deleteMessageForEveryone =
      'This message will be deleted for everyone in the chat.';
  static const String deleteMessagesForEveryone =
      'These messages will be deleted for everyone in the chat.';
  static const String deleteMessageFailed =
      'Could not delete message. Please try again.';
  static const String chatFileTooLarge =
      '{name} is larger than {size} MB and can\'t be sent.';
  static const String chatFileTypeNotAllowed =
      '{name} can\'t be sent. Allowed files: PDF, Word, Excel, TXT and CSV.';
  static const String deleteMessage = 'Delete message';
  static const String deleteMessages = 'Delete messages';
  static const String selectMessages = 'Select messages';
  static const String select = 'Select';
  static const String editingMessage = 'Editing message';
  static const String edited = 'Edited';
  static const String editMessageFailed =
      'Could not edit message. Please try again.';
  static const String youDeletedThisMessage = 'You deleted this message.';
  static const String thisMessageWasDeleted = 'This message was deleted.';
  static const String deletedForMe = 'Deleted for me';
  static const String chatInfo = 'Chat info';
  static const String groupChat = 'Group chat';
  static const String muteNotifications = 'Mute notifications';
  static const String muteNotificationsSubtitle =
      'Silence message sounds for this chat on this device';
  static const String archive = 'Archive';
  static const String more = 'More';
  static const String chatArchived = 'Chat archived';
  static const String archiveFailed = 'Could not archive chat';
  static const String archivedChats = 'Archived';
  static const String archivedChatsHint = 'Hidden from your inbox';
  static const String unarchive = 'Unarchive';
  static const String unarchiveFailed = 'Could not unarchive chat';
  static const String noArchivedChats = 'No archived chats';
  static const String noArchivedChatsSubtitle =
      'Chats you archive will show up here';
  static const String deleteChat = 'Delete';
  static const String deleteChatFull = 'Delete chat';
  static const String deleteChatQuestion = 'Delete this chat from your inbox?';
  static const String chatDeleted = 'Chat deleted';
  static const String deleteChatFailed = 'Could not delete chat';
  static const String markAsUnread = 'Unread';
  static const String markAsRead = 'Read';
  static const String markedUnread = 'Marked as unread';
  static const String markedRead = 'Marked as read';
  static const String markUnreadFailed = 'Could not mark as unread';
  static const String pinChat = 'Pin';
  static const String unpinChat = 'Unpin';
  static const String chatPinned = 'Chat pinned';
  static const String chatUnpinned = 'Chat unpinned';
  static const String pinFailed = 'Could not update pin';
  static const String mute = 'Mute';
  static const String unmute = 'Unmute';
  static const String chatMuted = 'Chat muted';
  static const String chatUnmuted = 'Chat unmuted';
  static const String muteFailed = 'Could not update mute';
  static const String contactInfo = 'Contact info';
  static const String block = 'Block';
  static const String unblock = 'Unblock';
  static const String blockFailed = 'Could not block user';
  static const String unblockFailed = 'Could not unblock user';
  static const String userBlocked = 'User blocked';
  static const String userUnblocked = 'User unblocked';
  static const String blockedUsers = 'Blocked users';
  static const String noBlockedUsers = 'No blocked users';
  static const String noBlockedUsersHint =
      'Doctors you block will appear here.';
  static const String cantMessageThisUser = "You can't message this user";
  static const String memberHasBeenBlocked = 'This member has been blocked';
  static const String blockUserDescription =
      'You won’t be able to message each other in this private chat.';
  static const String blockUserHint =
      'You can view and unblock them anytime from Profile → More → Privacy & security → Blocked users.';
  static const String searchInChat = 'Search in chat';
  static const String mediaGallery = 'Media';
  static const String documents = 'Documents';
  static const String voices = 'Voices';
  static const String noDocumentsYet = 'No documents yet';
  static const String noVoicesYet = 'No voices yet';
  static const String searchingMessages = 'Searching…';
  static const String searchForMessages = 'Search for messages';
  static const String findMessagesInThisChat =
      'Find text shared in this conversation';
  static const String searchByType = 'Search by type';
  static const String results = 'results';
  static const String photos = 'Photos';
  static const String videos = 'Videos';
  static const String links = 'Links';
  static const String audio = 'Audio';
  static const String forwardTo = 'Forward to';
  static const String messageForwarded = 'Message forwarded';
  static const String messagesForwarded = 'Messages forwarded';
  static const String cannotForwardMedia =
      'This media can’t be forwarded from here. Try copying text or re-sending the file.';
  static const String typeToSearchMessages = 'Type to search messages';
  static const String noMediaYet = 'No media yet';
  static const String imagePlaceholder = '[Image]';
  static const String voicePlaceholder = '[Voice]';
  static const String filePlaceholder = '[File]';
  static const String groupNameRequired = 'Enter a group name';
  static const String groupNameHint = 'Group name';
  static const String editGroupName = 'Edit group name';
  static const String renameGroupSubtitle =
      'Choose a clear name so everyone recognizes this group.';
  static const String changeGroupPhoto = 'Change group photo';
  static const String updateGroupPhoto = 'Update group photo';
  static const String useThisPhotoAsGroupPicture =
      'Use this photo as the group picture?';
  static const String groupUpdated = 'Group updated';
  static const String groupUpdateFailed = 'Could not update group';
  static const String updatingGroup = 'Updating group…';
  static const String youChangedGroupNameTo =
      'You changed the group name to {name}';
  static const String youRemovedFromGroup = 'You removed {name}';
  static const String youAddedToGroup = 'You added {name}';
  static const String selectAtLeastOneMember = 'Select at least one member';
  static const String addMembers = 'Add members';
  static const String membersAdded = 'Members added';
  static const String couldNotAddMembers = 'Could not add members';
  static const String alreadyInGroup = 'Already in this group';
  static const String noMembersAvailableToAdd = 'No members available to add';
  static const String createGroup = 'Create group';
  static const String isTyping = 'is typing…';
  static const String typing = 'typing…';
  static const String isRecording = 'is recording…';
  static const String recording = 'recording…';
  static const String isSendingImage = 'is sending an image…';
  static const String isSendingImages = 'is sending images…';
  static const String sendingImage = 'sending an image…';
  static const String sendingImages = 'sending images…';
  static const String isSendingFile = 'is sending a file…';
  static const String isSendingFiles = 'is sending files…';
  static const String sendingFile = 'sending a file…';
  static const String sendingFiles = 'sending files…';
  static const String slideToCancel = 'Slide to cancel';
  static const String releaseToCancel = 'Release to cancel';
  static const String microphonePermissionRequired =
      'Microphone permission is required';
  static const String holdToRecord = 'Hold to record';
  static const String recordingTooShort = 'Recording is too short';
  static const String tapToSend = 'Tap to send';
  static const String photo = 'Photo';
  static const String voiceMessage = 'Voice message';
  static const String originalMessageNotAvailable =
      'Original message is not available';
  static const String goToMessage = 'Go to message';
  static const String all = 'All';
  static const String individual = 'Individual';
  static const String socialGroup = 'Social Groups';
  static const String noMessages = 'No messages';
  static const String noMessagesYet = 'No messages yet';
  static const String selectAChat = 'Select a chat';
  static const String selectAChatSubtitle =
      'Choose a conversation from the list to start messaging.';
  static const String sendFirstMessage =
      'Send the first message to start the conversation.';
  static const String sendFirstMessageInGroup =
      'Send the first message in this group.';
  static const String priorityUpper = 'PRIORITY';
  static const String earlierUpper = 'EARLIER';
  static const String searchMessages = 'Search messages...';
  static const String searchChatsAndMessages = 'Search chats & messages';
  static const String searchChatsAndMessagesTitle = 'Search everything';
  static const String searchChatsAndMessagesHint =
      'Find chats by name or messages across all conversations.';
  static const String chatsSection = 'Chats';
  static const String messagesSection = 'Messages';
  static const String tryDifferentKeywords = 'Try different keywords';
  static const String messageInfo = 'Info';
  static const String seenBy = 'Seen by';
  static const String deliveredTo = 'Delivered to';
  static const String remainingMembers = 'Remaining';
  static const String seenByCount = '{count} seen';
  static const String seenByCountOfMembers =
      '{count} seen · {remaining} remaining';
  static const String noOneHasSeenYet = 'No one has seen this yet';
  static const String seenByWillAppearHere =
      'Read receipts will appear here when members open the chat.';
  static const String messageInfoEmpty =
      'Delivery details will appear here when members receive the message.';
  static const String chatTypePrivate = 'Private';
  static const String chatTypeGroup = 'Group';
  static const String chatTypeSocialGroup = 'Social';
  static const String chatTypeCaseGroup = 'Case';
  static const String sentByInChat = 'in {chat}';
  static const String urgentUpper = 'URGENT';

  // Community
  static const String searchPostsPeopleHashtags =
      'Search posts, people, hashtags...';
  static const String shareUpdateWithCommunity =
      'Share an update with the community...';
  static const String post = 'Post';
  static const String noPostsYet = 'No posts yet';
  static const String pullDownToRefreshFeed = 'Pull down to refresh the feed';
  static const String yourGroups = 'Your groups';
  static const String discoverGroups = 'Discover groups';
  static const String joinGroupToSeeHere = 'Join a group to see it here';
  static const String noGroupsToDiscoverYet = 'No groups to discover yet';
  static const String topTrend = 'TOP TREND';
  static const String postsCount = 'posts';
  static const String noTrendsYet = 'No trends yet';
  static const String noTrendsYetSubtitle =
      'When the community starts talking, hot topics and hashtags will show up here.';
  static const String pullDownToRefreshTrends = 'Pull down to refresh';
  static const String couldNotLoadTrends = 'Couldn’t load trends';
  static const String couldNotLoadTrendsSubtitle =
      'Check your connection, then pull down to try again.';
  static const String figure = 'Figure';

  // Notifications
  static const String todayUpper = 'TODAY';
  static const String recentUpper = 'RECENT';
  static const String inboxUpper = 'INBOX';
  static const String stayOnTopOfActivity =
      'Stay on top of patients, community, and consults.';
  static const String youreAllCaughtUp = "You're all caught up";
  static const String newActivityWillShowHere =
      'New activity from patients and community will show up here.';
  static const String stayOnTopOfCommunity =
      'Stay on top of the community and your chats.';
  static const String newCommunityActivityWillShowHere =
      'New activity from the community will show up here.';
  static const String congratulations = 'Congratulations!';
  static const String youHaveEarnedNewAchievement =
      'You have earned a new achievement!';
  static const String keepUpTheGreatWork = 'Keep up the great work!';
  static const String hasEarnedNewAchievement = 'has earned a new achievement!';
  static const String unread = 'unread';
  static const String unreadOverflow = '99+ unread';

  // Consultation
  static const String reviewConsultationsSubtitle =
      'Review sent and received clinical consultations.';
  static const String noConsultationsYet = 'No consultations yet';
  static const String receivedConsultationsWillAppearHere =
      'Received consultations will appear here.';
  static const String sentConsultationsWillAppearHere =
      'Your sent consultations will appear here.';

  // Auth
  static const String accessYourClinicalWorkspace =
      'Access your clinical workspace';
  static const String welcomeBack = 'Welcome back';
  static const String signInToContinueCollaborating =
      'Sign in to continue collaborating on patient care';
  static const String createYourAccount = 'Create your account';
  static const String joinClinicalCollaborationNetwork =
      'Join the clinical collaboration network';
  static const String createAccountToCollaborate =
      'Create an account to collaborate on patient care';
  static const String failedToStartGoogleSignIn =
      'Failed to start Google Sign-In. Please try again.';

  // Missing ar keys
  static const String toAddPatientsVerifySyndicateCard =
      'To add patients, you must verify your syndicate card';

  // Patient flows / posts / groups
  static const String newPatientTitle = 'New patient';
  static const String enterBasicDataToCreatePatient =
      'Enter the basic data to create the patient.';
  static const String preparingPatientForm = 'Preparing patient form…';
  static const String encryptedVisibleOnlyToAssignedDoctors =
      'Encrypted and visible only to assigned doctors.';
  static const String createPatient = 'Create patient';
  static const String continueToComplaintSection =
      'Continue to complaint section';
  static const String consultationUpper = 'CONSULTATION';
  static const String needsAttention = 'Needs attention';
  static const String patientSections = 'Patient sections';
  static const String gfrEquations = 'GFR EQUATIONS';
  static const String bmiUpper = 'BMI';
  static const String gfrEquationsAndBmi = 'GFR EQUATIONS · BMI';
  static const String ckdEpiShort = 'CKD-EPI';
  static const String sobhEquation = 'SOBH EQUATION';
  static const String mdrdShort = 'MDRD';
  static const String currentGfr = 'Current GFR';
  static const String basalCrGfr = 'Basal Cr GFR';
  static const String dischargeGfr = 'Discharge GFR';
  static const String saved = 'Saved';
  static const String pendingLower = 'pending';
  static const String doneLower = 'done';
  static const String completeLower = 'complete';
  static const String sectionsIncompleteCount = '{count} sections incomplete';
  static const String completeTheseBeforeFinalSubmission =
      'Complete these before final submission:';
  static const String sectionsIncompleteBarrier = 'Sections incomplete';
  static const String deletePatientBarrier = 'Delete patient';
  static const String askADoctor = 'Ask a doctor';
  static const String sendCaseToColleague = 'Send this case to a colleague';
  static const String askAi = 'Ask AI';
  static const String instantAiSecondOpinion = 'Instant AI second opinion';
  static const String generatePatientPdfReport = 'Generate patient PDF report';
  static const String submitCompletedRecord = 'Submit the completed record';
  static const String deletePatientQuestion = 'Delete patient?';
  static const String deletePatientDescription =
      "This permanently removes the patient and all recorded sections. This action can't be undone.";
  static const String keepEditing = 'Keep editing';
  static const String submitAnyway = 'Submit anyway';
  static const String addMoreFiles = 'Add more files';
  static const String tapToUploadFiles = 'Tap to upload files';
  static const String max5MbTotal = 'Max 5MB total';
  static const String saveSectionAnswers = 'Save section answers';
  static const String removeAll = 'Remove all';
  static const String saveOutcomeAnswers = 'Save outcome answers';
  static const String editDraftUpper = 'EDIT DRAFT';
  static const String newPostUpper = 'NEW POST';
  static const String compose = 'Compose';
  static const String faster = 'Faster';
  static const String fullQuality = 'Full quality';
  static const String editPollUpper = 'EDIT POLL';
  static const String newPollUpper = 'NEW POLL';
  static const String buildAQuickBallot = 'Build a quick ballot';
  static const String refineYourBallot = 'Refine your ballot';
  static const String newPost = 'New post';
  static const String postsAreLocked = 'Posts are locked';
  static const String members = 'Members';
  static const String access = 'Access';
  static const String about = 'About';
  static const String privateGroup = 'Private group';
  static const String publicGroup = 'Public group';
  static const String verifiedClinician = 'Verified clinician';
  static const String noAchievementsYet = 'No achievements yet';
  static const String findDoctors = 'Find doctors';
  static const String selectDoctors = 'Select doctors';
  static const String add = 'Add';
  static const String noInvitedDoctorsYet = 'No invited doctors yet';
  static const String searchByDoctorNameOrEmail =
      'Search by doctor name or email';
  static const String chooseAtLeastOneDoctor = 'Choose at least one doctor';
  static const String doctorsAlreadyInvitedToThisConsultation =
      'Doctors already invited to this consultation';
  static const String searchAndAddDoctorsToThisConsultation =
      'Search and add doctors to this consultation';
  static const String selectDoctorsToConsultOnThisPatient =
      'Select doctors to consult on this patient';
  static const String selectDoctorsToInviteIntoThisGroup =
      'Select doctors to invite into this group';
  static const String readyToAdd = 'Ready to add';
  static const String readyToApply = 'Ready to apply';
  static const String readyToInvite = 'Ready to invite';
  static const String sendingConsultation = 'Sending consultation…';
  static const String sendingInvitations = 'Sending invitations…';
  static const String sendingEllipsis = 'Sending…';
  static const String selected = 'Selected';
  static const String selectedLower = 'selected';
  static const String doctorUnit = 'doctor';
  static const String doctorsUnit = 'doctors';
  static const String doctorPrefix = 'Dr.';
  static const String alreadyInConsultation = 'Already in consultation';
  static const String you = 'You';
  static const String addShortClinicalNoteOptional =
      'Add a short clinical note (optional)';
  static const String noMarkedPatients = 'No marked patients';
  static const String patientsYouAddWillShowUpHere =
      'Patients you add will show up here.';
  static const String noPatientsFound = 'No patients found';
  static const String bodyMassIndex = 'Body mass index';
  static const String preparingPhotos = 'Preparing photos';
  static const String publishingEllipsis = 'Publishing…';
  static const String savingEllipsis = 'Saving…';
  static const String shareFirstClinicalUpdateWithGroup =
      'Share the first clinical update with this group.';
  static const String joinGroupToReadMemberPosts =
      'Join the group to read member posts.';
  static const String tapNewPostAbove = 'Tap New post above';
  static const String requestAccessToContinue = 'Request access to continue';
  static const String clinicalCommunity = 'CLINICAL COMMUNITY';
  static const String noDescriptionYet = 'No description yet.';

  static const String anyoneCanFindAndJoin = 'Anyone can find and join';
  static const String membersJoinByInvite = 'Members join by invite';
  static const String creatingEllipsis = 'Creating…';
  static const String updatingEllipsis = 'Updating…';
  static const String creatingYourGroup = 'Creating your group';
  static const String updatingYourGroup = 'Updating your group';
  static const String uploadingImagesAndSavingDetails =
      'Uploading images and saving details.\nThis may take a moment.';
  static const String noInvitations = 'No invitations';
  static const String whenSomeoneInvitesYouToGroup =
      'When someone invites you to a group, it will appear here.';
  static const String pullToRefresh = 'Pull to refresh';
  static const String noGroupsYet = 'No groups yet';
  static const String createOrJoinGroupToCollaborate =
      'Create or join a group to start collaborating.';
  static const String tapPlusToCreateGroup = 'Tap + to create a group';
  static const String noGroupsFound = 'No groups found';
  static const String whenNewGroupsCreatedShowHere =
      'When new groups are created, they will show up here.';
  static const String communityPostsWillShowHere =
      'Community posts will show up here when colleagues share updates.';
  static const String searchPostsAcrossCommunity =
      'Search posts across the community by keywords.';
  static const String tryTopicDoctorNameOrKeyword =
      'Try a topic, doctor name, or keyword';
  static const String checkSpellingOrFewerWords =
      'Check spelling or try fewer words';
  static const String noLikesYet = 'No likes yet';
  static const String beTheFirstToLikeThisPost =
      'Be the first to like this post';
  static const String likesWillAppearHere = 'Likes will appear here';
  static const String noMembersYet = 'No members yet';
  static const String inviteDoctorsToGrowGroup =
      'Invite doctors to grow this group';
  static const String useInviteFromGroupHeader =
      'Use Invite from the group header';
  static const String likeSingular = 'like';
  static const String likesPlural = 'likes';
  static const String loadingLikes = 'Loading likes…';
  static const String loadingMembers = 'Loading members…';
  static const String couldntLoadMembers = 'Couldn’t load members';
  static const String closeAndOpenMembersAgain = 'Close and open members again';
  static const String removeMember = 'Remove member';
  static const String removeMemberConfirm =
      'Remove this member from the group?';
  static const String remove = 'Remove';
  static const String checkConnectionAndRetry =
      'Check your connection and retry';
  static const String likedThisPost = 'Liked this post';
  static const String pendingInvitations = 'Pending invitations';
  static const String noVotesYet = 'No votes yet';
  static const String nobodyHasVotedForThisOption =
      'Nobody has voted for this option so far.';
  static const String checkBackAfterMoreColleaguesVote =
      'Check back after more colleagues vote';
  static const String noCommentsYet = 'No comments yet';
  static const String beTheFirstToShareYourThoughts =
      'Be the first to share your thoughts';
  static const String noSavedPostsYet = 'No saved posts yet';
  static const String bookmarkPostsToRevisit =
      'Bookmark posts you want to revisit and they will show up here.';
  static const String tapBookmarkOnAnyPostToSave =
      'Tap bookmark on any post to save it';
  static const String postsYouPublishWillShowHere =
      'Posts you publish will show up here.';
  static const String thisDoctorHasntPostedYet =
      "This doctor hasn't posted yet.";
  static const String createPostFromCommunityToGetStarted =
      'Create a post from Community to get started';
  static const String pullDownToRefreshThisList =
      'Pull down to refresh this list';
  static const String patientsFromNetworkWillShowHere =
      'Patients from your network will show up here.';
  static const String yourPatientsWillAppearOnceAdded =
      'Your patients will appear here once added.';
  static const String nothingMatchesCurrentFilters =
      'Nothing matches the current filters. Try adjusting them to see more results.';
  static const String patientsWillShowOnceAdded =
      'Patients will show up here once they are added.';
  static const String useFilterIconToChangeCriteria =
      'Use the filter icon to change your criteria';
  static const String openPatientAndUseMark =
      'Open a patient and use Mark to add them';
  static const String thisDoctorHasNoPatientsListed =
      'This doctor has no patients listed yet.';
  static const String noRepliesYet = 'No replies yet';
  static const String beTheFirstToAddConsultationReply =
      'Be the first to add a consultation reply.';
  static const String consultationDetails = 'Consultation details';
  static const String consultationRequest = 'Consultation request';
  static const String loadingConsultation = 'Loading consultation…';
  static const String locked = 'Locked';
  static const String noAiOpinionsYet = 'No AI opinions yet';
  static const String requestAiOpinionToGetStarted =
      'Request an AI clinical opinion for this patient to get started.';
  static const String tryAnotherNameOrEmail =
      'Try another name or email and search again';
  static const String invitedDoctorsWillAppearHere =
      'Invited doctors will appear here';
  static const String searchByNameOrEmailToStartConsultation =
      'Search by name or email to start a consultation';
  static const String searchByNameOrEmailToInviteMembers =
      'Search by name or email to invite members';
  static const String startTheDiscussion = 'Start the discussion';
  static const String shareClinicalNotesAndCollaborate =
      'Share clinical notes and collaborate with the care team on this patient.';
  static const String noResultsFound = 'No results found';
  static const String noScoreActivityYet = 'No score activity yet';
  static const String pointsEarnedWillAppearInHistory =
      'Points earned from actions will appear here in your history.';
  static const String completeTasksToStartEarningPoints =
      'Complete tasks and contribute to start earning points';
  static const String badgesYouEarnWillShowHere =
      'Badges you earn will show up here as you use the app.';
  static const String thisDoctorHasNotEarnedAchievements =
      'This doctor has not earned any achievements yet.';
  static const String keepContributingToUnlockFirstBadge =
      'Keep contributing to unlock your first badge';
  static const String checkBackLaterForNewBadges =
      'Check back later for new badges';
  static const String noImagesOrFilesSelectedYet =
      'No images or files selected yet.';

  static const String badges = 'Badges';
  static const String restrictedModerationTools = 'Restricted moderation tools';
  static const String view = 'View';
  static const String adminBadge = 'ADMIN';

  static const String clinicalDiscussion = 'Clinical discussion';
  static const String clinicalThread = 'Clinical thread';
  static const String viewAllComments = 'View all comments';
  static const String thisCannotBeUndone = 'This cannot be undone';
  static const String dismiss = 'Dismiss';
  static const String youInParentheses = '(You)';
  static const String commentUnit = 'comment unit';
  static const String commentsUnit = 'comments unit';

  static const String trackPointsEarnedFromYourActivity =
      'Points come from saving case sections, submitting cases, adding outcomes on time and answering data questions.';

  // Splash / force update
  static const String kidneyCareIntelligenceForClinicalTeams =
      'Kidney care intelligence\nfor clinical teams';
  static const String preparingYourWorkspace = 'Preparing your workspace';
  static const String noInternetConnection = 'No internet connection';
  static const String updateRequired = 'Update Required';
  static const String aNewVersionIsAvailablePleaseUpdate =
      'A new version is available. Please update to continue using the app.';
  static const String forceUpdateMustUpdateToContinue =
      'force_update_must_update_to_continue';
  static const String currentVersionLabel = 'current_version_label';
  static const String latestVersionLabel = 'latest_version_label';
  static const String storeVersionLabel = 'store_version_label';
  static const String updateNow = 'Update Now';
  static const String couldNotLaunchAppStore = 'Could not launch app store';
  static const String appIsCurrentlyUnavailablePleaseTryLater =
      'App is currently unavailable. Please try later.';

  static const String google = 'Google';
  static const String signInNotAvailableNow =
      'Sign-in is not available now. Try again later or use your e-mail and password.';
  static const String signInDidNotWork =
      'Sign-in did not work. Please try again.';
  static const String signInNoConnection =
      'Sign-in could not connect. Check your connection and try again.';
  static const String byContinuingYouAgreeToThe =
      'By creating an account with Google or Apple you agree to the';

  // Create post
  static const String groupFeed = 'Group feed';
  static const String smallerFiles = 'Smaller files';
  static const String originalSize = 'Original size';
  static const String savingYourPost = 'Saving your post';
  static const String publishingYourPost = 'Publishing your post';
  static const String openingYourGalleryAndAddingSelectedImages =
      'Opening your gallery and adding selected images…';
  static const String sendingYourPost = 'Sending your post…';
  static const String optimizingAndUploading = 'Optimizing & uploading';
  static const String uploading = 'Uploading';
  static const String inFullQualityEllipsis = 'in full quality…';
  static const String photoSingular = 'photo';
  static const String photosPlural = 'photos';
  static const String attachmentsPlural = 'attachments';
  static const String postingIn = 'Posting in';
  static const String publishingTo = 'Publishing to';
  static const String attachmentsUpper = 'ATTACHMENTS';

  // Edit profile
  static const String basicInfo = 'Basic info';
  static const String researchDetails = 'Research details';
  static const String research = 'Research';
  static const String updateYourAccountDetailsAndProfessionalInformation =
      'Update your account details and professional information.';
  static const String saveChangesToYourProfile = 'Save changes to your profile';
  static const String savingProfile = 'Saving profile…';
  static const String loadingProfile = 'Loading profile…';
  static const String deleteAccount = 'Delete Account';
  static const String profileUpdatedSuccessfully =
      'Profile updated successfully';
  static const String updateProfilePhoto = 'Update profile photo';
  static const String useThisPhotoAsYourProfilePicture =
      'Use this photo as your profile picture?';

  // External consultation invites
  static const String inviteByEmail = 'Invite by email';
  static const String inviteExternalDoctor = 'Invite external doctor';
  static const String inviteExternalDoctorSubtitle =
      'Send an email invitation to a doctor who is not on EGYAKIN yet.';
  static const String inviteEmailPrivacyNote =
      'No patient data is shared in the email. They only see the case after registering.';
  static const String inviteWillSendAfterCreate =
      'We will email them right after you create the consultation.';
  static const String doctorEmail = 'Doctor email';
  static const String optionalInviteMessage = 'Message (optional)';
  static const String optionalInviteMessageHint =
      'Add a short note they will see in the invite email';
  static const String sendInvite = 'Send invite';
  static const String addEmailInvite = 'Add email invite';
  static const String emailInviteAdded =
      'Email invite added. It will be sent when you create the consultation.';
  static const String pendingEmailInvites = 'Pending email invites';
  static const String noAccountForEmailInvite =
      'No doctor on EGYAKIN with this email. Invite them to join.';
  static const String inviteThisEmail = 'Invite this email';
  static const String addEmailToInviteList = 'Add to invite list';
  static const String emailAddedToInviteList =
      'Email added to your invite list.';
  static const String invitationSentSuccessfully =
      'Invitation sent successfully.';
  static const String inviteEmailAlreadyRegistered =
      'This email already has an account — adding them to the consultation.';
  static const String inviteDailyLimitReached =
      'Daily invite limit reached. Try again tomorrow.';
  static const String inviteEmailFailed =
      'Could not send the invitation email. Please try again.';
  static const String inviteAlreadyAccepted =
      'This doctor already joined via an earlier invite.';
  static const String cannotInviteClosedConsultation =
      'This consultation is closed. Reopen it to invite doctors.';
  static const String inviteCodeOptional = 'Invitation code (optional)';
  static const String inviteCodeHint = '4-digit code from your email';
  static const String enterValidEmail = 'Enter a valid email address';
  static const String emailInviteAlreadyAdded =
      'This email is already in your invite list.';
  static const String consultationSentInvitesFailed =
      'The consultation was sent, but not the e-mail invite to {emails}. {reason} Open the consultation to invite again.';
  static const String emailInvitesFailed =
      'The e-mail invite to {emails} was not sent. {reason}';
  static const String emailInvitesCouldNotAutoSend =
      'Consultation created, but email invites could not be sent automatically. Open the consultation and invite again from search.';

  // Desktop notifications
  static const String likeTag = 'Like';
  static const String achievementTag = 'Achievement';

  // Desktop profile
  static const String changePhoto = 'Change photo';
  static const String seeAllPosts = 'See all posts';

  // Desktop consultations
  static const String searchByPatientOrDoctor = 'Search by patient or doctor';
  static const String selectAConsultation = 'Select a consultation';
  static const String selectAConsultationSubtitle = 'Choose a consultation from the list to see its details.';

  // Desktop consultation details
  static const String askedBy = 'Asked by';
  static const String openPatient = 'Open patient';
  static const String addDoctors = 'Add doctors';
  static const String replies = 'Replies';
  static const String writeYourReply = 'Write your reply';

  // Desktop outcome
  static const String notSubmitted = 'Not submitted';
  static const String submitOutcome = 'Submit outcome';
  static const String outcomeQuestions = 'Outcome questions';
  static const String requiredAnswered = 'required answered';

  // Desktop GFR calculator
  static const String patientValues = 'Patient values';
  static const String gfrHistory = 'History';
  static const String keptOnThisDeviceOnly = 'kept on this device only';
  static const String timeLabel = 'Time';
  static const String equationLabel = 'Equation';
  static const String inputsLabel = 'Inputs';
  static const String stageLabel = 'Stage';
  static const String gfrResultPlaceholder = 'Enter the values and press Calculate to see the result here.';
  static const String gfrStageG1 = 'Normal or high';
  static const String gfrStageG2 = 'Mildly decreased';
  static const String gfrStageG3a = 'Mildly to moderately decreased';
  static const String gfrStageG3b = 'Moderately to severely decreased';
  static const String gfrStageG4 = 'Severely decreased';
  static const String gfrStageG5 = 'Kidney failure';
  static const String gfrSource = 'Source';
  static const String gfrCategory = 'GFR category';
  static const String gfrAdultsOnly = 'These equations are for adults: enter an age from 18 to 120.';
  static const String gfrValueRange = 'Enter a number from {min} to {max}.';

  // Desktop search
  static const String doses = 'Doses';

  // Desktop settings
  static const String adminTools = 'Admin tools';
  static const String groupDetails = 'Group details';
  static const String imagesTitle = 'Images';
  static const String coverImage = 'Cover image';
  static const String groupImage = 'Group image';
  static const String changeCover = 'Change cover';
  static const String chooseImage = 'Choose image';
  static const String bothImagesRequired = 'Both are required';
  static const String roleLabel = 'Role';
  static const String acceptLabel = 'Accept';
  static const String activityLabel = 'Activity';
  static const String whenLabel = 'When';
  static const String forResearchMembersOnly = 'For doctors who follow patients';

  // EGYAKIN website links
  static const String egyakinWebsite = 'EGYAKIN website';
  static const String learnSection = 'Learn';
  static const String articlesAndGuides = 'Articles & guides';
  static const String videoLibrary = 'Video library';
  static const String articlesAndNews = 'Articles & news';
  static const String articlesAndNewsSubtitle = 'Kidney articles for doctors and patients';
  static const String kidneyGuides = 'Kidney guides';
  static const String kidneyGuidesSubtitle = 'AKI staging, eGFR and KDIGO summaries';
  static const String videoLibrarySubtitle = 'Short explainer videos';
  static const String websiteEvents = 'Events';
  static const String websiteEventsSubtitle = 'Conferences and webinars';

  // New look: sign-in, register, splash and onboarding.
  static const String nlWelcomeBackDoctor =
      'Welcome back, doctor';
  static const String nlSignInTab =
      'Sign in';
  static const String nlCreateAccountTab =
      'Create account';
  static const String nlCreateAccountButton =
      'Create the account';
  static const String nlForgotIt =
      'Forgot it?';
  static const String nlSigningIn =
      'Signing in…';
  static const String nlCreatingAccount =
      'Creating your account…';
  static const String nlOffline =
      'No internet. Press the button again when it is back.';
  static const String nlOfflineSignIn =
      'No internet. Press Sign in when it is back.';
  static const String emailHasAccount =
      'This e-mail already has an account.';
  static const String nlCodeHint =
      'The code works for 10 minutes. Not there? Look in spam.';
  static const String syndicateNumberRule =
      'Write the syndicate number in digits only, {max} at most.';
  static const String nlLastUsed =
      'Last used';
  static const String nlSameAccountAsWebsite =
      'Same account as egyakin.com.';
  static const String nlAppForDoctors =
      'EGYAKIN APP · FOR DOCTORS';
  static const String nlHeroPrefix =
      'Every kidney case, from admission to';
  static const String nlHeroEmphasis =
      'recovery';
  static const String nlJoinNetwork =
      'Join the kidney doctors’ network.';
  static const String nlFree =
      'Free';
  static const String nlArabicAndEnglish =
      'Arabic & English';
  static const String nlPhoneTabletWeb =
      'Phone, tablet and web';
  static const String nlSameAccountShort =
      'Same account as egyakin.com';
  static const String nlJoiningAs =
      'I am joining as';
  static const String nlStep1Of2 =
      'Step 1 of 2 · Your account';
  static const String nlStep2Of2 =
      'Step 2 of 2 · Your professional details';
  static const String nlNext =
      'Next';
  static const String nlSkip =
      'Skip';
  static const String nlBackToAccount =
      'Back to account';
  static const String nlHaveAccountSignIn =
      'I have an account · Sign in';
  static const String nlOnboardingTitle1 =
      'Every kidney case in one place';
  static const String nlOnboardingBody1 =
      'AKI, CKD, dialysis, transplant and more: causes, daily follow-up and the outcome of each case.';
  static const String nlOnboardingTitle2 =
      'Record by voice or with a lab photo';
  static const String nlOnboardingBody2 =
      'The app fills the fields from what you say or from a photo of the report, and you review them before saving.';
  static const String nlOnboardingTitle3 =
      'Discuss the case with colleagues';
  static const String nlOnboardingBody3 =
      'Consultations, groups and a community for kidney doctors in Egypt and around the world.';
  static const String nlChatDoctorAhmed =
      'Dr. Ahmed';
  static const String nlChatDoctorMona =
      'Dr. Mona';
  static const String nlChatMessage1 =
      'AKI after a catheterisation and creatinine is rising. Should I start dialysis?';
  static const String nlChatMessage2 =
      'Not from one number. Do an ECG, start potassium treatment, and send me the urine output and the labs.';
  static const String nlChatMessage3 =
      'OK, sending them now.';
  static const String nlPasswordsDoNotMatch =
      'Passwords don’t match.';
  static const String nlCreateAnAccount =
      'Create an account';
  static const String nlRuleMinChars =
      'At least {n} characters';
  static const String nlRuleOneNumber =
      'At least 1 number';
  static const String nlRuleOneLowercase =
      'At least 1 lowercase letter';
  static const String nlStep1Of3Email =
      'Step 1 of 3 · Your email';
  static const String nlStep2Of3Code =
      'Step 2 of 3 · Verification code';
  static const String nlStep3Of3Password =
      'Step 3 of 3 · New password';
  static const String nlResetPasswordTitle =
      'Reset your password';
  static const String nlResetEmailHint =
      'Enter the email of your account. We will send you a 4-digit code.';
  static const String nlEnterTheCode =
      'Enter the code';
  static const String nlCodeSentTo =
      'We sent a 4-digit code to';
  static const String nlChange =
      'Change';
  static const String nlResendCodeIn =
      'Resend the code in';
  static const String nlResendCode =
      'Resend the code';
  static const String nlSendingCode =
      'Sending the code…';
  static const String nlCheckingCode =
      'Checking the code…';
  static const String nlSaving =
      'Saving…';
  static const String nlBackToSignIn =
      'Back to sign in';
  static const String nlNewPasswordHint =
      'Choose a strong password for your account.';
  static const String nlCurrentPassword =
      'Current password';
  static const String nlNewPassword =
      'New password';
  static const String nlChangePasswordHint =
      'Enter your current password, then choose a new one.';
  static const String nlPasswordTip =
      'Do not share your password, and do not use it on other sites.';
  static const String nlVerifyEmailHint =
      'Verify your email to use every feature of the app.';
  static const String nlVerifyNow =
      'Verify now';
  static const String nlNotNow =
      'Not now';
  static const String nlAccountBlockedTitle =
      'Your account is blocked';
  static const String nlAccountBlockedBody =
      'You cannot use the app with this account. If you think this is a mistake, contact support.';
  static const String nlContactSupport =
      'Email support';
  static const String nlUpdateRequiredTitle =
      'Update the app to continue';
  static const String nlUpdateRequiredBody =
      'A new version of EGYAKIN is available. Update it to keep using the app.';
  static const String nlUnavailableTitle =
      'EGYAKIN is unavailable';

  // Community: report and block.
  static const String reportPost =
      'Report post';
  static const String reportComment =
      'Report comment';
  static const String blockThisDoctor =
      'Block this doctor';
  static const String reportSheetHint =
      'Why are you reporting this? The doctor will not know who reported it.';
  static const String reportNoteOptional =
      'More details (optional)';
  static const String reportNoteRequired =
      'Tell us what is wrong';
  static const String reportReasonMissing =
      'Choose a reason first';
  static const String reportNoteMissing =
      'Write a short note for this reason';
  static const String sendReport =
      'Send report';
  static const String reportSent =
      'Thank you. Our team will review your report.';
  static const String reportTooMany =
      'Too many reports. Wait a minute and try again.';
  static const String doctorBlocked =
      'Doctor blocked. Their posts and comments are hidden, and private chat is off.';
  static const String blockDoctorDescription =
      'Their posts and comments will be hidden from you, and you won’t be able to message each other in private chat.';
  static const String notificationFileUnavailable =
      'This file is no longer available.';
  static const String serverUpdating =
      'EGYAKIN is being updated. Please try again in a few minutes.';
  static const String accountDeleted =
      'Your account is deleted.';
  static const String deleteAccountRow =
      'Delete your account and your data';
  static const String deleteAccountButton =
      'Delete my account';
  static const String deleteAccountWarning =
      'Your account is deleted at once. This cannot be undone.';
  static const String deleteAccountGoes =
      'What is deleted';
  static const String deleteAccountGoesText =
      'Your profile, photo, posts, comments, messages, points and files.';
  static const String deleteAccountStays =
      'What stays';
  static const String deleteAccountStaysText =
      'Patient files stay in the registry, without your name.';
  static const String deleteAccountApple =
      'Apple will ask you to sign in once more, so we can end the link with your Apple account.';
  static const String deleteAccountUnderstood =
      'I understand that this is permanent.';
  static const String deleteAccountConfirmMissing =
      'Tick the box first to confirm.';
  static const String deleteAccountPasswordMissing =
      'Enter your password.';
  static const String deleteAccountTooMany =
      'Too many tries. Wait 15 minutes and try again.';
  static const String deletionPosts =
      'Posts';
  static const String deletionPostComments =
      'Comments on posts';
  static const String deletionChatMessages =
      'Chat messages';
  static const String deletionGroups =
      'Groups you own';
  static const String deletionPatients =
      'Patients';
  static const String deletionAnswers =
      'Answers in patient files';
  static const String deletionConsultations =
      'Consultations';
  static const String deletionPatientComments =
      'Comments on patients';
  static const String agreeAndContinue =
      'Agree and continue';
  static const String agreementNotNow =
      'Not now';
  static const String aiConsentTitle =
      'Before you use AI';
  static const String aiConsentIntro =
      'What you give to an AI tool will be used by an AI service.';
  static const String aiConsentWho =
      'The Privacy Policy says who receives it';
  static const String aiConsentSent =
      'Sent: your recordings, the photos and files you choose, what you type, and the case answers the tool needs.';
  static const String aiConsentAsTheyAre =
      'Recordings, photos and files are sent as they are. Leave out the patient’s name, phone and ID, or cover them.';
  static const String aiConsentAskAi =
      'When you ask AI about a case, the app leaves out the name, national ID, phone and email fields.';
  static const String aiConsentAllowed =
      'Use it only for patients whose data you are allowed to share. AI can be wrong: check every answer.';
  static const String aiMenuNotice =
      'Recordings and photos are sent as they are: leave out the name and ID. Nothing is saved before you review it.';
  static const String aiCardHint =
      'Record, take photos or paste notes. Leave out the name and ID.';
  static const String communityRules =
      'Community rules';
  static const String communityRulesHint =
      'What may not be posted';
  static const String communityRulesIntro =
      'For posts, comments, groups and messages. Agree to them once before you write.';
  static const String communityRulePatients =
      'Never show who a patient is: no name, phone, ID or face.';
  static const String communityRuleAbuse =
      'No insults, threats, harassment, hate or sexual content.';
  static const String communityRuleFalse =
      'No false medical claims, fake identity, advertising or spam.';
  static const String communityRuleReports =
      'Report what breaks the rules. Our team can remove it and close the account behind it.';
  static const String reportMessage =
      'Report message';
  static const String reportDoctor =
      'Report this doctor';
  static const String reportMessageHint =
      'Our team will see this message. The doctor will not know who reported it.';
  static const String postNotSaved =
      'The post was not saved. Your text is still here.';
  static const String postTakesTenPictures =
      'A post takes up to {count} pictures. The rest were not added.';
  static const String pictureTooLargeForPost =
      '{name} is larger than {size} MB. Remove it or choose a smaller picture.';
  static const String picturesTooLargeTogether =
      'The pictures are too large to send together. Remove some of them. Your text is still here.';
}
