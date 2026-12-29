import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_account/data/account_api.dart';
import 'package:egy_akin/features/v4_account/presentation/change_email_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

class _Api extends Fake implements AccountApi {
  final calls = <String>[];
  bool fail = false;

  @override
  Future<({String email, bool needsPassword})> email() async =>
      (email: 'old@example.com', needsPassword: true);

  @override
  Future<String?> requestEmailChange(String email, {String? password}) async {
    calls.add('send $email $password');
    if (fail) throw Exception('no');
    return null;
  }

  @override
  Future<String?> confirmEmailChange(String email, String code) async {
    calls.add('confirm $email $code');
    return null;
  }
}

Finder _key(String key) => find.byKey(ValueKey(key));

void main() {
  for (final (width, dark, rtl) in [
    (390.0, false, false),
    (320.0, true, true),
  ]) {
    testWidgets('changing the e-mail on a $width phone', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final api = _Api()..fail = true;
      String? changed;
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
            BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          ],
          child: MaterialApp(
            builder: (context, child) => Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: child!,
            ),
            home: NewLookTheme(
              isDark: dark,
              child: Scaffold(
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () async =>
                        changed = await showChangeEmailSheet(context, api: api),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('old@example.com'), findsOneWidget);

      Future<void> type(String key, String text) => tester.enterText(
        find.descendant(of: _key(key), matching: find.byType(EditableText)),
        text,
      );
      Future<void> press(String key) async {
        await tester.ensureVisible(_key(key));
        await tester.pumpAndSettle();
        await tester.tap(_key(key));
        await tester.pumpAndSettle();
      }

      await type('change-email-address', 'new@example.com');
      await type('change-email-password', 'secret');
      await press('change-email-send');
      expect(_key('change-email-problem'), findsOneWidget);

      api.fail = false;
      await press('change-email-send');
      expect(_key('change-email-code'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await type('change-email-code', '12a34');
      await tester.pumpAndSettle();
      expect(find.text('4'), findsOneWidget);
      await press('change-email-confirm');
      expect(api.calls.last, 'confirm new@example.com 1234');
      expect(changed, 'new@example.com');
    });
  }
}
