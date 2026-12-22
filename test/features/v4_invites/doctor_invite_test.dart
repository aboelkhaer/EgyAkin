import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:egy_akin/app/services/deep_link_handler.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_invites/data/doctor_invite.dart';
import 'package:egy_akin/features/v4_invites/data/doctor_invite_link.dart';
import 'package:egy_akin/features/v4_invites/data/my_invite_store.dart';
import 'package:egy_akin/features/v4_invites/presentation/doctor_invite_notice.dart';
import 'package:egy_akin/features/v4_invites/presentation/invite_colleague_card.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../v4_mentions/mention_fakes.dart';

Object? _contract(String name) => jsonDecode(
  File('test/fixtures/api/v4/contract/$name.json').readAsStringSync(),
);

void main() {
  late FakeInviteApi api;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PatientApiSwitch.apply(4);
    api = FakeInviteApi();
  });
  tearDown(() => PatientApiSwitch.apply(3));

  test('the answers are read', () {
    final plain = DoctorInvite.fromResponse(_contract('doctor-invite'))!;
    expect(plain.text, contains(plain.url));
    expect((plain.joined, plain.verified, plain.points), (3, 1, null));
    final points = DoctorInvite.fromResponse(
      _contract('doctor-invite-with-points'),
    )!.points!;
    expect((points.perColleague, points.monthlyCap), (2, 10));
    final doctor = DoctorInviter.fromResponse(
      _contract('doctor-invite-preview'),
    )!;
    expect(doctor.name, 'Dr. Mona Fathy');
    expect(doctor.verified, isTrue);
    expect(DoctorInvite.fromResponse({'data': null}), isNull);
    expect(DoctorInviter.fromResponse('x'), isNull);
  });

  group('an opened link', () {
    test('a dr- token is kept apart from consultation invites', () async {
      for (final link in [
        'https://api.egyakin.com/invite/dr-8fKq',
        'egyakin://invite/dr-8fKq',
      ]) {
        final token = DeepLinkHandler.extractInviteToken(Uri.parse(link))!;
        await DeepLinkHandler().storePendingInviteToken(token);
        expect(await DoctorInviteLink.pending(), 'dr-8fKq');
        expect(await DeepLinkHandler().getPendingInviteToken(), isNull);
        await DoctorInviteLink.clear();
      }
      await DeepLinkHandler().storePendingInviteToken('8fKq');
      expect(await DeepLinkHandler().getPendingInviteToken(), '8fKq');
      expect(await DoctorInviteLink.pending(), isNull);
    });

    test('after sign-in the server is told once', () async {
      expect(await DoctorInviteLink.accept(api), isNull);
      expect(api.accepted, isEmpty);
      await DoctorInviteLink.store('dr-1');
      expect(await DoctorInviteLink.accept(api), contains('Mona Fathy'));
      expect(await DoctorInviteLink.accept(api), isNull);
      expect(api.accepted, ['dr-1']);
    });

    test('one that is not for this account goes quietly', () async {
      for (final failure in [
        PatientApiFailure.duplicate,
        PatientApiFailure.notFound,
      ]) {
        await DoctorInviteLink.store('dr-1');
        api.failure = failure;
        expect(await DoctorInviteLink.accept(api), isNull);
        expect(await DoctorInviteLink.pending(), isNull);
      }
    });

    test('without a connection it waits for the next start', () async {
      await DoctorInviteLink.store('dr-1');
      api.failure = PatientApiFailure.offline;
      expect(await DoctorInviteLink.accept(api), isNull);
      expect(await DoctorInviteLink.pending(), 'dr-1');
    });
  });

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    bool rtl = false,
  }) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeBloc()),
          BlocProvider(create: (_) => LocalizationBloc()),
        ],
        child: MaterialApp(
          home: Directionality(
            textDirection: rtl ? ui.TextDirection.rtl : ui.TextDirection.ltr,
            child: NewLookTheme(
              child: Scaffold(body: Column(children: [child])),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  group('sign-up notice', () {
    testWidgets('shows who sent the invite', (tester) async {
      await pump(tester, DoctorInviteNotice(api: api, token: 'dr-1'));
      expect(find.text('Dr. Mona Fathy'), findsOneWidget);
      expect(api.previewed, ['dr-1']);
    });

    testWidgets('an unknown link shows nothing and is dropped; an outage '
        'keeps it', (tester) async {
      var dropped = 0;
      for (final (failure, times) in [
        (PatientApiFailure.offline, 0),
        (PatientApiFailure.notFound, 1),
      ]) {
        api.failure = failure;
        await pump(
          tester,
          DoctorInviteNotice(
            key: ValueKey(failure),
            api: api,
            token: 'dr-1',
            onNotFound: () => dropped++,
          ),
        );
        expect(find.byKey(const ValueKey('doctor-invite')), findsNothing);
        expect(dropped, times);
      }
    });
  });

  group('invite card', () {
    testWidgets('shares the words, copies the link, counts who joined', (
      tester,
    ) async {
      final shared = <String>[];
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      await pump(
        tester,
        InviteColleagueCard(
          store: MyInviteStore(api),
          share: (text, _) async => shared.add(text),
        ),
        rtl: true,
      );
      expect(find.text('3 joined · 1 verified'), findsOneWidget);
      expect(find.byKey(const ValueKey('invite-points')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('invite-share')));
      await tester.tap(find.byKey(const ValueKey('invite-copy')));
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(shared, [api.invite.text]);
      expect(copied, api.invite.url);
    });

    testWidgets('points are named only while they are on', (tester) async {
      api.invite = DoctorInvite.fromResponse(
        _contract('doctor-invite-with-points'),
      )!;
      await pump(tester, InviteColleagueCard(store: MyInviteStore(api)));
      expect(find.textContaining('This month: 1 of 10.'), findsOneWidget);
    });

    testWidgets('nothing on an older server, asked only once', (tester) async {
      api.failure = PatientApiFailure.notFound;
      final store = MyInviteStore(api);
      for (final key in ['a', 'b']) {
        await pump(
          tester,
          InviteColleagueCard(
            key: ValueKey(key),
            store: store,
            padding: const EdgeInsets.all(20),
          ),
        );
        expect(tester.getSize(find.byType(InviteColleagueCard)).height, 0);
      }
      expect(api.mineCalls, 1);
    });
  });
}
