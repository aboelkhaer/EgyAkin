import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_api.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_models.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/follow_changes.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/doctor_profile_links.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/pages/doctor_profile_page.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import 'profile_harness.dart';

class _Links extends DoctorProfileLinks {
  _Links({super.homeData = const HomeModelResponse(verified: true)})
    : super(doctor: const DoctorModel(id: 7));

  final calls = <String>[];

  @override
  Future<void> openDoctor(int doctorId, {bool accountDetails = false}) async =>
      calls.add('doctor $doctorId${accountDetails ? ' details' : ''}');
  @override
  Future<void> openFollowList(
    DoctorProfileApi api,
    DoctorProfile profile,
    FollowList list,
  ) async => calls.add(list.name);
  @override
  void openChat(DoctorProfile profile) => calls.add('chat ${profile.id}');
  @override
  void openPatients(DoctorProfile profile) => calls.add('patients');
  @override
  void openPoints(BuildContext context, DoctorProfile profile) =>
      calls.add('points');
  @override
  void openPosts(DoctorProfile profile) => calls.add('posts');
  @override
  void openPost(int postId) => calls.add('post $postId');
  @override
  void openPhoto(BuildContext context, String url) => calls.add('photo');
  @override
  Future<void> editAccount() async => calls.add('account');
  @override
  Future<bool> changePhoto(BuildContext context) async {
    calls.add('change photo');
    return true;
  }

  @override
  Future<void> uploadCard() async => calls.add('card');
  @override
  void openUrl(String url) => calls.add('url $url');
  @override
  Future<void> share(String url) async => calls.add('share $url');
}

const _phone = Size(390, 844);
const _desktop = Size(1200, 900);

Widget _page(
  FakeDoctorProfileApi api,
  _Links links, {
  bool mine = false,
  String? openAt,
  WidgetBuilder? olderScreen,
}) => DoctorProfilePage(
  api: api,
  links: links,
  doctorId: mine ? null : '71',
  openAt: openAt,
  olderScreen: olderScreen,
);

void main() {
  late FakeDoctorProfileApi api;
  late _Links links;

  setUp(() {
    api = FakeDoctorProfileApi();
    links = _Links();
  });

  const theirSections = [
    'about',
    'positions',
    'education',
    'interests',
    'research',
    'papers',
    'certificates',
    'achievements',
    'posts',
  ];

  for (final (name, size) in [
    ('phone', _phone),
    ('small phone', const Size(320, 640)),
    ('narrow window', const Size(700, 900)),
    ('desktop', _desktop),
  ]) {
    for (final (look, dark, rtl) in [
      ('light, English', false, false),
      ('dark, Arabic', true, true),
    ]) {
      testWidgets('another doctor on a $name, $look', (tester) async {
        await pumpProfile(
          tester,
          _page(api, links),
          size: size,
          dark: dark,
          rtl: rtl,
        );
        expect(tester.takeException(), isNull);
        for (final section in theirSections) {
          expect(byKey('section-$section'), findsOneWidget, reason: section);
        }
        // Nothing of theirs can be edited.
        expect(byKey('edit-about'), findsNothing);
        expect(byKey('edit-headline'), findsNothing);
        expect(byKey('profile-visibility'), findsNothing);
        expect(find.text('Only you'), findsNothing);
      });

      testWidgets('my profile on a $name, $look', (tester) async {
        await pumpProfile(
          tester,
          _page(api, links, mine: true),
          size: size,
          dark: dark,
          rtl: rtl,
        );
        expect(tester.takeException(), isNull);
        expect(api.calls, ['mine']);
        expect(byKey('profile-completeness'), findsOneWidget);
        expect(byKey('follow-button'), findsNothing);
        expect(byKey('profile-message'), findsNothing);
        // Research is hidden from others in the fixture.
        expect(find.text('Only you'), findsOneWidget);
      });
    }
  }

  testWidgets('two columns only on a wide window', (tester) async {
    bool sideBySide() =>
        tester.getTopLeft(byKey('section-research')).dx >
        tester.getTopRight(byKey('section-about')).dx;
    await pumpProfile(tester, _page(api, links), size: _desktop);
    expect(sideBySide(), isTrue);
    await pumpProfile(tester, _page(api, links), size: const Size(700, 900));
    expect(sideBySide(), isFalse);
  });

  testWidgets('hidden parts leave no empty cards', (tester) async {
    api.theirs = profileFrom('doctor-profile-hidden.json');
    await pumpProfile(tester, _page(api, links));
    for (final section in theirSections) {
      expect(byKey('section-$section'), findsNothing, reason: section);
    }
    expect(byKey('profile-posts'), findsNothing);
    expect(byKey('profile-header'), findsOneWidget);
  });

  testWidgets('my empty profile invites me to fill it', (tester) async {
    api.mine = profileFrom('doctor-profile-hidden.json', (data) {
      data['is_me'] = true;
      data['follow'] = null;
      data['public_url'] = null;
      (data['header'] as Map)['headline'] = null;
      final mine = contract('doctor-profile-mine.json')['data'] as Map;
      data['settings'] = mine['settings'];
      data['completeness'] = mine['completeness'];
    });
    await pumpProfile(tester, _page(api, links, mine: true));
    for (final section in ['about', 'positions', 'education', 'interests']) {
      expect(byKey('section-$section'), findsOneWidget, reason: section);
    }
    for (final section in ['papers', 'certificates', 'achievements']) {
      expect(byKey('section-$section'), findsNothing, reason: section);
    }
    expect(
      find.text('Add a headline, like "Dialysis unit lead"'),
      findsOneWidget,
    );
    await tester.tap(find.text('Write about your work'));
    await tester.pumpAndSettle();
    expect(byKey('profile-save'), findsOneWidget);
  });

  testWidgets('the numbers, posts, papers and menu open the right page', (
    tester,
  ) async {
    await pumpProfile(tester, _page(api, links));
    for (final key in [
      'profile-photo',
      'profile-message',
      'profile-followers',
      'profile-following',
      'profile-posts',
      'profile-points',
      'research-cases',
      'profile-orcid',
      'post-310',
      'posts-all',
    ]) {
      await tapKey(tester, key);
    }
    await tester.ensureVisible(byKey('profile-more'));
    await tapKey(tester, 'profile-more');
    await tester.tap(byKey('profile-menu-share'));
    await tester.pumpAndSettle();
    // The older page is for administrators only.
    await tapKey(tester, 'profile-more');
    expect(byKey('profile-menu-details'), findsNothing);
    expect(links.calls, [
      'photo',
      'chat 71',
      'followers',
      'following',
      'posts',
      'points',
      'patients',
      'url https://orcid.org/0000-0002-1825-0097',
      'post 310',
      'posts',
      'share https://egyakin.com/doctors/mona-fathy',
    ]);
  });

  testWidgets('unfollow and follow again, with the server’s number', (
    tester,
  ) async {
    api.followers = 17;
    await pumpProfile(tester, _page(api, links));
    expect(find.text('18'), findsOneWidget);
    await tapKey(tester, 'following-button');
    expect(byKey('follow-button'), findsOneWidget);
    expect(find.text('17'), findsOneWidget);
    api.followers = 18;
    await tapKey(tester, 'follow-button');
    expect(byKey('following-button'), findsOneWidget);
    expect(find.text('18'), findsOneWidget);
    expect(api.calls, ['profile 71', 'unfollow 71', 'follow 71']);
  });

  testWidgets('a refused follow goes back', (tester) async {
    api
      ..saveError = httpError(500)
      ..hold = Completer<void>();
    await pumpProfile(tester, _page(api, links));
    await tester.tap(byKey('following-button'));
    await tester.pump();
    expect(byKey('follow-button'), findsOneWidget, reason: 'at once');
    api.hold!.complete();
    await tester.pumpAndSettle();
    expect(byKey('following-button'), findsOneWidget);
    expect(find.text("Couldn't save. Try again."), findsOneWidget);
    expect(find.text('18'), findsOneWidget);
  });

  testWidgets('a follow made on another screen shows here once', (
    tester,
  ) async {
    await pumpProfile(tester, _page(api, links));
    FollowChanges.add(71, following: false);
    await tester.pumpAndSettle();
    expect(byKey('follow-button'), findsOneWidget);
    expect(find.text('17'), findsOneWidget);
    FollowChanges.add(71, following: false);
    FollowChanges.add(5, following: true);
    await tester.pumpAndSettle();
    expect(find.text('17'), findsOneWidget);
  });

  testWidgets('no follow button where following is not allowed', (
    tester,
  ) async {
    api.theirs = profileFrom('doctor-profile.json', (data) {
      data['follow'] = {
        'is_following': false,
        'follows_me': true,
        'can_follow': false,
      };
    });
    await pumpProfile(tester, _page(api, links));
    expect(byKey('follow-button'), findsNothing);
    expect(byKey('following-button'), findsNothing);
    expect(byKey('profile-message'), findsOneWidget);
    expect(find.text('Follows you'), findsOneWidget);
  });

  testWidgets('an older server opens the older screen', (tester) async {
    api.readError = unknownAddress;
    await pumpProfile(
      tester,
      _page(api, links, olderScreen: (_) => const Text('older screen')),
    );
    expect(find.text('older screen'), findsOneWidget);
  });

  testWidgets('not found, offline and trying again', (tester) async {
    api.readError = httpError(404);
    await pumpProfile(
      tester,
      _page(api, links, olderScreen: (_) => const Text('older screen')),
    );
    expect(find.text('This doctor was not found'), findsOneWidget);
    expect(byKey('profile-retry'), findsNothing);
    expect(find.text('older screen'), findsNothing);

    api.readError = const PatientApiException(PatientApiFailure.offline);
    await pumpProfile(
      tester,
      KeyedSubtree(key: UniqueKey(), child: _page(api, links)),
    );
    expect(find.text('No internet connection'), findsOneWidget);
    api.readError = null;
    await tapKey(tester, 'profile-retry');
    expect(byKey('profile-header'), findsOneWidget);
  });

  testWidgets('opens at the achievements when asked', (tester) async {
    await pumpProfile(
      tester,
      _page(api, links, openAt: ProfileSection.achievements),
    );
    final top = tester.getTopLeft(byKey('section-achievements')).dy;
    expect(top, lessThan(_phone.height));
    expect(tester.getTopLeft(byKey('profile-header')).dy, lessThan(0));
  });

  group('editing', () {
    testWidgets('the headline', (tester) async {
      await pumpProfile(tester, _page(api, links, mine: true));
      await tapKey(tester, 'edit-headline');
      await tester.enterText(find.byType(TextField), 'Transplant lead');
      api.mine = profileFrom('doctor-profile-mine.json', (data) {
        (data['header'] as Map)['headline'] = 'Transplant lead';
      });
      await tapKey(tester, 'profile-save');
      expect(byKey('profile-save'), findsNothing);
      expect(find.text('Transplant lead'), findsOneWidget);
      expect(api.calls.last, 'save {headline: Transplant lead}');
    });

    testWidgets('about can be cleared', (tester) async {
      await pumpProfile(tester, _page(api, links, mine: true));
      await tapKey(tester, 'edit-about');
      await tester.enterText(find.byType(TextField), '');
      await tapKey(tester, 'profile-save');
      expect(api.calls.last, 'save {about: }');
    });

    testWidgets('a failed save keeps the text and says why', (tester) async {
      await pumpProfile(tester, _page(api, links, mine: true));
      await tapKey(tester, 'edit-headline');
      await tester.enterText(find.byType(TextField), 'Text');
      api.saveError = httpError(422, const {
        'value': false,
        'message': 'Invalid',
        'errors': {
          'headline': ['Too long for a headline.'],
        },
      });
      await tapKey(tester, 'profile-save');
      expect(find.text('Too long for a headline.'), findsOneWidget);
      expect(find.text('Text'), findsOneWidget);
    });

    testWidgets('leaving unsaved text asks first', (tester) async {
      await pumpProfile(tester, _page(api, links, mine: true));
      await tapKey(tester, 'edit-headline');
      await tester.enterText(find.byType(TextField), 'Text');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(byKey('nl-question'), findsOneWidget);
      await tapKey(tester, 'nl-question-no');
      expect(find.text('Text'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tapKey(tester, 'nl-question-yes');
      expect(byKey('profile-save'), findsNothing);
      expect(api.calls, ['mine']);
    });

    testWidgets('a new job needs a title and a place', (tester) async {
      await pumpProfile(tester, _page(api, links, mine: true));
      await tapKey(tester, 'edit-positions');
      await tapKey(tester, 'profile-save');
      expect(find.text('Still needed: Job title, Workplace'), findsOneWidget);
      expect(api.calls, ['mine']);
      expect(byKey('profile-delete'), findsNothing);
      await tester.enterText(byKey('position-title'), 'Resident');
      await tester.enterText(byKey('position-place'), 'Kasr Al Ainy');
      await tapKey(tester, 'position-current');
      await tester.enterText(byKey('position-from'), '2015');
      await tester.enterText(byKey('position-to'), '2012');
      await tapKey(tester, 'profile-save');
      expect(find.text('It ends before it starts'), findsOneWidget);
      await tester.enterText(byKey('position-to'), '2018');
      await tapKey(tester, 'profile-save');
      expect(
        api.calls.last,
        'position null {"title":"Resident","organisation":"Kasr Al Ainy",'
        '"center_id":null,"from_year":2015,"to_year":2018,"current":false}',
      );
    });

    testWidgets('an edited job keeps its center until the place is typed', (
      tester,
    ) async {
      await pumpProfile(tester, _page(api, links, mine: true));
      await tapKey(tester, 'position-5');
      await tester.enterText(byKey('position-title'), 'Professor');
      await tapKey(tester, 'profile-save');
      expect(
        api.calls.last,
        'position 5 {"title":"Professor","organisation":null,"center_id":3,'
        '"from_year":2018,"to_year":null,"current":true}',
      );
      await tapKey(tester, 'position-5');
      await tester.enterText(byKey('position-place'), 'Another place');
      await tapKey(tester, 'profile-save');
      expect(api.calls.last, contains('"organisation":"Another place"'));
      expect(api.calls.last, contains('"center_id":null'));
    });

    testWidgets('a degree is deleted only after a yes', (tester) async {
      await pumpProfile(tester, _page(api, links, mine: true));
      await tapKey(tester, 'education-8');
      await tapKey(tester, 'profile-delete');
      await tapKey(tester, 'nl-question-no');
      expect(api.calls, ['mine']);
      await tapKey(tester, 'profile-delete');
      await tapKey(tester, 'nl-question-yes');
      expect(api.calls.last, 'delete education 8');
      expect(byKey('profile-save'), findsNothing);
    });

    testWidgets('interests: search, pick, and stop at the limit', (
      tester,
    ) async {
      api.choices = const ProfileOptions(
        interests: [
          ProfileLabel(
            key: 'peritoneal_dialysis',
            label: 'Peritoneal dialysis',
            labelAr: 'الغسيل البريتوني',
          ),
          ProfileLabel(key: 'aki', label: 'Acute kidney injury'),
          ProfileLabel(key: 'stones', label: 'Kidney stones'),
        ],
        interestsLimit: 2,
      );
      await pumpProfile(tester, _page(api, links, mine: true));
      await tapKey(tester, 'edit-interests');
      expect(find.text('1 of 2 chosen'), findsOneWidget);
      await tester.enterText(byKey('interests-search'), 'acute');
      await tester.pumpAndSettle();
      expect(byKey('pick-stones'), findsNothing);
      // Filled in the very next frame, not faded in.
      await tester.tap(byKey('pick-aki'));
      await tester.pump();
      final chip = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: byKey('pick-aki'),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect((chip.decoration as BoxDecoration).gradient, isNotNull);
      expect(find.text('2 of 2 chosen'), findsOneWidget);
      await tester.pumpAndSettle();
      await tester.enterText(byKey('interests-search'), '');
      await tester.pumpAndSettle();
      await tapKey(tester, 'pick-stones');
      expect(find.text('2 of 2 chosen'), findsOneWidget, reason: 'full');
      await tapKey(tester, 'profile-save');
      expect(api.calls.last, 'save {interests: [peritoneal_dialysis, aki]}');
    });

    testWidgets('interests: a pull down at the top closes the sheet', (
      tester,
    ) async {
      api.choices = ProfileOptions(
        interests: [
          for (var i = 0; i < 40; i++)
            ProfileLabel(key: 'field-$i', label: 'A field of work, number $i'),
        ],
        interestsLimit: 15,
      );
      await pumpProfile(tester, _page(api, links, mine: true));
      final list = find.ancestor(
        of: byKey('pick-field-0'),
        matching: find.byType(SingleChildScrollView),
      );
      final save = byKey('profile-save');
      Future<void> pull(double by) async {
        await tester.timedDrag(
          list.first,
          Offset(0, by),
          const Duration(milliseconds: 800),
        );
        await tester.pumpAndSettle();
      }

      await tapKey(tester, 'edit-interests');
      final top = tester.getTopLeft(byKey('interests-search')).dy;

      // The sheet follows the finger, and a short pull puts it back.
      final finger = await tester.startGesture(tester.getCenter(list.first));
      await finger.moveBy(const Offset(0, 30));
      await finger.moveBy(const Offset(0, 40));
      await tester.pump();
      expect(tester.getTopLeft(byKey('interests-search')).dy, greaterThan(top));
      await tester.pump(const Duration(seconds: 1));
      await finger.up();
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(byKey('interests-search')).dy, top);

      // Away from the top it only scrolls the list.
      await pull(-300);
      await pull(150);
      expect(tester.getTopLeft(byKey('interests-search')).dy, top);
      await pull(150);

      // A changed choice is asked about first.
      await tapKey(tester, 'pick-field-0');
      await pull(400);
      expect(byKey('nl-question-no'), findsOneWidget);
      await tapKey(tester, 'nl-question-no');
      expect(save, findsOneWidget);
      expect(tester.getTopLeft(byKey('interests-search')).dy, top);
      await tapKey(tester, 'pick-field-0');

      await pull(400);
      expect(byKey('nl-question-no'), findsNothing);
      expect(save, findsNothing);
    });

    testWidgets('the photo and the account details read my profile again', (
      tester,
    ) async {
      await pumpProfile(tester, _page(api, links, mine: true));
      await tapKey(tester, 'profile-change-photo');
      await tapKey(tester, 'profile-account');
      await tapKey(tester, 'complete-photo');
      expect(links.calls, ['change photo', 'account', 'change photo']);
      expect(api.calls, ['mine', 'mine', 'mine', 'mine']);
    });

    for (final (key, opened) in [
      ('headline', 'Headline'),
      ('about', 'About the doctor'),
      ('positions', 'Add a job'),
      ('education', 'Add education'),
      ('interests', 'Interests'),
    ]) {
      testWidgets('the missing $key opens what fills it', (tester) async {
        api.mine = profileFrom('doctor-profile-mine.json', (data) {
          (data['completeness'] as Map)['next'] = {'key': key, 'label': key};
        });
        await pumpProfile(tester, _page(api, links, mine: true));
        await tapKey(tester, 'complete-$key');
        expect(byKey('profile-save'), findsOneWidget);
        expect(find.text(opened), findsWidgets);
      });
    }

    testWidgets('a missing card is uploaded, unless one is being checked', (
      tester,
    ) async {
      api.mine = profileFrom('doctor-profile-mine.json', (data) {
        (data['completeness'] as Map)['next'] = {
          'key': 'verified_card',
          'label': 'Verify',
        };
      });
      await pumpProfile(tester, _page(api, links, mine: true));
      await tapKey(tester, 'complete-verified_card');
      expect(links.calls, ['card']);

      final waiting = _Links(
        homeData: const HomeModelResponse(isSyndicateCardRequired: 'Pending'),
      );
      await pumpProfile(
        tester,
        KeyedSubtree(key: UniqueKey(), child: _page(api, waiting, mine: true)),
      );
      await tapKey(tester, 'complete-verified_card');
      expect(waiting.calls, isEmpty);
      expect(
        find.text('The Syndicate card is being processed for verification.'),
        findsOneWidget,
      );
    });
  });

  group('who sees my profile', () {
    Future<void> open(WidgetTester tester, {Size size = _phone}) async {
      await pumpProfile(tester, _page(api, links, mine: true), size: size);
      await tapKey(tester, 'profile-visibility');
    }

    bool isOn(WidgetTester tester, String key) =>
        tester.widget<Switch>(byKey(key)).value;

    testWidgets('its cards are side by side on a wide window', (tester) async {
      await open(tester, size: _desktop);
      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(byKey('visibility-sections')).dx,
        greaterThan(tester.getTopRight(byKey('visibility-public')).dx),
      );
    });

    testWidgets('the public page can be looked at before it is turned on', (
      tester,
    ) async {
      await open(tester);
      await tapKey(tester, 'visibility-preview');
      expect(links.calls.last, startsWith('url https://'));
      expect(links.calls.last, contains('/doctors/preview/'));
    });

    testWidgets('a part is hidden and shown one at a time', (tester) async {
      await open(tester);
      expect(isOn(tester, 'visibility-research-switch'), isFalse);
      expect(isOn(tester, 'visibility-posts-switch'), isTrue);
      expect(
        find.text('In the app only, never on the public page'),
        findsOneWidget,
      );
      api.hold = Completer<void>();
      await tester.tap(byKey('visibility-posts-switch'));
      await tester.pump();
      expect(isOn(tester, 'visibility-posts-switch'), isFalse);
      expect(
        tester.widget<Switch>(byKey('visibility-research-switch')).onChanged,
        isNull,
        reason: 'one save at a time',
      );
      api.mine = profileFrom('doctor-profile-mine.json', (data) {
        ((data['settings'] as Map)['privacy'] as Map)['posts'] = 'nobody';
      });
      api.hold!.complete();
      await tester.pumpAndSettle();
      expect(isOn(tester, 'visibility-posts-switch'), isFalse);
      expect(api.calls.last, 'save {shown: {posts: false}}');
    });

    testWidgets('the public page can be shared, opened and turned off', (
      tester,
    ) async {
      await open(tester, size: _desktop);
      await tapKey(tester, 'visibility-url');
      await tapKey(tester, 'visibility-share');
      expect(links.calls, [
        'url https://egyakin.com/doctors/mona-fathy',
        'share https://egyakin.com/doctors/mona-fathy',
      ]);
      api.mine = profileFrom('doctor-profile-mine.json', (data) {
        data['public_url'] = null;
        (data['settings'] as Map)
          ..['public_profile'] = false
          ..['public_url'] = null;
      });
      await tapKey(tester, 'visibility-public-switch');
      expect(api.calls.last, 'save {public: false}');
      expect(byKey('visibility-url'), findsNothing);
      expect(isOn(tester, 'visibility-public-switch'), isFalse);
    });

    testWidgets('a refused public page goes back and says why', (tester) async {
      api.mine = profileFrom('doctor-profile-mine.json', (data) {
        (data['settings'] as Map)
          ..['public_profile'] = false
          ..['public_url'] = null;
      });
      await open(tester);
      final refusal = contract('doctor-profile-card-needed.json');
      api.saveError = httpError(422, refusal);
      await tapKey(tester, 'visibility-public-switch');
      expect(isOn(tester, 'visibility-public-switch'), isFalse);
      expect(find.text(refusal['message'] as String), findsOneWidget);
    });

    testWidgets('without a verified card it cannot be turned on', (
      tester,
    ) async {
      api.mine = profileFrom('doctor-profile-mine.json', (data) {
        (data['settings'] as Map)
          ..['public_profile'] = false
          ..['can_publish'] = false
          ..['public_url'] = null;
      });
      await open(tester);
      expect(byKey('visibility-card-needed'), findsOneWidget);
      expect(
        tester.widget<Switch>(byKey('visibility-public-switch')).onChanged,
        isNull,
      );
    });
  });
}
