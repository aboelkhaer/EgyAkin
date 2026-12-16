import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<SharedPreferences> settle() async {
    await Future<void>.delayed(Duration.zero);
    return SharedPreferences.getInstance();
  }

  test('a post link keeps working with a tracking query', () async {
    final route = RouteGenerator.getInitialRoute('/post/46?fbclid=abc');
    expect(RouteLayout.nameOf(route), '/post/46');
    expect((await settle()).getString('pending_post_id'), '46');
  });

  test('an invite token does not swallow the query', () async {
    final route = RouteGenerator.getInitialRoute('/invite/tok123?utm_source=wa');
    expect(RouteLayout.nameOf(route), '/invite/tok123');
    expect((await settle()).getString('pending_invite_token'), 'tok123');
  });

  test('any other page opens splash', () {
    expect(
      RouteLayout.nameOf(RouteGenerator.getInitialRoute('/home?x=1')),
      AppRoutes.splash,
    );
  });
}
