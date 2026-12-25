import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/doctor_profile_view/presentation/widgets/account_type_change_dialog.dart';
import 'package:egy_akin/features/home/domain/usecases/get_home_usecase.dart';
import 'package:egy_akin/features/home/domain/usecases/get_role_permissions_usecase.dart';
import 'package:egy_akin/features/home/domain/usecases/get_user_me_usecase.dart';
import 'package:egy_akin/features/home/domain/usecases/upload_syndicate_card_usecase.dart';
import 'package:egy_akin/features/home/presentation/widgets/account_notices.dart';
import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';
import 'package:egy_akin/features/more/domain/usecases/change_language_usecase.dart';
import 'package:egy_akin/features/more/presentation/widgets/desktop/desktop_settings_view.dart';
import 'package:egy_akin/features/profile/domain/usecases/sign_out_usecase.dart';
import 'package:egy_akin/features/v4_research/data/research_me_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _GetHome extends Fake implements GetHomeUsecase {}

class _Upload extends Fake implements UploadSyndicateCardUsecase {}

class _SignOut extends Fake implements SignOutUsecase {}

class _Permissions extends Fake implements GetRolePermissionsUsecase {}

class _UserMe extends Fake implements GetUserMeUsecase {}

class _Language extends Fake implements ChangeLanguageUsecase {}

class _Notifications extends Fake implements NotificationServices {}

final _widths = ValueVariant<double>({375, 1440});

Future<void> _pump(WidgetTester tester, Widget child, {double? width}) async {
  tester.view.physicalSize = Size(width ?? _widths.currentValue ?? 375, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(home: Scaffold(body: child)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  late HomeCubit home;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await sl.reset();
    sl.registerSingleton<AppPreferences>(
      AppPreferences(await SharedPreferences.getInstance()),
    );
    home = HomeCubit(
      _GetHome(),
      _Upload(),
      _SignOut(),
      _Permissions(),
      _UserMe(),
    );
    sl.registerSingleton<HomeCubit>(home);
    sl.registerSingleton<NotificationServices>(_Notifications());
  });
  tearDown(() => sl.reset());

  group('the account the pages speak to', () {
    test('only the community type is an ordinary user', () {
      for (final (type, community) in [
        ('normal', true),
        ('medical_statistics', false),
        (null, false),
      ]) {
        home.currentDoctorModel = DoctorModel(userType: type);
        expect(signedInIsCommunityOnly(), community, reason: '$type');
      }
    });

    test('limited follows what Home answers, and an old answer is full', () {
      expect(signedInIsLimited(), isFalse);
      home.homeDataModel = HomeModelResponse.fromJson(const {'limited': true});
      expect(signedInIsLimited(), isTrue);
      home.homeDataModel = HomeModelResponse.fromJson(const {'value': true});
      expect(signedInIsLimited(), isFalse);
      expect(home.homeDataModel.dataAssistant, isNot(true));
    });

    test('an ordinary user is not asked about patient notices', () {
      final member = notificationCategoriesFor(communityOnly: true);
      final doctor = notificationCategoriesFor(communityOnly: false);
      expect(doctor, kNotificationCategories);
      expect(member, isNotEmpty);
      expect(member.length, lessThan(doctor.length));
      expect(
        member.where((c) => c.$2.toLowerCase().contains('patient')),
        isEmpty,
      );
    });
  });

  testWidgets('a limited account is told why it can’t add patients', (
    tester,
  ) async {
    home.homeDataModel = const HomeModelResponse(limited: true);
    late BuildContext context;
    await _pump(
      tester,
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    expect(HomeActions.canAddPatientOrExplain(context), isFalse);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Your account is limited now'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('Settings offers Analytics to doctors only', (tester) async {
    for (final (type, offered) in [('normal', false), (null, true)]) {
      home.currentDoctorModel = DoctorModel(userType: type);
      final more = MoreCubit(_Language());
      addTearDown(more.close);
      await _pump(
        tester,
        DesktopSettingsView(
          key: ValueKey(type),
          moreCubit: more,
          homeDataModel: const HomeModelResponse(verified: true),
          showEmailVerification: false,
          showSyndicate: false,
          onCalculators: () {},
          onAnalytics: () {},
          onChangePassword: () {},
          onEmailVerification: () {},
          onBlockedUsers: () {},
          onPrivacyPolicy: () {},
          onCommunityRules: () {},
          onDeleteAccount: () {},
          onContactUs: () {},
          onAboutUs: () {},
          onClearUpdateFlag: () {},
          onShowPermissions: () {},
          versionLabel: () => 'v1',
        ),
        width: 1440,
      );
      expect(find.text(AppStrings.gfrCalculator), findsOneWidget);
      expect(
        find.text(AppStrings.analytics),
        offered ? findsOneWidget : findsNothing,
      );
    }
  });

  testWidgets('the limited line on Home leads to the team', (tester) async {
    var contacted = 0;
    await _pump(tester, LimitedAccountNotice(onContact: () => contacted++));
    expect(
      find.textContaining('you can’t add or change anything'),
      findsOneWidget,
    );
    await tester.tap(find.text(AppStrings.contactUs));
    expect(contacted, 1);
    expect(tester.takeException(), isNull);
  }, variant: _widths);

  testWidgets('the way to a doctor account stays closed once closed', (
    tester,
  ) async {
    var switched = 0;
    await _pump(tester, FollowPatientsCard(onSwitch: () => switched++));
    await tester.tap(find.text('Switch my account'));
    expect(switched, 1);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('follow-patients-card')), findsNothing);
    await _pump(tester, const SizedBox());
    await _pump(tester, FollowPatientsCard(onSwitch: () => switched++));
    expect(find.byKey(const ValueKey('follow-patients-card')), findsNothing);
  }, variant: _widths);

  group('changing the account type is asked about first', () {
    Future<bool?> ask(
      WidgetTester tester, {
      required bool toDoctor,
      required String cardStatus,
      required String answer,
      required List<String> says,
      List<String> notSays = const [],
    }) async {
      bool? result;
      await _pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await confirmAccountTypeChange(
              context,
              toDoctor: toDoctor,
              cardStatus: cardStatus,
            ),
            child: const Text('go'),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      for (final text in says) {
        expect(find.textContaining(text), findsOneWidget, reason: text);
      }
      for (final text in notSays) {
        expect(find.textContaining(text), findsNothing, reason: text);
      }
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(ValueKey(answer)));
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('to community only', (tester) async {
      expect(
        await ask(
          tester,
          toDoctor: false,
          cardStatus: 'Verified',
          answer: 'account-type-cancel',
          says: ['close for you at once', 'Nothing is deleted', 'To come back'],
          notSays: ['taken out of review'],
        ),
        isFalse,
      );
      expect(
        await ask(
          tester,
          toDoctor: false,
          cardStatus: 'Pending',
          answer: 'account-type-confirm',
          says: ['taken out of review'],
        ),
        isTrue,
      );
    }, variant: _widths);

    testWidgets('to a doctor account', (tester) async {
      expect(
        await ask(
          tester,
          toDoctor: true,
          cardStatus: 'Required',
          answer: 'account-type-confirm',
          says: ['You will need your syndicate card'],
          notSays: ['Nothing is deleted'],
        ),
        isTrue,
      );
      expect(
        await ask(
          tester,
          toDoctor: true,
          cardStatus: 'Verified',
          answer: 'account-type-confirm',
          says: ['your patients open right away'],
        ),
        isTrue,
      );
    }, variant: _widths);
  });
}
