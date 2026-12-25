import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/account_notices.dart';
import 'package:egy_akin/features/home/presentation/widgets/start/get_started_card.dart';
import 'package:egy_akin/features/home/presentation/widgets/start/nothing_yet.dart';
import 'package:egy_akin/features/home/presentation/widgets/start/syndicate_card_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

const _doctor = DoctorModel(
  email: 'mona@example.com',
  emailVerifiedAt: '2026-12-01',
);
const _home = HomeModelResponse(
  verified: true,
  userType: 'medical_statistics',
  isSyndicateCardRequired: 'Required',
  doctorPatientCount: '0',
  data: HomeDataModelResponse(),
);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 390,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    BlocProvider<ThemeBloc>(
      create: (_) => ThemeBloc(),
      child: BlocProvider<LocalizationBloc>(
        create: (_) => LocalizationBloc(),
        child: MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the steps go when the last one is done, never before', () {
    final start = GetStarted.of(_home, _doctor)!;
    expect(start.steps, [true, false, false]);
    expect(start.standsAlone(_home), isTrue);
    expect(
      start.standsAlone(
        _home.copyWith(
          data: const HomeDataModelResponse(
            pendingConsultations: [
              GetCurrentDoctorConsultationModelResponse(),
            ],
          ),
        ),
      ),
      isFalse,
    );
    final approved = _home.copyWith(isSyndicateCardRequired: 'Verified');
    expect(GetStarted.of(approved, _doctor)!.doneCount, 2);
    expect(
      GetStarted.of(approved.copyWith(doctorPatientCount: '1'), _doctor),
      isNull,
    );
    // An assistant has no first patient of their own.
    expect(
      GetStarted.of(approved.copyWith(dataAssistant: true), _doctor),
      isNull,
    );
    expect(GetStarted.of(_home.copyWith(userType: 'normal'), _doctor), isNull);
  });

  for (final width in [375.0, 1000.0]) {
    testWidgets('get started at $width: a button for each open step', (
      tester,
    ) async {
      final tapped = <String>[];
      Widget card(HomeModelResponse home) => GetStartedCard(
        start: GetStarted.of(home, _doctor)!,
        onVerifyEmail: () => tapped.add('email'),
        onCard: () => tapped.add('card'),
        onAddPatient: () => tapped.add('patient'),
      );
      await _pump(tester, card(_home), width: width);
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('get-started-email')), findsNothing);
      expect(find.byKey(const ValueKey('get-started-patient')), findsNothing);
      expect(find.text('1 of 3 done'), findsOneWidget);
      expect(find.byIcon(Icons.close_rounded), findsNothing);
      await tester.tap(find.byKey(const ValueKey('get-started-card')));
      expect(tapped, ['card']);

      await _pump(
        tester,
        card(
          _home.copyWith(syndicateCardRejectionReason: 'The name is not clear'),
        ),
        width: width,
      );
      expect(find.textContaining('The name is not clear'), findsOneWidget);
      expect(find.text('Send a new picture'), findsOneWidget);

      await _pump(
        tester,
        card(_home.copyWith(isSyndicateCardRequired: 'Verified')),
        width: width,
      );
      await tester.tap(find.byKey(const ValueKey('get-started-patient')));
      expect(tapped, ['card', 'patient']);
    });
  }

  group('syndicate card window', () {
    late File picture;
    setUp(() {
      final folder = Directory.systemTemp.createTempSync('card');
      addTearDown(() => folder.deleteSync(recursive: true));
      picture = File('${folder.path}/card.jpg')..writeAsBytesSync([1, 2, 3]);
    });

    Future<void> tap(WidgetTester tester, String key) async {
      final finder = find.byKey(ValueKey(key));
      await tester.ensureVisible(finder);
      await tester.runAsync(() async {
        await tester.tap(finder);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('says why it could not be sent and keeps the picture', (
      tester,
    ) async {
      final answers = <String?>['The upload failed. Try again.', null];
      final sent = <File>[];
      await _pump(
        tester,
        SyndicateCardSheet(
          status: 'Required',
          rejectionReason: 'The name is not clear',
          pick: (_) async => picture,
          send: (file) async {
            sent.add(file);
            return answers.removeAt(0);
          },
        ),
      );
      expect(find.byKey(const ValueKey('syndicate-card-refused')), findsOne);
      expect(find.byKey(const ValueKey('syndicate-card-camera')), findsOne);
      await tap(tester, 'syndicate-card-gallery');
      expect(find.byKey(const ValueKey('syndicate-card-picture')), findsOne);
      expect(sent, isEmpty);
      await tap(tester, 'syndicate-card-send');
      expect(find.text('The upload failed. Try again.'), findsOne);
      expect(find.byKey(const ValueKey('syndicate-card-picture')), findsOne);
      await tap(tester, 'syndicate-card-send');
      expect(sent, hasLength(2));
      expect(
        find.byKey(const ValueKey('syndicate-card-error')),
        findsNothing,
      );
    });

    testWidgets('while it is checked: how long, and another picture', (
      tester,
    ) async {
      await _pump(
        tester,
        SyndicateCardSheet(status: 'Pending', send: (_) async => null),
        width: 1000,
      );
      expect(find.byKey(const ValueKey('syndicate-card-waiting')), findsOne);
      await tap(tester, 'syndicate-card-replace');
      expect(find.byKey(const ValueKey('syndicate-card-gallery')), findsOne);
      expect(find.byKey(const ValueKey('syndicate-card-camera')), findsNothing);
    });

    test('a picture the server can not read is named before it goes', () {
      expect(syndicateCardPictureProblem(File('a/card.JPG')), isNull);
      expect(syndicateCardPictureProblem(File('a/card.heic')), contains('JPG'));
      expect(
        syndicateCardPictureProblem(File('card.png'), bytes: 6000000),
        contains('5 MB'),
      );
    });
  });

  testWidgets('an empty list says how it fills', (tester) async {
    var added = 0;
    await _pump(tester, NothingYet.patients(onAddPatient: () => added++));
    await tester.tap(find.byKey(const ValueKey('add-first-patient')));
    expect(added, 1);
    await _pump(tester, const NothingYet.marked());
    expect(find.text(AppStrings.openPatientAndUseMark), findsOneWidget);
  });

  testWidgets('Home that did not load says why, with a way to try again', (
    tester,
  ) async {
    var tries = 0;
    await _pump(
      tester,
      HomeFailedNotice(
        message: 'Too many tries. Wait a minute, then try again.',
        onRetry: () => tries++,
      ),
    );
    expect(find.textContaining('Wait a minute'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('home-failed-retry')));
    expect(tries, 1);
  });
}
