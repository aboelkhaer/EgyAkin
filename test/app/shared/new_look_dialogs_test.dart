import 'package:egy_akin/app/shared/functions/app_update_message_utils.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:egy_akin/app/shared/custom_dialog.dart';
import 'package:egy_akin/app/shared/functions/blocked_dialog.dart';
import 'package:egy_akin/app/shared/functions/force_update_dialog.dart';
import 'package:egy_akin/app/shared/functions/update_dialog.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps a page with an "open" button that runs [open].
Future<void> _pump(
  WidgetTester tester,
  void Function(BuildContext context) open, {
  bool dark = false,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final theme = ThemeBloc();
  if (dark) {
    theme.emit(ThemeLoaded(themeMode: ThemeMode.dark, isDarkMode: true));
  }
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>.value(value: theme),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => open(context),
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
}

void main() {
  group('NLDialog', () {
    for (final dark in [false, true]) {
      testWidgets('title, message and both buttons, ${dark ? 'dark' : 'light'}',
          (tester) async {
        final calls = <String>[];
        await tester.pumpWidget(
          MaterialApp(
            home: NewLookTheme(
              isDark: dark,
              child: NLDialog(
                icon: Icons.info_outline,
                tone: NLDialogTone.info,
                title: 'Title',
                message: 'Message',
                primaryLabel: 'Go',
                onPrimary: () => calls.add('go'),
                secondaryLabel: 'Later',
                onSecondary: () => calls.add('later'),
              ),
            ),
          ),
        );
        expect(find.text('Title'), findsOneWidget);
        expect(find.text('Message'), findsOneWidget);
        await tester.tap(find.text('Go'));
        await tester.tap(find.text('Later'));
        expect(calls, ['go', 'later']);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('NLDialog on a small phone', () {
    testWidgets('three ways and big letters fit and scroll', (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var left = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 480),
              textScaler: TextScaler.linear(1.6),
            ),
            child: NewLookTheme(
              isDark: false,
              child: NLDialog(
                icon: Icons.warning_amber_rounded,
                tone: NLDialogTone.warning,
                title: 'Leave without saving?',
                message: 'Your answers in this section are not saved yet.',
                primaryLabel: 'Save and leave',
                primaryLeading: Icons.check_rounded,
                onPrimary: () {},
                secondaryLabel: 'Keep editing',
                secondaryLeading: Icons.edit_outlined,
                onSecondary: () {},
                thirdLabel: 'Leave without saving',
                thirdLeading: Icons.logout_rounded,
                onThird: () => left++,
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.widget<Icon>(find.byIcon(Icons.warning_amber_rounded)).color,
        NewLookColors.light.warning,
      );
      await tester.ensureVisible(find.text('Leave without saving'));
      await tester.tap(find.text('Leave without saving'));
      expect(left, 1);
    });
  });

  group('blocked account', () {
    testWidgets('new-look dialog; Close runs the sign-out callback', (
      tester,
    ) async {
      var dismissed = 0;
      await _pump(
        tester,
        (context) => showBlockedDialog(
          context: context,
          onDismissed: () => dismissed++,
        ),
      );
      expect(find.byKey(const ValueKey('blocked-dialog')), findsOneWidget);
      expect(find.text(AppStrings.nlAccountBlockedTitle), findsOneWidget);
      expect(find.text(AppStrings.contactUsSupportEmail), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('blocked-close')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('blocked-dialog')), findsNothing);
      expect(dismissed, 1);
    });

    testWidgets('dark builds', (tester) async {
      await _pump(
        tester,
        (context) => showBlockedDialog(context: context, onDismissed: () {}),
        dark: true,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('blocked-close')));
      await tester.pumpAndSettle();
    });
  });

  group('force update', () {
    Future<void> open(WidgetTester tester, {required bool isAndroid}) =>
        _pump(
          tester,
          (context) => showForceUpdateDialog(
            context: context,
            isAndroid: isAndroid,
            currentVersion: '1.2.0',
            latestVersion: '1.3.0',
          ),
        );

    testWidgets('iOS: App Store icon, never Google Play', (tester) async {
      await open(tester, isAndroid: false);
      expect(find.byKey(const ValueKey('force-update-dialog')), findsOneWidget);
      expect(find.byIcon(Icons.apple), findsOneWidget);
      expect(find.byIcon(Icons.shop_rounded), findsNothing);
      expect(find.text('v1.2.0'), findsOneWidget);
      expect(find.text('v1.3.0'), findsOneWidget);
    });

    testWidgets('Android: Google Play icon', (tester) async {
      await open(tester, isAndroid: true);
      expect(find.byIcon(Icons.shop_rounded), findsOneWidget);
      expect(find.byIcon(Icons.apple), findsNothing);
    });

    testWidgets('cannot be dismissed', (tester) async {
      await open(tester, isAndroid: false);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('force-update-dialog')), findsOneWidget);
    });
  });

  group("what's new", () {
    testWidgets('v4: tells the v4 screens, once more', (tester) async {
      final before = AppUpdateMessageUtils.currentVersion;
      PatientApiSwitch.apply(4);
      addTearDown(() => PatientApiSwitch.apply(3));
      await _pump(
        tester,
        (context) => showUpdateDialog(context: context, onOpen: (_) {}),
      );
      expect(find.text('A new patient file'), findsOneWidget);
      expect(find.text('update_feature_chat_title'), findsNothing);
      expect(AppUpdateMessageUtils.currentVersion, greaterThan(before));
      await tester.tap(find.byKey(const ValueKey('whats-new-close')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('whats-new-dialog')), findsNothing);
    });

    testWidgets('a line opens its page, and Escape closes it', (tester) async {
      PatientApiSwitch.apply(4);
      addTearDown(() => PatientApiSwitch.apply(3));
      final opened = <WhatsNewPlace>[];
      late BuildContext page;
      await _pump(tester, (context) {
        page = context;
        showUpdateDialog(context: context, onOpen: opened.add);
      });
      await tester.ensureVisible(find.text('My registries'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('My registries'));
      await tester.pumpAndSettle();
      expect(opened, [WhatsNewPlace.registries]);

      showUpdateDialog(context: page, onOpen: opened.add);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('whats-new-dialog')), findsNothing);
      expect(opened, hasLength(1));
    });

    test('nothing is new to a doctor who has just joined', () {
      expect(AppUpdateMessageUtils.isNewsFor(patientCount: 0), isFalse);
      expect(
        AppUpdateMessageUtils.isNewsFor(
          memberSince: '2027-01-02',
          patientCount: 1,
        ),
        isFalse,
      );
      expect(
        AppUpdateMessageUtils.isNewsFor(
          memberSince: '2025-06-01',
          patientCount: 4,
        ),
        isTrue,
      );
    });

    for (final dark in [false, true]) {
      testWidgets('list and Got it, ${dark ? 'dark' : 'light'}', (
        tester,
      ) async {
        await _pump(
          tester,
          (context) => showUpdateDialog(
            context: context,
            onOpen: (_) {},
          ),
          dark: dark,
        );
        expect(find.byKey(const ValueKey('whats-new-dialog')), findsOneWidget);
        expect(find.byType(NLGridPanel), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('whats-new-done')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('whats-new-dialog')), findsNothing);
      });
    }
  });

  group('shared custom dialog', () {
    for (final dark in [false, true]) {
      testWidgets('new-look card keeps buttons and callbacks, '
          '${dark ? 'dark' : 'light'}', (tester) async {
        final calls = <String>[];
        await _pump(
          tester,
          (context) => showCustomDialog(
            context: context,
            title: 'Delete?',
            description: 'This cannot be undone.',
            coloredButtonText: 'Delete',
            coloredButtonOnTap: () => calls.add('delete'),
            noColoredButtonText: 'Cancel',
            noColoredButtonOnTap: () => calls.add('cancel'),
          ),
          dark: dark,
        );
        expect(find.byKey(const Key('custom-dialog')), findsOneWidget);
        expect(find.byType(NLDialog), findsOneWidget);
        expect(find.text('This cannot be undone.'), findsOneWidget);
        await tester.tap(find.text('Delete'));
        await tester.tap(find.text('Cancel'));
        expect(calls, ['delete', 'cancel']);
      });
    }

    testWidgets('one button and a list description', (tester) async {
      await _pump(
        tester,
        (context) => showCustomDialog(
          context: context,
          title: 'Missing',
          description: ['Name', 'Age'],
          coloredButtonText: 'OK',
          coloredButtonOnTap: () {},
          isNoColorShow: false,
        ),
      );
      expect(find.byType(NLSecondaryButton), findsNothing);
      expect(find.textContaining('Name'), findsOneWidget);
    });

    testWidgets('disabled main button does nothing', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        (context) => showCustomDialog(
          context: context,
          title: 'Wait',
          description: 'Body',
          coloredButtonText: 'Send',
          coloredButtonOnTap: () => taps++,
          isNoColorShow: false,
          isColoredButtonDisable: true,
        ),
      );
      await tester.tap(find.text('Send'));
      expect(taps, 0);
    });
  });

  group('brand buttons', () {
    void openButtons(BuildContext context) => showDialog<void>(
          context: context,
          builder: (_) => Material(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomElevatedButton(onPressed: () {}, title: 'Save'),
                CustomElevatedButton(
                    onPressed: () {}, title: 'Delete', isDelete: true),
                NLPrimaryButton(label: 'Go', onPressed: () {}),
              ],
            ),
          ),
        );

    Color? fill(WidgetTester tester, String label) => tester
        .widget<ElevatedButton>(find.ancestor(
            of: find.text(label), matching: find.byType(ElevatedButton)))
        .style
        ?.backgroundColor
        ?.resolve({});

    for (final dark in [false, true]) {
      testWidgets('wine fill, darker red for delete, '
          '${dark ? 'dark' : 'light'}', (tester) async {
        await _pump(tester, openButtons, dark: dark);
        expect(fill(tester, 'Save'),
            dark ? AppColors.darkPrimary : AppColors.primary);
        expect(fill(tester, 'Delete'),
            dark ? AppColors.darkDestructive : AppColors.destructive);
        final ink = tester.widget<Ink>(find.descendant(
            of: find.byType(NLPrimaryButton), matching: find.byType(Ink)));
        final nl = tester.element(find.byType(NLPrimaryButton)).nl;
        expect((ink.decoration! as BoxDecoration).gradient,
            nl.primaryGradient);
      });
    }
  });

  testWidgets('destructive confirm paints the darker red', (tester) async {
    await _pump(
      tester,
      (context) => showCustomDialog(
        context: context,
        title: 'Clear history?',
        description: 'All entries go.',
        coloredButtonText: 'Delete',
        coloredButtonOnTap: () {},
        isNoColorShow: false,
        isDestructive: true,
      ),
    );
    // On the head and on the button.
    final icons = find.byIcon(Icons.delete_outline_rounded);
    expect(icons, findsNWidgets(2));
    expect(
      tester.widget<Icon>(icons.first).color,
      NewLookColors.light.danger,
    );
    final delete = icons.last;
    final ink = tester.widget<Ink>(
        find.ancestor(of: delete, matching: find.byType(Ink)).first);
    final nl = tester.element(delete).nl;
    final box = ink.decoration! as BoxDecoration;
    expect(box.color, nl.destructive);
    expect(box.gradient, isNull);
  });
}
