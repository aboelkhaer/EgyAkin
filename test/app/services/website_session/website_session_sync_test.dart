import 'package:egy_akin/app/services/website_session/website_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const signedOut = WebsiteStatus(signedIn: false);
  const siteAs7 = WebsiteStatus(signedIn: true, userId: 7);

  WebSessionAction decide(bool hasToken, int? appUserId, WebsiteStatus? site) =>
      decideWebSessionSync(
        hasAppToken: hasToken,
        appUserId: appUserId,
        site: site,
      );

  group('decideWebSessionSync', () {
    test('no app account takes the website account', () {
      expect(decide(false, null, siteAs7), WebSessionAction.adopt);
    });

    test('nobody signed in anywhere changes nothing', () {
      expect(decide(false, null, signedOut), WebSessionAction.keep);
    });

    test('the same member on both sides changes nothing', () {
      expect(decide(true, 7, siteAs7), WebSessionAction.keep);
    });

    test('the website signed in as somebody else since: follow it', () {
      expect(decide(true, 3, siteAs7), WebSessionAction.switchToSite);
    });

    test('a signed-out website is resumed, or ends the app if the member '
        'signed out there', () {
      expect(decide(true, 7, signedOut), WebSessionAction.resume);
    });

    test('an unknown app account is never switched away', () {
      expect(decide(true, null, siteAs7), WebSessionAction.keep);
      expect(
        decide(true, 7, const WebsiteStatus(signedIn: true)),
        WebSessionAction.keep,
      );
    });

    test('no answer from the website changes nothing', () {
      expect(decide(true, 7, null), WebSessionAction.keep);
      expect(decide(false, null, null), WebSessionAction.keep);
    });
  });

  group('WebsiteStatus.fromJson', () {
    test('reads both states', () {
      final signedIn = WebsiteStatus.fromJson({
        'signed_in': true,
        'user_id': 12,
      })!;
      expect(signedIn.signedIn, isTrue);
      expect(signedIn.userId, 12);
      final guest = WebsiteStatus.fromJson({
        'signed_in': false,
        'user_id': null,
      })!;
      expect(guest.signedIn, isFalse);
      expect(guest.userId, isNull);
    });

    test('rejects anything else', () {
      expect(WebsiteStatus.fromJson('<html>'), isNull);
      expect(WebsiteStatus.fromJson({'user_id': 1}), isNull);
      expect(WebsiteStatus.fromJson(null), isNull);
    });
  });

  group('on phones (not web)', () {
    test('the website is never asked and nothing changes', () async {
      expect(await fetchWebsiteStatus(), isNull);
      expect(await fetchWebsiteSession(), isNull);
      expect(await resumeWebsiteSession('1|token'), WebsiteResume.failed);
      await linkWebsiteSession('1|token');
      await endWebsiteSession(userId: 1);
    });
  });
}
