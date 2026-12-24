import 'package:egy_akin/features/web_tools/web_tool_navigation.dart';
import 'package:flutter_test/flutter_test.dart';

WebToolNavigation _go(String url, {bool main = true, bool ios = false}) =>
    webToolNavigation(
      Uri.parse(url),
      tool: Uri.parse('https://egyakin.com/tools/enter?code=abc&inapp=1'),
      isMainFrame: main,
      isIOS: ios,
    );

void main() {
  test("the tool's own pages stay, with what they load inside", () {
    for (final url in [
      'https://egyakin.com/tools/enter?code=abc&inapp=1',
      'https://egyakin.com/tools/my-cases-due?inapp=1',
      'https://egyakin.com/tools',
      'about:blank',
      'blob:https://egyakin.com/1',
    ]) {
      expect(_go(url), WebToolNavigation.stay, reason: url);
    }
    expect(
      _go('https://www.youtube-nocookie.com/embed/1', main: false),
      WebToolNavigation.stay,
    );
  });

  test('everything else opens outside the app', () {
    for (final url in [
      'https://egyakin.com/',
      'https://egyakin.com/toolsets',
      'https://egyakin.com/tools/../account',
      'https://egyakin.com.evil.test/tools/x',
      'https://pubmed.ncbi.nlm.nih.gov/1',
      'mailto:a@example.com',
    ]) {
      expect(_go(url), WebToolNavigation.external, reason: url);
    }
  });

  test('app links go to the app; unknown schemes go nowhere', () {
    expect(_go('egyakin://patient/45'), WebToolNavigation.appLink);
    expect(_go('javascript:void(0)'), WebToolNavigation.block);
    expect(_go('intent://x#Intent;end'), WebToolNavigation.block);
  });

  test('Google Play never opens on iOS', () {
    for (final url in [
      'https://play.google.com/store/apps/details?id=x',
      'http://PLAY.google.com/store',
      'market://details?id=x',
      'intent://play.google.com/store#Intent;end',
    ]) {
      expect(_go(url, ios: true), WebToolNavigation.block, reason: url);
      expect(_go(url, ios: true, main: false), WebToolNavigation.block);
    }
    expect(
      _go('https://play.google.com/store/apps/details?id=x'),
      WebToolNavigation.external,
    );
    expect(_go('market://details?id=x'), WebToolNavigation.external);
  });

  test('the trail knows when there is a page to go back to', () {
    final trail = WebToolTrail();
    expect(trail.canGoBack, isFalse);
    trail.loaded('https://egyakin.com/tools/calculators');
    trail.loaded('https://egyakin.com/tools/calculators');
    expect(trail.canGoBack, isFalse);
    trail.loaded('https://egyakin.com/tools/calculators/meld');
    expect(trail.canGoBack, isTrue);
    // Back at the list.
    trail.loaded('https://egyakin.com/tools/calculators');
    expect(trail.canGoBack, isFalse);
    expect(trail.current, 'https://egyakin.com/tools/calculators');
  });

  test('another page is one with another path, not a filter or a file', () {
    const list = 'https://egyakin.com/tools/calculators';
    expect(isOtherToolPage(list, '$list/meld'), isTrue);
    expect(isOtherToolPage(list, '$list?q=liver'), isFalse);
    expect(isOtherToolPage(list, '$list#top'), isFalse);
    expect(isOtherToolPage(list, '$list/compare.csv'), isFalse);
    expect(isOtherToolPage(list, 'mailto:a@example.com'), isFalse);
    // The first page: the hand-off's skeleton covers it already.
    expect(isOtherToolPage(null, list), isFalse);
  });
}
