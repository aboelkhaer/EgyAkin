import 'package:egy_akin/app/services/blocked_account_note.dart';
import 'package:egy_akin/app/shared/widgets/no_access_view.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Home extends Fake implements HomeCubit {
  _Home(this.homeDataModel, {this.hideClinicalTabs = false});

  @override
  final bool isClosed = false;
  @override
  HomeModelResponse homeDataModel;
  @override
  final bool hideClinicalTabs;
  @override
  DoctorModel currentDoctorModel = const DoctorModel(
    emailVerifiedAt: '2026-12-01',
  );
}

const _doctor = HomeModelResponse(
  verified: true,
  userType: 'medical_statistics',
  isSyndicateCardRequired: 'Verified',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pump(
    WidgetTester tester,
    Widget Function(BuildContext context) build,
  ) => tester.pumpWidget(
    BlocProvider<ThemeBloc>(
      create: (_) => ThemeBloc(),
      child: BlocProvider<LocalizationBloc>(
        create: (_) => LocalizationBloc(),
        child: MaterialApp(
          home: Scaffold(body: Builder(builder: build)),
        ),
      ),
    ),
  );

  Future<String?> titleFor(WidgetTester tester, _Home home) async {
    NoAccessView? view;
    await pump(tester, (context) {
      view = NoAccessView.ofHome(context, home: home);
      return view ?? const SizedBox();
    });
    expect(tester.takeException(), isNull);
    return view?.button;
  }

  testWidgets('says what the account still needs, and nothing when it is '
      'complete', (tester) async {
    expect(await titleFor(tester, _Home(_doctor)), isNull);
    expect(
      await titleFor(
        tester,
        _Home(_doctor.copyWith(isSyndicateCardRequired: 'Required')),
      ),
      'Upload syndicate card',
    );
    expect(
      await titleFor(
        tester,
        _Home(_doctor.copyWith(isSyndicateCardRequired: 'Pending')),
      ),
      'See the card',
    );
    expect(
      await titleFor(
        tester,
        _Home(
          _doctor.copyWith(verified: false, isSyndicateCardRequired: 'Required'),
        )..currentDoctorModel = const DoctorModel(),
      ),
      'Verify e-mail',
    );
    expect(
      await titleFor(
        tester,
        _Home(
          _doctor.copyWith(userType: 'normal'),
          hideClinicalTabs: true,
        ),
      ),
      'Go to Community',
    );
    expect(
      await titleFor(tester, _Home(_doctor.copyWith(isUserBlocked: true))),
      'Email support',
    );
    // Home has not loaded yet: nothing is known.
    expect(await titleFor(tester, _Home(const HomeModelResponse())), isNull);
  });

  testWidgets('a file: refused, taken away while open, deleted', (
    tester,
  ) async {
    Future<void> file({bool gone = false, bool wasOpen = false}) => pump(
      tester,
      (context) => NoAccessView.patient(context, gone: gone, wasOpen: wasOpen),
    );
    await file();
    expect(find.text("You don't have access to this file."), findsOneWidget);
    expect(find.text('Back to my patients'), findsOneWidget);
    await file(wasOpen: true);
    expect(
      find.text('You no longer have access to this case.'),
      findsOneWidget,
    );
    expect(find.text('Back to Consultations'), findsOneWidget);
    await file(gone: true);
    expect(
      find.text("This file was deleted or doesn't exist."),
      findsOneWidget,
    );
  });

  test('the note of a blocked account is read once', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await BlockedAccountNote.take(), isFalse);
    await BlockedAccountNote.keep();
    expect(await BlockedAccountNote.take(), isTrue);
    expect(await BlockedAccountNote.take(), isFalse);
  });
}
