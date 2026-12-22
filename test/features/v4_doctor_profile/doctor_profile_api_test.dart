import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egy_akin/app/services/dio_factory.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_api.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_models.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import 'profile_harness.dart';

class _Adapter implements HttpClientAdapter {
  final requests = <String>[];
  Object? answer = contract('doctor-profile-mine.json');
  int status = 200;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path.replaceFirst(RegExp(r'^.*/api/v4'), '');
    final query = options.uri.query.isEmpty ? '' : '?${options.uri.query}';
    final body = options.data == null ? '' : ' ${jsonEncode(options.data)}';
    requests.add('${options.method} $path$query$body');
    return ResponseBody.fromString(
      jsonEncode(answer),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Factory extends Fake implements DioFactory {
  _Factory(this.adapter);

  final _Adapter adapter;

  @override
  Future<Dio> getDio() async => Dio()..httpClientAdapter = adapter;
}

void main() {
  group('contract', () {
    test('another doctor’s profile', () {
      final p = profileFrom('doctor-profile.json');
      expect([p.id, p.isMe], [71, false]);
      expect(p.header.fullName, 'Mona Fathy');
      expect(p.header.verified, isTrue);
      expect(p.header.workplaceFor('ar'), 'مستشفى جامعة المنصورة');
      expect(p.header.workplaceFor('en'), 'Mansoura University Hospital');
      expect(p.positions.single.fromYear, 2018);
      expect(p.positions.single.toYear, isNull);
      expect(p.positions.single.current, isTrue);
      expect(p.education.single.institution, 'Mansoura University');
      expect(p.interests.single.labelFor('ar'), 'الغسيل البريتوني');
      expect(p.research!.completenessPct, 86);
      expect([for (final x in p.papers) x.year], [2027, 2024]);
      expect([for (final x in p.papers) x.usedMyCases], [true, false]);
      expect(p.certificates.single.checkUrl, isNull);
      expect(p.achievements.single.name, 'First 10 cases');
      expect(p.recentPosts.single.likes, 4);
      expect(p.recentPosts.single.hasMedia, isFalse);
      expect(p.counts.followers, 18);
      expect(p.follow!.isFollowing, isTrue);
      expect(p.publicUrl, 'https://egyakin.com/doctors/mona-fathy');
      expect([p.settings, p.completeness], [null, null]);
    });

    test('hidden parts arrive empty, not broken', () {
      final p = profileFrom('doctor-profile-hidden.json');
      expect([
        p.about,
        p.research,
        p.orcid,
        p.counts.posts,
      ], everyElement(isNull));
      expect([
        ...p.positions,
        ...p.education,
        ...p.interests,
        ...p.papers,
        ...p.certificates,
        ...p.achievements,
        ...p.recentPosts,
      ], isEmpty);
    });

    test('my profile: settings and what is still missing', () {
      final p = profileFrom('doctor-profile-mine.json');
      expect(p.isMe, isTrue);
      expect(p.follow, isNull);
      expect(p.settings!.publicProfile, isTrue);
      expect(p.settings!.isShown(ProfileSection.research), isFalse);
      expect(p.settings!.isShown(ProfileSection.about), isTrue);
      expect(p.completeness!.percent, 88);
      expect(p.completeness!.missing.single.key, 'photo');
      expect(p.completeness!.missing.single.labelFor('ar'), 'أضف صورتك');
      expect(p.certificates.single.checkUrl, contains('/certificates/'));
      // Every save answers in the same shape.
      expect(profileFrom('doctor-profile-saved.json').isMe, isTrue);
    });

    test('the server’s next step comes first', () {
      final p = profileFrom('doctor-profile-mine.json', (data) {
        final completeness = data['completeness'] as Map<String, dynamic>;
        for (final item in completeness['items'] as List) {
          (item as Map)['done'] = false;
        }
        completeness['next'] = {'key': 'about', 'label': 'Write'};
      });
      final keys = [for (final m in p.completeness!.missing) m.key];
      expect(keys.first, 'about');
      expect(keys.toSet().length, keys.length);
      expect(keys, hasLength(8));
    });

    test('options, lists and a follow', () {
      final o = ProfileOptions.fromResponse(
        contract('doctor-profile-options.json'),
      );
      expect(o.interests.single.key, 'aki');
      expect(
        [for (final s in o.sections) s.key],
        ['research', 'posts', 'leaderboard'],
      );
      expect(o.publicSections, {'research'});
      expect(
        [o.headlineLimit, o.aboutLimit, o.interestsLimit],
        [120, 2000, 15],
      );

      final page = DoctorCardPage.fromResponse(
        contract('doctor-followers.json'),
      );
      expect(page.items.single.isFollowing, isTrue);
      expect(page.meta.hasMore, isFalse);
      expect(
        DoctorCard.listFromResponse(
          contract('doctors-suggested.json'),
        ).single.isFollowing,
        isFalse,
      );
      final followed = FollowResult.fromResponse(
        contract('doctor-followed.json'),
      )!;
      expect(followed.follow.isFollowing, isTrue);
      expect(followed.followers, 19);
    });

    test('a card shows the headline, else the specialty and place', () {
      const card = DoctorCard(
        id: 1,
        fullName: 'A',
        specialty: 'Nephrology',
        workingPlace: 'Cairo',
      );
      expect(card.subtitleFor('en'), 'Nephrology · Cairo');
      expect(const DoctorCard(id: 1, fullName: 'A').subtitleFor('en'), isNull);
    });
  });

  group('requests', () {
    late _Adapter adapter;
    late DioDoctorProfileApi api;

    setUp(() {
      adapter = _Adapter();
      api = DioDoctorProfileApi(_Factory(adapter));
    });

    test('reads', () async {
      await api.profile('71');
      await api.myProfile();
      adapter.answer = contract('doctor-profile-options.json');
      await api.options();
      adapter.answer = contract('doctor-followers.json');
      await api.doctors(FollowList.followers, '71', 2);
      await api.doctors(FollowList.following, '71', 1);
      await api.suggested();
      adapter.answer = {
        'value': true,
        'data': {
          'data': [
            {'id': 9, 'content': 'Hi'},
          ],
          'current_page': 1,
          'last_page': 1,
        },
      };
      final feed = await api.followingFeed(1);
      expect(feed.data!.data!.single.id, 9);
      expect(adapter.requests, [
        'GET /doctors/71/profile',
        'GET /me/profile',
        'GET /me/profile/options',
        'GET /doctors/71/followers?page=2',
        'GET /doctors/71/following?page=1',
        'GET /doctors/suggested',
        'GET /feed/posts?scope=following&page=1',
      ]);
    });

    test(
      'a save sends only what changed; a cleared text is sent empty',
      () async {
        await api.saveProfile(headline: ' Dialysis lead ');
        await api.saveProfile(about: '');
        await api.saveProfile(interests: const []);
        await api.saveProfile(
          shownSections: {ProfileSection.research: false, 'about': true},
        );
        await api.saveProfile(publicProfile: false);
        expect(adapter.requests, [
          'PUT /me/profile {"headline":"Dialysis lead"}',
          'PUT /me/profile {"about":""}',
          'PUT /me/profile {"interests":[]}',
          'PUT /me/profile {"privacy":{"research":"nobody","about":"app"}}',
          'PUT /me/profile {"public_profile":false}',
        ]);
      },
    );

    test('jobs and degrees: every field is sent, cleared ones as null', () async {
      await api.savePosition(
        const PositionDraft(
          title: ' Consultant ',
          centerId: '3',
          fromYear: 2018,
          toYear: 2020,
          current: true,
        ),
      );
      await api.savePosition(
        const PositionDraft(title: 'Resident', organisation: 'Kasr Al Ainy'),
        id: 5,
      );
      await api.deletePosition(5);
      await api.saveEducation(
        const EducationDraft(degree: 'MD', institution: 'Cairo'),
        id: 8,
      );
      await api.deleteEducation(8);
      expect(adapter.requests, [
        'POST /me/positions {"title":"Consultant","organisation":null,'
            '"center_id":3,"from_year":2018,"to_year":null,"current":true}',
        'PUT /me/positions/5 {"title":"Resident",'
            '"organisation":"Kasr Al Ainy","center_id":null,"from_year":null,'
            '"to_year":null,"current":false}',
        'DELETE /me/positions/5',
        'PUT /me/education/8 {"degree":"MD","institution":"Cairo","year":null}',
        'DELETE /me/education/8',
      ]);
    });

    test('follow and unfollow', () async {
      adapter.answer = contract('doctor-followed.json');
      expect((await api.setFollowing('71', true)).followers, 19);
      await api.setFollowing('71', false);
      expect(adapter.requests, [
        'POST /doctors/71/follow',
        'DELETE /doctors/71/follow',
      ]);
    });

    test('an unknown address is not a doctor who was not found', () async {
      adapter
        ..status = 404
        ..answer = {
          'value': false,
          'message': 'x',
          'errors': {'route': 'Not found'},
        };
      await expectLater(
        api.profile('71'),
        throwsA(
          isA<PatientApiException>().having(
            (e) => e.profilesUnsupported,
            'unsupported',
            isTrue,
          ),
        ),
      );
      adapter.answer = {'value': false, 'message': 'Doctor not found'};
      await expectLater(
        api.profile('71'),
        throwsA(
          isA<PatientApiException>().having(
            (e) => e.profilesUnsupported,
            'unsupported',
            isFalse,
          ),
        ),
      );
    });

    test(
      'an answer without a profile is a failure, not an empty one',
      () async {
        adapter.answer = {'value': true, 'data': null};
        await expectLater(api.myProfile(), throwsA(isA<PatientApiException>()));
      },
    );
  });
}
