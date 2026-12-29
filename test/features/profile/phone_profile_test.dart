import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_email_verification_banner.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_syndicate_card_banner.dart';
import 'package:egy_akin/features/profile/presentation/widgets/phone_profile_parts.dart';
import 'package:egy_akin/features/profile/presentation/widgets/profile_banner_art.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_models.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/widgets/my_profile_card.dart';
import 'package:egy_akin/features/v4_invites/data/doctor_invite.dart';
import 'package:egy_akin/features/v4_invites/data/my_invite_store.dart';
import 'package:egy_akin/features/v4_invites/presentation/invite_colleague_card.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../v4_doctor_profile/profile_harness.dart';
import '../v4_mentions/mention_fakes.dart';

class HeldProfileApi extends FakeDoctorProfileApi {
  final gate = Completer<void>();

  @override
  Future<DoctorProfile> myProfile() async {
    await gate.future;
    return super.myProfile();
  }
}

class HeldInviteApi extends FakeInviteApi {
  final gate = Completer<void>();

  @override
  Future<DoctorInvite> mine() async {
    await gate.future;
    return super.mine();
  }
}

Widget heldCards(HeldProfileApi profile, HeldInviteApi invite) => onNewLook(
  Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      MyProfileCard(
        api: profile,
        padding: const EdgeInsets.all(8),
        featured: true,
        onOpen: () async {},
      ),
      InviteColleagueCard(
        store: MyInviteStore(invite),
        padding: const EdgeInsets.all(8),
        featured: true,
      ),
    ],
  ),
);

Widget phoneProfile(bool dark, List<String> taps, {bool notices = false}) {
  final invite = FakeInviteApi()
    ..invite = const DoctorInvite(
      url: 'https://api.egyakin.com/invite/dr-abc',
      text: 'Join me',
      points: InvitePoints(perColleague: 2, monthlyCap: 5),
    );
  const gap = EdgeInsets.fromLTRB(16, 14, 16, 0);
  return NewLookTheme(
    isDark: dark,
    child: Scaffold(
      backgroundColor: dark
          ? NewLookColors.dark.background
          : NewLookColors.light.background,
      body: HomeMotion(
        shown: true,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PhoneProfileHeader(
                isDark: dark,
                initials: 'MF',
                imageUrl: null,
                userId: 1,
                imageRevision: 0,
                displayName: 'Dr. Moatz Fadel',
                specialtyLine: 'Technical support · Egypt',
                isVerified: true,
                accountConfirmed: !notices,
                isCameraBusy: false,
                onAvatarTap: () => taps.add('avatar'),
                onCameraTap: () => taps.add('camera'),
                stats: [
                  for (final (icon, value, label) in [
                    (Icons.people_alt_rounded, '0', 'Patients'),
                    (Icons.workspace_premium_rounded, '0', 'Points'),
                    (Icons.bookmark_rounded, '1', 'Saved Posts'),
                    (Icons.article_rounded, '1', 'All Posts'),
                  ])
                    PhoneProfileStat(
                      icon: icon,
                      value: value,
                      label: label,
                      warm: label == 'Points',
                      onTap: () => taps.add(label),
                    ),
                ],
              ),
              if (notices) ...[
                Padding(
                  padding: gap,
                  child: ProfileEmailVerificationStatus(
                    isDark: dark,
                    isVerified: true,
                    email: 'doctor@example.com',
                    onTap: () {},
                  ),
                ),
                Padding(
                  padding: gap,
                  child: ProfileSyndicateCardStatus(
                    isDark: dark,
                    isPending: true,
                    isUploading: false,
                    onTap: () => taps.add('card'),
                  ),
                ),
              ],
              MyProfileCard(
                api: FakeDoctorProfileApi(),
                padding: gap,
                featured: true,
                onOpen: () async => taps.add('profile'),
              ),
              InviteColleagueCard(
                store: MyInviteStore(invite),
                padding: gap,
                featured: true,
                share: (text, _) async => taps.add('share'),
              ),
              Padding(
                padding: gap,
                child: PhoneProfileMenu(
                  items: [
                    PhoneProfileLink(
                      icon: Icons.person_outline_rounded,
                      title: 'Account',
                      subtitle: 'Manage your personal info',
                      onTap: () => taps.add('account'),
                    ),
                    PhoneProfileLink(
                      icon: Icons.tune_rounded,
                      title: 'Settings and more',
                      subtitle: 'Language, theme and help',
                      onTap: () => taps.add('settings'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: gap,
                child: PhoneProfileSignOut(
                  loading: false,
                  onTap: () => taps.add('out'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PatientApiSwitch.apply(4);
  });
  tearDown(() => PatientApiSwitch.apply(3));

  for (final (width, dark, rtl, notices) in [
    (390.0, false, false, false),
    (320.0, true, true, true),
  ]) {
    testWidgets('the phone Profile on a $width phone', (tester) async {
      final taps = <String>[];
      await pumpProfile(
        tester,
        phoneProfile(dark, taps, notices: notices),
        size: Size(width, 1800),
        dark: dark,
        rtl: rtl,
        settle: false,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(find.byType(ProfileBannerArt), findsOneWidget);
      expect(find.textContaining('88%'), findsOneWidget);
      expect(byKey('invite-points'), findsOneWidget);

      await tester.tap(find.text('MF'));
      await tester.tap(find.byIcon(Icons.photo_camera_rounded));
      await tester.tap(find.text('Saved Posts'));
      await tester.tap(byKey('my-profile-card'));
      await tester.tap(byKey('invite-share'));
      await tester.tap(find.text('Account'));
      await tester.tap(find.byType(PhoneProfileSignOut));
      await tester.pump();
      expect(taps, [
        'avatar',
        'camera',
        'Saved Posts',
        'profile',
        'share',
        'account',
        'out',
      ]);
    });
  }

  for (final fails in [false, true]) {
    testWidgets('the cards hold their place while loading (fails: $fails)', (
      tester,
    ) async {
      final profile = HeldProfileApi();
      final invite = HeldInviteApi();
      if (fails) {
        profile.readError = httpError(500);
        invite.failure = PatientApiFailure.notFound;
      }
      await pumpProfile(tester, heldCards(profile, invite), settle: false);
      expect(byKey('my-profile-loading'), findsOneWidget);
      expect(byKey('invite-loading'), findsOneWidget);

      profile.gate.complete();
      invite.gate.complete();
      await tester.pumpAndSettle();
      expect(byKey('my-profile-loading'), findsNothing);
      expect(byKey('invite-loading'), findsNothing);
      final shown = fails ? findsNothing : findsOneWidget;
      expect(byKey('my-profile-card'), shown);
      expect(byKey('invite-colleague'), shown);
      if (fails) {
        expect(tester.getSize(find.byType(MyProfileCard)).height, 0);
      }
    });
  }
}
