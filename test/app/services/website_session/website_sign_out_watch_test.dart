import 'package:egy_akin/app/services/website_session/website_session.dart';
import 'package:egy_akin/app/services/website_sign_out_watch.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<({int signOuts, int resumes})> back({
    String? token = 't',
    WebsiteStatus? site = const WebsiteStatus(signedIn: false),
    WebsiteResume answer = WebsiteResume.refused,
    String? tokenAfter = 't',
  }) async {
    var signOuts = 0, resumes = 0, reads = 0;
    final watch = WebsiteSignOutWatch(
      token: () async => reads++ == 0 ? token : tokenAfter,
      signOut: () async => signOuts++,
      status: () async => site,
      resume: (_) async {
        resumes++;
        return answer;
      },
    );
    await watch.check();
    return (signOuts: signOuts, resumes: resumes);
  }

  test('signed out on the website: signs out here', () async {
    expect(await back(), (signOuts: 1, resumes: 1));
  });

  test('a website session that only expired comes back', () async {
    expect(await back(answer: WebsiteResume.resumed), (
      signOuts: 0,
      resumes: 1,
    ));
  });

  test('no answer changes nothing', () async {
    expect(await back(site: null), (signOuts: 0, resumes: 0));
    expect((await back(answer: WebsiteResume.failed)).signOuts, 0);
  });

  test('still signed in there, or nobody here: nothing is sent', () async {
    expect(await back(site: const WebsiteStatus(signedIn: true, userId: 1)), (
      signOuts: 0,
      resumes: 0,
    ));
    expect(await back(token: null), (signOuts: 0, resumes: 0));
  });

  test('a new sign-in meanwhile is left alone', () async {
    expect((await back(tokenAfter: 'new')).signOuts, 0);
  });
}
