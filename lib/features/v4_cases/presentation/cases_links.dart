import 'package:egy_akin/features/home/presentation/widgets/start/syndicate_card_sheet.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../data/cases_api.dart';
import '../data/week_store.dart';
import 'pages/past_cases_page.dart';
import 'pages/week_requests_page.dart';

/// Where the case parts of the community lead, for the signed-in doctor.
class CasesLinks {
  const CasesLinks({required this.doctor, required this.home});

  final DoctorModel doctor;
  final HomeModelResponse home;

  static CasesApi? get api =>
      sl.isRegistered<CasesApi>() ? sl<CasesApi>() : null;

  bool get isCardPending =>
      home.isSyndicateCardRequired == VerificationBySyndicateCard.Pending.name;

  Future<void> uploadCard() => showSyndicateCardSheet();

  void openPost(int postId) => navigatorKey.currentState?.pushNamed(
    AppRoutes.showSingleFeed,
    arguments: AppRoutesArgs.showSingleFeedRouteArgs(
      homeDataModel: home,
      currentDoctorModel: doctor,
      feed: const PostCommunityModel(),
      isComeFromNotification: true,
      feedId: '$postId',
      showPostFrom: ShowPostFromEnum.notification.name,
    ),
  );

  void openPastCases(CasesApi api) => _open(
    PastCasesPage(api: api, doctorId: doctor.id ?? 0, onOpenPost: openPost),
  );

  /// My chosen cases; the community reads the news again afterwards.
  Future<void> openRequests(CasesApi api) async {
    await _open(WeekRequestsPage(api: api, onOpenPost: openPost));
    WeekCaseNews.refresh();
  }

  static Future<void> _open(Widget page) async =>
      navigatorKey.currentState?.push(
        MaterialPageRoute<void>(builder: (_) => NewLookTheme(child: page)),
      );
}
