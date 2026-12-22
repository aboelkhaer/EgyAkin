import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart' hide ProgressCallback;
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_api.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_models.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart'
    show PageMeta;
import 'package:flutter_test/flutter_test.dart';

/// Laravel C-1 and C-3 contract fixtures (copied from EGYAKINAPP).
Map<String, dynamic> contract(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync())
        as Map<String, dynamic>;

/// The profile in [name], with [change] made to its `data` first.
DoctorProfile profileFrom(
  String name, [
  void Function(Map<String, dynamic> data)? change,
]) {
  final body = contract(name);
  change?.call(body['data'] as Map<String, dynamic>);
  return DoctorProfile.fromResponse(body)!;
}

PatientApiException httpError(int status, [Map<String, dynamic>? body]) =>
    PatientApiException.fromDio(
      DioException(
        requestOptions: RequestOptions(path: '/'),
        response: Response(
          requestOptions: RequestOptions(path: '/'),
          statusCode: status,
          data: body ?? const {'value': false},
        ),
      ),
    );

/// A server without this address answers with an `errors` block.
PatientApiException get unknownAddress => httpError(404, const {
  'value': false,
  'message': 'Not found',
  'errors': {'route': 'Not found'},
});

/// Answers from the fixtures and notes every write.
class FakeDoctorProfileApi implements DoctorProfileApi {
  DoctorProfile mine = profileFrom('doctor-profile-mine.json');
  DoctorProfile theirs = profileFrom('doctor-profile.json');
  ProfileOptions choices = ProfileOptions.fromResponse(
    contract('doctor-profile-options.json'),
  );

  /// Thrown by the reads, or by the writes.
  Object? readError;
  Object? saveError;

  /// Holds the next write until it completes.
  Completer<void>? hold;

  final calls = <String>[];
  Map<FollowList, List<List<DoctorCard>>> pages = {
    FollowList.followers: [
      DoctorCard.listFromResponse(contract('doctor-followers.json')),
    ],
    FollowList.following: [const []],
  };
  List<DoctorCard> suggestions = DoctorCard.listFromResponse(
    contract('doctors-suggested.json'),
  );
  int followers = 19;

  Future<T> _read<T>(String call, T Function() answer) async {
    calls.add(call);
    if (readError case final error?) throw error;
    return answer();
  }

  Future<T> _write<T>(String call, T Function() answer) async {
    calls.add(call);
    await hold?.future;
    if (saveError case final error?) throw error;
    return answer();
  }

  @override
  Future<DoctorProfile> profile(String doctorId) =>
      _read('profile $doctorId', () => theirs);

  @override
  Future<DoctorProfile> myProfile() => _read('mine', () => mine);

  @override
  Future<ProfileOptions> options() => _read('options', () => choices);

  @override
  Future<DoctorProfile> saveProfile({
    String? headline,
    String? about,
    List<String>? interests,
    Map<String, bool>? shownSections,
    bool? publicProfile,
  }) => _write(
    'save ${{'headline': ?headline, 'about': ?about, 'interests': ?interests, 'shown': ?shownSections, 'public': ?publicProfile}}',
    () => mine,
  );

  @override
  Future<DoctorProfile> savePosition(PositionDraft draft, {int? id}) =>
      _write('position $id ${jsonEncode(draft.toBody())}', () => mine);

  @override
  Future<DoctorProfile> deletePosition(int id) =>
      _write('delete position $id', () => mine);

  @override
  Future<DoctorProfile> saveEducation(EducationDraft draft, {int? id}) =>
      _write('education $id ${jsonEncode(draft.toBody())}', () => mine);

  @override
  Future<DoctorProfile> deleteEducation(int id) =>
      _write('delete education $id', () => mine);

  @override
  Future<FollowResult> setFollowing(String doctorId, bool follow) => _write(
    '${follow ? 'follow' : 'unfollow'} $doctorId',
    () => FollowResult(
      follow: FollowState(isFollowing: follow),
      followers: followers,
    ),
  );

  @override
  Future<DoctorCardPage> doctors(FollowList list, String doctorId, int page) =>
      _read(
        '${list.name} $doctorId $page',
        () => DoctorCardPage(
          items: pages[list]![page - 1],
          meta: PageMeta(currentPage: page, lastPage: pages[list]!.length),
        ),
      );

  @override
  Future<List<DoctorCard>> suggested() => _read('suggested', () => suggestions);

  @override
  Future<GetPostsCommunityModelResponse> followingFeed(int page) =>
      _read('feed $page', () => const GetPostsCommunityModelResponse());
}

/// The new look follows this bloc, not the brightness of [ThemeData].
class _Theme extends ThemeBloc {
  _Theme(bool dark) {
    emit(
      ThemeLoaded(
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        isDarkMode: dark,
      ),
    );
  }
}

/// Pumps [page] in a window of [size]: a phone below 600, else the content
/// area of the desktop shell.
Future<void> pumpProfile(
  WidgetTester tester,
  Widget page, {
  Size size = const Size(390, 844),
  bool dark = false,
  bool rtl = false,
  bool settle = true,
  GlobalKey<NavigatorState>? navigator,
  RouteFactory? onGenerateRoute,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final desktop = size.width >= 600;
  await tester.pumpWidget(
    DesktopShellScope(
      active: desktop,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => _Theme(dark)),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: ScreenUtilInit(
          designSize: responsiveDesignSize(size),
          builder: (_, __) => MaterialApp(
            navigatorKey: navigator,
            onGenerateRoute: onGenerateRoute,
            theme: ThemeData(
              brightness: dark ? Brightness.dark : Brightness.light,
            ),
            builder: (context, child) => Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: child!,
            ),
            home: page,
          ),
        ),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

/// A whole page, as its route shows it.
Widget onNewLookPage(Widget page) => NewLookTheme(child: page);

/// [child] on a plain new-look page.
Widget onNewLook(Widget child) => NewLookTheme(
  child: Scaffold(body: SingleChildScrollView(child: child)),
);

Finder byKey(String key) => find.byKey(ValueKey(key));

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(byKey(key));
  await tester.pumpAndSettle();
}
