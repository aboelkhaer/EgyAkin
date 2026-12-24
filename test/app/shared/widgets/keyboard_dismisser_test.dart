import 'package:egy_akin/app/shared/widgets/keyboard_dismisser.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/authentication/domain/usecases/sign_in_with_apple_usecase.dart';
import 'package:egy_akin/features/authentication/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoRepo implements AuthenticationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _phones = TargetPlatformVariant({
  TargetPlatform.iOS,
  TargetPlatform.android,
});

/// The app frame as in main.dart, on a phone-sized screen.
Future<void> _pump(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => KeyboardDismisser(child: child!),
      home: home,
    ),
  );
}

/// Two fields, a button and a long list with room to tap around them.
class _Page extends StatelessWidget {
  const _Page({this.onButton, this.onOpen});

  final VoidCallback? onButton;
  final void Function(BuildContext context)? onOpen;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: ListView(
          children: [
            const TextField(key: Key('first')),
            const TextField(key: Key('second')),
            TextButton(
              onPressed: () {
                onButton?.call();
                onOpen?.call(context);
              },
              child: const Text('button'),
            ),
            const SizedBox(height: 300, child: Text('empty')),
            const SizedBox(height: 1500),
          ],
        ),
      );
}

const _empty = Offset(200, 380);

Future<void> _type(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pump();
  expect(tester.testTextInput.isVisible, isTrue);
}

int _hides(WidgetTester tester) => tester.testTextInput.log
    .where((call) => call.method == 'TextInput.hide')
    .length;

void main() {
  testWidgets('sign in: a tap on an empty area closes the keyboard',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final cubit = AuthenticationCubit(
      SignInUsecase(_NoRepo()),
      RegisterUsecase(_NoRepo()),
      SignInWithGoogleUsecase(_NoRepo()),
      SignInWithAppleUsecase(_NoRepo()),
    );
    addTearDown(cubit.close);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          BlocProvider<AuthenticationCubit>.value(value: cubit),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            builder: (context, child) => KeyboardDismisser(child: child!),
            home: const SignInScreen(),
          ),
        ),
      ),
    );
    await tester.pump();

    final email = find.byKey(const ValueKey('nl-signin-email'));
    final box = find.descendant(
      of: email,
      matching: find.byType(EditableText),
    );
    // The page side margin, then the dark header.
    for (final empty in [
      Offset(4, tester.getCenter(email).dy),
      const Offset(195, 60),
    ]) {
      await tester.enterText(box, 'a@b.com');
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.tapAt(empty);
      await tester.pump();
      expect(tester.testTextInput.isVisible, isFalse, reason: '$empty');
      expect(cubit.signInEmail, 'a@b.com');
    }
  }, variant: _phones);

  testWidgets('moving between fields never hides the keyboard',
      (tester) async {
    await _pump(tester, const _Page());
    await _type(tester, 'first');
    final before = _hides(tester);
    await _type(tester, 'second');
    await _type(tester, 'first');
    expect(_hides(tester), before);
  }, variant: _phones);

  testWidgets('a button works on the first tap and keeps the keyboard',
      (tester) async {
    var taps = 0;
    await _pump(tester, _Page(onButton: () => taps++));
    await _type(tester, 'first');
    await tester.tap(find.text('button'));
    await tester.pump();
    expect(taps, 1);
    expect(tester.testTextInput.isVisible, isTrue);
  }, variant: _phones);

  testWidgets('scrolling is not a tap', (tester) async {
    await _pump(tester, const _Page());
    await _type(tester, 'first');
    await tester.dragFrom(_empty, const Offset(0, -60));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);
  }, variant: _phones);

  testWidgets('select all in the copy/paste menu keeps the field',
      (tester) async {
    await _pump(tester, const _Page());
    await tester.enterText(find.byKey(const Key('second')), 'high creatinine');
    await tester.longPress(find.byKey(const Key('second')));
    await tester.pumpAndSettle();
    final all = find.text(
      defaultTargetPlatform == TargetPlatform.iOS ? 'Select All' : 'Select all',
    );
    await tester.tap(all);
    await tester.pumpAndSettle();
    final field = tester.state<EditableTextState>(
      find.descendant(
        of: find.byKey(const Key('second')),
        matching: find.byType(EditableText),
      ),
    );
    final value = field.textEditingValue;
    expect(value.selection.textInside(value.text), 'high creatinine');
    expect(tester.testTextInput.isVisible, isTrue);
  }, variant: _phones);

  testWidgets('works inside dialogs and bottom sheets, which stay open',
      (tester) async {
    const body = SizedBox(
      height: 300,
      width: 300,
      child: Column(
        children: [TextField(key: Key('inside')), Text('note')],
      ),
    );
    for (final open in <void Function(BuildContext)>[
      (context) => showDialog<void>(
            context: context,
            builder: (_) => const Dialog(child: body),
          ),
      (context) => showModalBottomSheet<void>(
            context: context,
            builder: (_) => body,
          ),
    ]) {
      await _pump(tester, _Page(onOpen: open));
      await tester.tap(find.text('button'));
      await tester.pumpAndSettle();
      await _type(tester, 'inside');
      await tester.tapAt(
        tester.getCenter(find.text('note')) + const Offset(0, 60),
      );
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isFalse);
      expect(find.byKey(const Key('inside')), findsOneWidget);
      Navigator.of(tester.element(find.byKey(const Key('inside')))).pop();
      await tester.pumpAndSettle();
    }
  }, variant: _phones);

  testWidgets('works inside the app bottom sheet, which stays open',
      (tester) async {
    await tester.pumpWidget(const SizedBox());
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider<ThemeBloc>(
        create: (_) => ThemeBloc(),
        child: MaterialApp(
          builder: (context, child) => KeyboardDismisser(child: child!),
          home: _Page(
            onOpen: (context) => showCustomBottomSheet(
              context: context,
              builder: (_) => const Column(
                children: [TextField(key: Key('inside')), Text('note')],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('button'));
    await tester.pumpAndSettle();
    await _type(tester, 'inside');
    await tester.tapAt(
      tester.getCenter(find.text('note')) + const Offset(0, 100),
    );
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.byKey(const Key('inside')), findsOneWidget);
  }, variant: _phones);

  testWidgets('desktop, and a mouse on a tablet, keep the usual focus rules',
      (tester) async {
    Future<bool> focusAfterMouseClick({required bool wrapped}) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) =>
              wrapped ? KeyboardDismisser(child: child!) : child!,
          home: const _Page(),
        ),
      );
      await _type(tester, 'first');
      await tester.tapAt(_empty, kind: PointerDeviceKind.mouse);
      await tester.pump();
      return tester.testTextInput.isVisible;
    }

    expect(
      await focusAfterMouseClick(wrapped: true),
      await focusAfterMouseClick(wrapped: false),
    );
  },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.iOS,
      }));
}
