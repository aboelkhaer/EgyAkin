import 'package:egy_akin/exports.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/account_deletion/data/account_deletion_api.dart';
import 'package:egy_akin/features/account_deletion/data/apple_reauth.dart';
import 'package:egy_akin/features/account_deletion/presentation/delete_account_page.dart';
import 'package:egy_akin/features/v4_case_team/data/case_team_api.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import '../community_moderation/moderation_harness.dart';

class _Api implements AccountDeletionApi {
  _Api({this.needsPassword = true, this.apple = false});

  final bool needsPassword;
  final bool apple;
  PatientApiException? previewError;
  PatientApiException? deleteError;
  final sent = <(String?, String?)>[];
  String? handoverTo;

  @override
  Future<AccountDeletionPreview> preview() async {
    final error = previewError;
    if (error != null) throw error;
    return AccountDeletionPreview.fromResponse({
      'value': true,
      'data': {
        'removed': {
          'posts': 3,
          'post_comments': 0,
          'chat_messages': 40,
          'new_key': 9,
        },
        'kept': {'patients': 12, 'answers': 830},
        'needs_password': needsPassword,
        'apple_sign_in': apple,
      },
    });
  }

  @override
  Future<void> delete({
    String? password,
    AppleCode? apple,
    String? handoverTo,
  }) async {
    this.handoverTo = handoverTo;
    sent.add((password, apple?.code));
    final error = deleteError;
    if (error != null) throw error;
  }
}

final _button = find.byKey(const ValueKey('delete-account-button'));
final _box = find.descendant(
  of: find.byKey(const ValueKey('delete-account-understood')),
  matching: find.byType(InkWell),
);

void main() {
  final left = <bool>[];
  var prepared = 0;

  Future<void> pump(
    WidgetTester tester,
    _Api api, {
    Future<AppleCode?> Function()? askApple,
  }) async {
    left.clear();
    prepared = 0;
    await pumpPhone(
      tester,
      NewLookTheme(
        child: DeleteAccountPage(
          api: api,
          askApple: askApple ?? () async => fail('Apple was asked'),
          prepareApple: () async => prepared++,
          onLeave: ({required deleted}) async => left.add(deleted),
          findDoctors: (_) async => const [
            CaseColleague(id: '7', name: 'Mona Samir', specialty: 'ICU'),
          ],
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    // Not pumpAndSettle: the button spins until the sign-in page opens.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('shows what goes and stays; needs the password and the tick', (
    tester,
  ) async {
    final api = _Api();
    await pump(tester, api);
    expect(prepared, 0);
    expect(find.text(AppStrings.deletionPosts), findsOneWidget);
    expect(find.text('40'), findsOneWidget);
    expect(find.text('830'), findsOneWidget);
    expect(find.text(AppStrings.deletionPostComments), findsNothing);
    expect(find.text('9'), findsNothing);

    // Off until both are given, and it says which one is left.
    expect(
      find.text('Still needed: Password, Your confirmation'),
      findsOneWidget,
    );
    await tap(tester, _button);
    await tester.enterText(find.byType(TextFormField), 'secret');
    await tester.pump();
    expect(find.text('Still needed: Your confirmation'), findsOneWidget);
    await tap(tester, _button);
    expect(api.sent, isEmpty);

    await tap(tester, _box);
    expect(find.textContaining('Still needed').hitTestable(), findsNothing);
    await tap(tester, _button);
    expect(api.sent, [('secret', null)]);
    expect(left, [true]);
  });

  testWidgets('a refusal keeps the doctor here with the reason', (
    tester,
  ) async {
    final api = _Api()
      ..deleteError = const PatientApiException(
        PatientApiFailure.invalid,
        message: 'The given data was invalid.',
        errors: {
          'password': ['Wrong password.'],
        },
      );
    await pump(tester, api);
    await tester.enterText(find.byType(TextFormField), 'nope');
    await tap(tester, _box);
    await tap(tester, _button);
    expect(find.text('Wrong password.'), findsOneWidget);
    api.deleteError = const PatientApiException(PatientApiFailure.throttled);
    await tap(tester, _button);
    expect(find.text(AppStrings.deleteAccountTooMany), findsOneWidget);
    expect(left, isEmpty);
    api.deleteError = null;
    await tap(tester, _button);
    expect(left, [true]);
  });

  testWidgets('Apple: a fresh code goes along, closing its window stops', (
    tester,
  ) async {
    final api = _Api(needsPassword: false, apple: true);
    var cancel = true;
    await pump(
      tester,
      api,
      askApple: () async => cancel
          ? throw const AppleReauthCancelled()
          : const AppleCode(code: 'c1', clientId: 'app'),
    );
    expect(find.byType(TextFormField), findsNothing);
    expect(prepared, 1, reason: 'Apple is ready before the tap');
    await tap(tester, _box);
    await tap(tester, _button);
    expect(api.sent, isEmpty);
    expect(left, isEmpty);
    cancel = false;
    await tap(tester, _button);
    expect(api.sent, [(null, 'c1')]);
    expect(left, [true]);
  });

  testWidgets('the cases go to a colleague only when one is chosen', (
    tester,
  ) async {
    final api = _Api(needsPassword: false)
      ..deleteError = const PatientApiException(PatientApiFailure.offline);
    await pump(tester, api);
    expect(find.textContaining('stay with no doctor'), findsOneWidget);

    await tap(tester, find.byKey(const ValueKey('delete-account-colleague')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('colleague-search')),
        matching: find.byType(EditableText),
      ),
      'Mona',
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tester.tap(find.byKey(const ValueKey('colleague-pick-7')));
    await tester.pumpAndSettle();
    expect(find.text('All your cases go to Mona Samir.'), findsOneWidget);

    await tap(tester, _box);
    await tap(tester, _button);
    expect(api.handoverTo, '7');

    // Changed their mind: nobody gets them.
    await tap(
      tester,
      find.byKey(const ValueKey('delete-account-no-colleague')),
    );
    await tap(tester, _button);
    expect(api.handoverTo, isNull);
  });

  testWidgets('a session the server no longer knows goes to sign-in', (
    tester,
  ) async {
    final api = _Api(needsPassword: false)
      ..deleteError = const PatientApiException(PatientApiFailure.signedOut);
    await pump(tester, api);
    await tap(tester, _box);
    await tap(tester, _button);
    expect(left, [false]);
  });

  testWidgets('offline: nothing to confirm until the numbers are in', (
    tester,
  ) async {
    final api = _Api()
      ..previewError = const PatientApiException(PatientApiFailure.offline);
    await pump(tester, api);
    expect(find.text(AppStrings.noInternetConnection), findsOneWidget);
    expect(_button, findsNothing);
    api.previewError = null;
    await tap(tester, find.byKey(const ValueKey('delete-account-retry')));
    expect(_button, findsOneWidget);
  });

  test('an answer without the fields is an error, not an empty form', () {
    expect(
      () => AccountDeletionPreview.fromResponse({'data': {}}),
      throwsA(isA<PatientApiException>()),
    );
  });
}
