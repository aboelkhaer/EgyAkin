import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_home/home_v4_navigation.dart';
import 'package:egy_akin/features/web_tools/data/web_tool_models.dart';
import 'package:egy_akin/features/web_tools/data/web_tools_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements WebToolsRepository {
  final paths = <String?>[];

  @override
  Future<WebToolCode> requestCode({
    String? tool,
    String? path,
    String? theme,
    String? locale,
  }) async {
    paths.add(path);
    throw const WebToolException(WebToolFailure.offline);
  }

  @override
  Future<List<SiteTool>> siteTools() async => const [];
}

/// Where a notice about a registry's question or case leads.
void main() {
  late _Repo repo;
  setUp(() {
    repo = _Repo();
    sl
      ..registerSingleton<HomeCubit>(HomeCubitFake())
      ..registerSingleton<WebToolsRepository>(repo);
  });
  tearDown(sl.reset);

  Future<bool> open(WidgetTester tester, String opens, String? typeId) async {
    late bool known;
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            navigatorKey: navigatorKey,
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => known = HomeV4Navigation(
                  homeCubit: sl<HomeCubit>(),
                  doctor: const DoctorModel(id: 1),
                  homeData: const HomeModelResponse(),
                ).openNotice(context, opens: opens, typeId: typeId),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    return known;
  }

  for (final (opens, id, path) in [
    ('question_review', '4', '/tools/clinical-review?tab=questions'),
    ('registry_question', '4', '/tools/registries/questions/4/open'),
    ('registry_query', '9', '/tools/registries/queries/9/open'),
  ]) {
    testWidgets('$opens opens its page', (tester) async {
      expect(await open(tester, opens, id), isTrue);
      expect(repo.paths, [path]);
    });
  }

  testWidgets('without its number, or unknown, it opens nothing', (
    tester,
  ) async {
    expect(await open(tester, 'registry_query', null), isFalse);
    expect(await open(tester, 'something_new', '3'), isFalse);
    expect(repo.paths, isEmpty);
  });
}

class HomeCubitFake extends Fake implements HomeCubit {}
