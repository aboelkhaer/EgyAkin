import 'package:egy_akin/features/home/presentation/widgets/start/syndicate_card_sheet.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/services/share_text.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/chat/data/mappers/chat_mappers.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/profile/presentation/widgets/profile_tab_content.dart';
import 'package:egy_akin/features/score_history/presentation/widgets/desktop/desktop_score_history.dart';

import '../../../exports.dart';
import '../data/doctor_profile_api.dart';
import '../data/doctor_profile_models.dart';
import 'pages/doctor_follow_list_page.dart';

/// Where the buttons of a profile go: the app's own screens, opened the same
/// way the older profile opens them.
class DoctorProfileLinks {
  const DoctorProfileLinks({required this.doctor, required this.homeData});

  /// The signed-in doctor.
  final DoctorModel doctor;
  final HomeModelResponse homeData;

  NavigatorState? get _nav => navigatorKey.currentState;

  bool isMe(int doctorId) => doctorId == doctor.id;

  /// [accountDetails] opens the older screen: contact details, saved posts
  /// and, for admins, the card review.
  Future<void> openDoctor(int doctorId, {bool accountDetails = false}) async {
    await _nav?.pushNamed(
      AppRoutes.doctorInfoView,
      arguments: {
        ...AppRoutesArgs.doctorInfoViewRouteArgs(
          doctorId: '$doctorId',
          currentDoctorModel: doctor,
          accountVerification: homeData.verified ?? false,
          isSyndicateCardRequired: homeData.isSyndicateCardRequired.toString(),
          currentDoctorRole: homeData.role.toString(),
          currentDoctorPoints: _points,
          homeDataModel: homeData,
          initialIndex: 0,
          isNavigateToTheButtonOfInformationTab: false,
        ),
        if (accountDetails) 'accountDetails': true,
      },
    );
  }

  int get _points => int.tryParse(homeData.scoreValue ?? '') ?? 0;

  Future<void> openFollowList(
    DoctorProfileApi api,
    DoctorProfile profile,
    FollowList list,
  ) async {
    await _nav?.push(
      WebAddress.tag(
        MaterialPageRoute<void>(
          builder: (_) => NewLookTheme(
            child: DoctorFollowListPage(
              api: api,
              doctorId: '${profile.id}',
              list: list,
              isMine: profile.isMe,
              onOpenDoctor: openDoctor,
            ),
          ),
        ),
        WebAddress.doctor('${profile.id}'),
      ),
    );
  }

  void openChat(DoctorProfile profile) {
    final h = profile.header;
    _nav?.pushNamed(
      AppRoutes.chatRoom,
      arguments: AppRoutesArgs.chatRoomRouteArgs(
        currentDoctorModel: doctor,
        homeDataModel: homeData,
        peerDisplayName: _name(profile),
        peerInitials: ChatMappers.initialsFromTitle(h.fullName),
        peerVerified: h.verified,
        chatType: ChatApiType.private,
        contextId: profile.id,
        peerImageUrl: h.image,
      ),
    );
  }

  String? _name(DoctorProfile profile) {
    final h = profile.header;
    final name = doctorName(
      firstName: h.firstName ?? h.fullName,
      lastName: h.lastName ?? '',
      role: h.verified ? VerificationBySyndicateCard.Verified.name : '',
    );
    return name.isEmpty ? null : name;
  }

  void openPatients(DoctorProfile profile) => _nav?.pushNamed(
    AppRoutes.profilePatients,
    arguments: AppRoutesArgs.profilePatientsRouteArgs(
      doctorId: '${profile.id}',
      currentDoctorModel: doctor,
      accountVerification: homeData.verified ?? false,
      currentDoctorPoints: _points,
      isSyndicateCardRequired: homeData.isSyndicateCardRequired.toString(),
      doctorFirstName: profile.header.firstName ?? '',
      currentDoctorRole: homeData.role.toString(),
      homeDataModel: homeData,
    ),
  );

  void openPoints(BuildContext context, DoctorProfile profile) {
    final doctorId = '${profile.id}';
    if (context.isDesktopLayout) {
      unawaited(showDesktopScoreHistory(context: context, doctorId: doctorId));
      return;
    }
    showCustomBottomSheet(
      context: context,
      builder: (_) => BlocProvider(
        create: (_) => ScoreHistoryCubit(sl()),
        child: ScoreHistoryScreen(doctorId: doctorId),
      ),
    );
  }

  void openPosts(DoctorProfile profile) => _nav?.pushNamed(
    AppRoutes.allDoctorPosts,
    arguments: AppRoutesArgs.allDoctorPostsRouteArgs(
      currentDoctorModel: doctor,
      homeDataModel: homeData,
      doctorId: '${profile.id}',
      doctorName: _name(profile) ?? '',
    ),
  );

  void openPost(int postId) => _nav?.pushNamed(
    AppRoutes.showSingleFeed,
    arguments: AppRoutesArgs.showSingleFeedRouteArgs(
      homeDataModel: homeData,
      currentDoctorModel: doctor,
      feed: const PostCommunityModel(),
      isComeFromNotification: true,
      feedId: '$postId',
      showPostFrom: ShowPostFromEnum.notification.name,
    ),
  );

  void openPhoto(BuildContext context, String url) =>
      Navigator.of(context).push(FullScreenImage.route(imageUrl: url));

  /// Name, specialty, job and the other account details.
  Future<void> editAccount() async => _nav?.pushNamed(AppRoutes.doctorProfile);

  /// Picks and uploads a new photo of mine, as on the Profile tab. True once
  /// it is saved.
  Future<bool> changePhoto(BuildContext context) async {
    final cubit = sl<ProfileCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final problems = cubit.stream.listen(
      (state) => state.maybeWhen<void>(
        error: (message) =>
            messenger.showSnackBar(SnackBar(content: Text(message))),
        orElse: () {},
      ),
    );
    try {
      await cubit.getDoctorDataFromLocal();
      if (!context.mounted) return false;
      await ProfileTabContent.changeProfilePhoto(context, cubit);
      if (cubit.imageRevision == 0) return false;
      await resolveHomeCubit().getDoctorDataFromLocal();
      return true;
    } finally {
      await problems.cancel();
      await cubit.close();
    }
  }

  /// My syndicate card is with an admin; nothing to upload now.
  bool get isCardPending =>
      homeData.isSyndicateCardRequired ==
      VerificationBySyndicateCard.Pending.name;

  Future<void> uploadCard() => showSyndicateCardSheet();

  /// A paper, a certificate's check page or an ORCID page.
  void openUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) return;
    unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
  }

  Future<void> share(String url) =>
      shareTextOrCopy(navigatorKey.currentContext, url);
}
