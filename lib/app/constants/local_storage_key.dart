class AppLocalStrings {
  static const String keyToken = 'PREFS_KEY_TOKEN';
  static const String doctorData = 'doctorData';
  static const String isWelcomed = 'isWelcomed';
  static const String currnetDoctorFirstName = 'currentDoctorFirstName';
  static const String currentDoctorLastName = 'currentDoctorLastName';
  static const String currentDoctorEmail = 'currentDoctorEmail';
  static const String currentDoctorPhone = 'currentDoctorPhone';
  static const String currentDoctorSpecialty = 'currentDoctorSpecialty';
  static const String currentDoctorAge = 'currentDoctorAge';
  static const String currentDoctorWorkingPlace = 'currentDoctorWorkingPlace';
  static const String currentDoctorJob = 'currentDoctorJob';
  static const String currentDoctorId = 'currentDoctorId';
  static const String currentDoctorHighestDegree = 'currentDoctorHighestDegree';
  static const String currentDoctorCreatedAt = 'currentDoctorCreatedAt';
  static const String currentDoctorUpdatedAt = 'currentDoctorUpdatedAt';
  static const String currentDoctorScoreValue = 'currentDoctorScoreValue';
  static const String fcmTokenKey = 'fcmTokenKey';

  /// `doctorId|token|time` of the push token the server has (PushTokenSync).
  static const String lastSentPushToken = 'last_sent_push_token';

  /// Sessions signed out here that the server was not told about yet
  /// (PendingSignOuts).
  static const String pendingSignOuts = 'pending_sign_outs_v2';
  static const String currentDoctorRegistrationNumber =
      'currentDoctorRegistrationNumber';
  static const String isUpdateMessageHidden = 'isUpdateMessageHidden';
  static const String isUpdateMessageHidden7 = 'isUpdateMessageHidden7';
  static const String isUpdateMessageHidden8 = 'isUpdateMessageHidden8';
  static const String dismissedUpdateMessageVersion =
      'dismissedUpdateMessageVersion';
  static const String userAppVersion = 'userAppVersion';
  static const String isExistVerificationBanner = 'isExistVerificationBanner';
  static const String permissions = 'permissions';
  static const String gfrCalculatorHistory = 'gfrCalculatorHistory';
  static const String localProfileImageUrl = 'localProfileImageUrl';
  static const String localProfileImagePath = 'localProfileImagePath';
  static const String localProfileImageUserId = 'localProfileImageUserId';
  static const String pendingInviteToken = 'pending_invite_token';
  static const String pendingInviteConsultationId =
      'pending_invite_consultation_id';

  /// 'google' or 'apple': the social sign-in used last on this device, for
  /// the "Last used" badge. Kept on sign-out.
  static const String lastSocialSignIn = 'last_social_sign_in';

  /// Start of the keys of what a doctor agreed to (Agreements). Kept on
  /// sign-out: each key carries the doctor's id.
  static const String agreed = 'agreed';
}
