import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'selected_language': 'en'});
    await LocalizationService.instance.initialize();
  });

  Future<BuildContext> pumpContext(WidgetTester tester) async {
    late BuildContext captured;
    await tester.pumpWidget(
      BlocProvider<LocalizationBloc>(
        create: (_) => LocalizationBloc(),
        child: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox();
          },
        ),
      ),
    );
    return captured;
  }

  testWidgets('English uses the singular for one unit', (tester) async {
    final context = await pumpContext(tester);
    String ago(Duration d) => TimeAgoService.instance.formatTimeAgo(
      DateTime.now().subtract(d),
      context,
    );
    expect(ago(const Duration(days: 1, hours: 2)), '1 day ago');
    expect(ago(const Duration(days: 3)), '3 days ago');
    expect(ago(const Duration(hours: 1, minutes: 5)), '1 hour ago');
    expect(ago(const Duration(minutes: 1, seconds: 10)), '1 minute ago');
    expect(ago(const Duration(days: 31)), '1 month ago');
    expect(ago(const Duration(days: 400)), '1 year ago');
  });

  testWidgets('desktopTimeAgo is empty without a valid date', (tester) async {
    final context = await pumpContext(tester);
    expect(desktopTimeAgo(context, null), '');
    expect(desktopTimeAgo(context, 'null'), '');
    expect(desktopTimeAgo(context, ' '), '');
    final yesterday = DateTime.now()
        .subtract(const Duration(days: 1, hours: 1))
        .toIso8601String();
    expect(desktopTimeAgo(context, yesterday), '1 day ago');
  });
}
