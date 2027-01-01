import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart' hide ProgressCallback;
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_cases/data/case_models.dart';
import 'package:egy_akin/features/v4_cases/data/cases_api.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

/// Laravel C-4 and C-5 contract fixtures (copied from EGYAKINAPP).
Map<String, dynamic> contract(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync())
        as Map<String, dynamic>;

PatientApiException httpError(int status, [Map<String, dynamic>? body]) =>
    PatientApiException.fromDio(
      DioException(
        requestOptions: RequestOptions(path: '/'),
        response: Response(
          requestOptions: RequestOptions(path: '/'),
          statusCode: status,
          data: body ?? const {'value': false, 'message': 'No'},
        ),
      ),
    );

const offline = PatientApiException(PatientApiFailure.offline);

const doctor = DoctorModel(id: 71, firstName: 'Mona', lastName: 'Fathy');
const reader = DoctorModel(id: 5, firstName: 'Ali', lastName: 'Samir');
const home = HomeModelResponse(verified: true);

/// A post of [doctor] with the case keys of [fixture]. The keys come beside
/// a poll whenever the case is live or revealed, as in the feed.
PostCommunityModel casePost({
  String fixture = 'feed-post-case-keys.json',
  void Function(Map<String, dynamic> keys)? change,
  bool poll = true,
}) {
  final keys = contract(fixture)['data'] as Map<String, dynamic>;
  change?.call(keys);
  return PostCommunityModel.fromJson({
    'id': 512,
    'content': 'A man in his forties with a rising creatinine.',
    'media_path': <String>[],
    'likes_count': 1,
    'comments_count': 2,
    'isLiked': false,
    'isSaved': false,
    'doctor': {'id': 71, 'name': 'Mona', 'lname': 'Fathy'},
    if (poll && keys['case_of_week'] != null)
      'poll': {
        'id': 88,
        'question': 'What is the most likely diagnosis?',
        'allow_add_options': false,
        'allow_multiple_choice': false,
        'options': [
          for (final (id, text, votes, mine) in const [
            (401, 'Acute tubular necrosis', 9, false),
            (402, 'Acute interstitial nephritis', 21, true),
            (403, 'Rapidly progressive GN', 4, false),
          ])
            {
              'id': id,
              'poll_id': 88,
              'option_text': text,
              'votes_count': votes,
              'is_voted': mine && keys['case_of_week']['my_option_id'] == id,
            },
        ],
      },
    ...keys,
  });
}

/// Answers from the fixtures and notes every call.
class FakeCasesApi implements CasesApi {
  final calls = <String>[];

  /// The next previews; the last one repeats.
  List<CaseCardPreview> previews = [
    CaseCardPreview.fromResponse(contract('case-card-preview.json'))!,
  ];
  Object? previewError;
  Object? postError;
  Object? weekError;
  Object? voteError;
  Object? answerError;
  Completer<void>? hold;
  Completer<void>? previewHold;
  WeekCase? week = WeekCase.fromJson(contract('case-of-week.json')['data']);
  List<WeekCasePage> past = [
    WeekCasePage.fromResponse(contract('case-of-week-archive.json')),
  ];
  List<WeekRequest> mine = WeekRequest.listFromResponse(
    contract('case-of-week-requests.json'),
  );

  @override
  Future<CaseCardPreview> preview(
    String patientId,
    CaseCardChoice choice,
  ) async {
    calls.add('preview $patientId ${jsonEncode(choice.toBody())}');
    await previewHold?.future;
    if (previewError case final error?) throw error;
    return previews.length > 1 ? previews.removeAt(0) : previews.single;
  }

  @override
  Future<int> post(String patientId, CaseCardChoice choice, String text) async {
    calls.add('post $patientId ${jsonEncode(choice.toBody())} $text');
    await hold?.future;
    if (postError case final error?) throw error;
    return 512;
  }

  @override
  Future<WeekCase?> weekCase() async {
    calls.add('week');
    if (weekError case final error?) throw error;
    return week;
  }

  @override
  Future<WeekCasePage> pastCases(int page) async {
    calls.add('past $page');
    return past[page - 1];
  }

  @override
  Future<List<WeekRequest>> requests() async {
    calls.add('requests');
    return mine;
  }

  @override
  Future<WeekRequest> answerRequest(int id, {required bool agree}) async {
    calls.add('answer $id $agree');
    if (answerError case final error?) throw error;
    return WeekRequest.fromJson(contract('case-of-week-consent.json')['data'])!;
  }

  @override
  Future<int?> vote(int pollId, int optionId, {required bool voted}) async {
    calls.add('vote $pollId $optionId $voted');
    await hold?.future;
    if (voteError case final error?) throw error;
    return voted ? optionId : null;
  }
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
Future<void> pumpCases(
  WidgetTester tester,
  Widget page, {
  Size size = const Size(390, 844),
  bool dark = false,
  bool rtl = false,
  bool settle = true,
  LocalizationBloc? words,
  GlobalKey<NavigatorState>? navigator,
  RouteFactory? onGenerateRoute,
  List<BlocProvider> providers = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DesktopShellScope(
      active: size.width >= 600,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => _Theme(dark)),
          BlocProvider<LocalizationBloc>(
            create: (_) => words ?? LocalizationBloc(),
          ),
          ...providers,
        ],
        child: ScreenUtilInit(
          designSize: responsiveDesignSize(size),
          builder: (_, __) => MaterialApp(
            debugShowCheckedModeBanner: false,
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
