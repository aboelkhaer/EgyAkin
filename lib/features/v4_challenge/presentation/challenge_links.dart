import 'package:egy_akin/app/constants/website_links.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_doctor_profile/data/doctor_profile_api.dart';
import '../../v4_doctor_profile/presentation/doctor_profile_links.dart';
import '../data/challenge_api.dart';
import 'pages/challenge_page.dart';
import 'pages/leaderboard_page.dart';

/// Opens the challenge's own pages, and what its buttons lead to.
class ChallengeLinks {
  const ChallengeLinks({required this.doctor, required this.homeData});

  /// The signed-in doctor.
  final DoctorModel doctor;
  final HomeModelResponse homeData;

  /// Only where the server is on API v4.
  static bool get isOffered =>
      sl.isRegistered<ChallengeApi>() && sl.isRegistered<DoctorProfileApi>();

  Future<void> _push(String address, Widget page) async {
    await navigatorKey.currentState?.push(
      WebAddress.tag(
        MaterialPageRoute<void>(builder: (_) => NewLookTheme(child: page)),
        address,
      ),
    );
  }

  /// Done when the doctor comes back from it.
  Future<void> openChallenge() => _push(
    WebAddress.weeklyChallenge,
    ChallengePage(
      api: sl<ChallengeApi>(),
      profiles: sl<DoctorProfileApi>(),
      links: this,
    ),
  );

  Future<void> openLeaderboard() => _push(
    WebAddress.leaderboard,
    LeaderboardPage(
      api: sl<ChallengeApi>(),
      profiles: sl<DoctorProfileApi>(),
      onOpenDoctor: openDoctor,
    ),
  );

  void openDoctor(int id) => unawaited(
    DoctorProfileLinks(doctor: doctor, homeData: homeData).openDoctor(id),
  );

  /// The guideline page behind the questions, in the app's language when it
  /// is one of ours.
  void openSource(String url, String lang) {
    final uri = Uri.tryParse(url);
    if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) return;
    final ours =
        uri.host == Uri.parse(WebsiteLinks.host).host &&
        !uri.path.startsWith('/ar/');
    unawaited(
      launchUrl(
        ours ? Uri.parse(WebsiteLinks.url(uri.path, languageCode: lang)) : uri,
        mode: LaunchMode.externalApplication,
      ),
    );
  }
}
