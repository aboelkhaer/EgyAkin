import 'package:egy_akin/app/services/deep_link_handler.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_invites/data/consultation_invite_api.dart';
import 'package:egy_akin/features/v4_invites/data/consultation_invite_link.dart';
import 'package:egy_akin/features/v4_invites/presentation/consultation_invite_notice.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../community_moderation/moderation_harness.dart';

class _Api implements ConsultationInviteApi {
  Object answer = 12;
  final accepted = <String>[];

  @override
  Future<ConsultationInvitation> invitation(String token) async {
    final answer = this.answer;
    if (answer is! ConsultationInvitation) throw answer;
    return answer;
  }

  @override
  Future<int> accept(String token) async {
    accepted.add(token);
    final answer = this.answer;
    if (answer is! int) throw answer;
    return answer;
  }
}

void main() {
  late _Api api;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    api = _Api();
  });

  test('the server answer is read', () {
    final open = ConsultationInvitation.fromResponse({
      'data': {
        'state': 'open',
        'inviter': {'name': 'Dr. Mona Fathy', 'workingplace': 'Kasr Al Ainy'},
        'email': 'a@example.test',
      },
    })!;
    expect(open.open, isTrue);
    expect((open.inviterName, open.email), ('Dr. Mona Fathy', 'a@example.test'));
    final used = ConsultationInvitation.fromResponse({
      'data': {'state': 'used', 'message': 'Used already.', 'inviter': null},
    })!;
    expect((used.open, used.message, used.email), (false, 'Used already.', null));
    expect(ConsultationInvitation.fromResponse('x'), isNull);
  });

  group('opened with a signed-in account', () {
    Future<String?> kept() => DeepLinkHandler().getPendingInviteToken();
    setUp(() => DeepLinkHandler().storePendingInviteToken('8fKq'));

    test('joins once and forgets the link', () async {
      expect((await ConsultationInviteLink.accept(api))?.consultationId, 12);
      expect(await ConsultationInviteLink.accept(api), isNull);
      expect(api.accepted, ['8fKq']);
    });

    test('a refusal is said once', () async {
      for (final failure in [
        PatientApiFailure.notFound,
        PatientApiFailure.forbidden,
        PatientApiFailure.duplicate,
      ]) {
        await DeepLinkHandler().storePendingInviteToken('8fKq');
        api.answer = PatientApiException(failure, message: 'Ended.');
        final result = await ConsultationInviteLink.accept(api);
        expect((result?.consultationId, result?.message), (null, 'Ended.'));
        expect(await kept(), isNull);
      }
    });

    test('offline the link waits for the next start', () async {
      api.answer = const PatientApiException(PatientApiFailure.offline);
      expect(await ConsultationInviteLink.accept(api), isNull);
      expect(await kept(), '8fKq');
    });
  });

  group('before sign-in', () {
    Future<void> pump(
      WidgetTester tester, {
      VoidCallback? onEnded,
      VoidCallback? onHaveAccount,
      ValueChanged<ConsultationInvitation>? onOpen,
    }) async {
      await pumpPhone(
        tester,
        NewLookTheme(
          child: Scaffold(
            body: ConsultationInviteNotice(
              api: api,
              token: '8fKq',
              onOpen: onOpen,
              onEnded: onEnded,
              onHaveAccount: onHaveAccount,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('says who invites, and leads a doctor to sign-in', (
      tester,
    ) async {
      api.answer = const ConsultationInvitation(
        open: true,
        inviterName: 'Dr. Mona Fathy',
        email: 'a@example.test',
      );
      String? email;
      var signIn = 0;
      await pump(
        tester,
        onOpen: (i) => email = i.email,
        onEnded: () => fail('it still works'),
        onHaveAccount: () => signIn++,
      );
      expect(
        find.text('Dr. Mona Fathy invited you to give your opinion on a case'),
        findsOneWidget,
      );
      expect(email, 'a@example.test');
      await tester.tap(
        find.byKey(const ValueKey('consultation-invite-sign-in')),
      );
      expect(signIn, 1);
    });

    testWidgets('an ended link says why and is dropped', (tester) async {
      api.answer = const ConsultationInvitation(
        open: false,
        message: 'This invitation has ended.',
      );
      var ended = 0;
      await pump(tester, onEnded: () => ended++, onHaveAccount: () {});
      expect(
        find.text(
          'This invitation has ended. You can still create an account.',
        ),
        findsOneWidget,
      );
      expect(ended, 1);
    });

    testWidgets('offline the link is kept', (tester) async {
      api.answer = const PatientApiException(PatientApiFailure.offline);
      await pump(tester, onEnded: () => fail('not known'));
      expect(
        find.text('You were invited to give your opinion on a case'),
        findsOneWidget,
      );
    });
  });
}
