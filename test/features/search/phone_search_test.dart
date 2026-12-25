import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_home/find_by_id_button.dart';
import 'package:flutter_test/flutter_test.dart';

class _Usecase extends Fake implements GetSearchHomeUsecase {
  final inputs = <GetSearchHomeUsecaseInput>[];
  bool offline = false;

  @override
  Future<Either<Failure, GetSearchModelResponse>> execute(
    GetSearchHomeUsecaseInput input,
  ) async {
    inputs.add(input);
    if (offline) return Left(DataSource.noInternetConnection.getFailure());
    return Right(
      GetSearchModelResponse(
        data: GetSearchDataModelResponse(
          patients: const [],
          doses: input.dose != 'ami'
              ? const []
              : const [
                  SearchDataForDosesModelResponse(
                    id: 1,
                    title: 'Amikacin',
                    description: 'Aminoglycoside',
                    dose: '<p>7.5 mg/kg</p><p>every 24 to 48 h</p>',
                  ),
                ],
          doctors: input.doctor != 'ami'
              ? const []
              : const [DoctorModel(id: 9, firstName: 'Amira', lastName: 'S')],
        ),
      ),
    );
  }
}

class _Home extends Fake implements HomeCubit {
  @override
  DoctorModel currentDoctorModel = const DoctorModel(id: 1);
  @override
  HomeModelResponse homeDataModel = const HomeModelResponse();
  @override
  bool get hideClinicalTabs => false;
  @override
  bool get isClosed => false;
  @override
  Stream<HomeState> get stream => const Stream.empty();
  @override
  HomeState get state => const HomeState.initial();
  @override
  Future<void> close() async {}
}

void main() {
  setUp(() => sl.registerSingleton<HomeCubit>(_Home()));
  tearDown(sl.reset);

  late _Usecase usecase;
  late SearchCubit cubit;

  Future<void> pump(
    WidgetTester tester, {
    String card = 'Verified',
    bool patientsOnly = false,
    Set<AppPermissions>? granted,
  }) async {
    PermissionHelper.setGrantedForTest(
      granted ??
          {
            AppPermissions.viewPatientOptionInHomeSearch,
            AppPermissions.searchDoses,
          },
    );
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    usecase = _Usecase();
    cubit = SearchCubit(usecase);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          BlocProvider<SearchCubit>.value(value: cubit),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, __) => MaterialApp(
            home: SearchScreen(
              currentDoctorModel: const DoctorModel(id: 1),
              accountVerification: true,
              isSyndicateCardRequired: card,
              currentDoctorRole: 'Doctor',
              currentDoctorPoints: 0,
              homeDataModel: const HomeModelResponse(),
              patientsOnly: patientsOnly,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(const Duration(milliseconds: 100));
    // Never "start typing" once a letter is there.
    expect(find.text(AppStrings.typeAtLeastOneCharacterToSearch), findsNothing);
    await tester.pump(SearchCubit.typingDelay);
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> end(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await cubit.close();
  }

  testWidgets('searches everything while typing, and X keeps the choice',
      (tester) async {
    await pump(tester);
    expect(
        find.text(AppStrings.typeAtLeastOneCharacterToSearch), findsOneWidget);
    await type(tester, 'ami');
    final sent = usecase.inputs.single;
    expect((sent.patient, sent.dose, sent.doctor), ('ami', 'ami', 'ami'));
    expect(find.textContaining('Amira'), findsOneWidget);
    expect(find.byKey(const ValueKey('search-dose-1')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('search-scope-doctors')));
    await tester.pump(const Duration(seconds: 1));
    expect(usecase.inputs.last.patient, isEmpty);
    expect(usecase.inputs.last.dose, isEmpty);
    await tester.tap(find.byTooltip(AppStrings.clear));
    await tester.pump(const Duration(seconds: 1));
    expect(cubit.scope, SearchScope.doctors);
    expect(
        find.text(AppStrings.typeAtLeastOneCharacterToSearch), findsOneWidget);
    expect(tester.takeException(), isNull);
    await end(tester);
  });

  testWidgets('a dose opens whole and can be copied', (tester) async {
    final copied = <String?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String?);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await pump(tester);
    await type(tester, 'ami');
    await tester.tap(find.byKey(const ValueKey('search-dose-1')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('dose-details')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('dose-copy')));
    await tester.pump();
    expect(copied, ['Amikacin\nAminoglycoside\n7.5 mg/kg\nevery 24 to 48 h']);
    expect(find.text(AppStrings.copied), findsOneWidget);
    await end(tester);
  });

  testWidgets('without internet it says so, and Retry searches again',
      (tester) async {
    await pump(tester);
    usecase.offline = true;
    await type(tester, 'ami');
    expect(find.textContaining('Check your internet'), findsOneWidget);
    expect(find.textContaining(AppStrings.tryDifferentSearchTerms),
        findsNothing);
    usecase.offline = false;
    await tester.tap(find.byKey(const ValueKey('search-retry')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Amira'), findsOneWidget);
    await end(tester);
  });

  testWidgets('no patients without an approved card, no doses without the '
      'permission, and no window over the field', (tester) async {
    await pump(tester, card: 'Required', granted: const {});
    expect(find.byKey(const ValueKey('search-scope-patients')), findsNothing);
    await type(tester, 'ami');
    final sent = usecase.inputs.single;
    expect((sent.patient, sent.dose, sent.doctor), ('', '', 'ami'));
    // Picked by hand: the reason, and the choice stays.
    await tester.tap(find.byKey(const ValueKey('search-scope-doses')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(AppStrings.youDontHavePermissionToSearchDoses),
        findsOneWidget);
    expect(cubit.scope, SearchScope.all);
    await end(tester);
  });

  testWidgets('a very long text stops at the limit', (tester) async {
    await pump(tester, patientsOnly: true);
    await type(tester, 'a' * 300);
    expect(usecase.inputs.single.patient, hasLength(SearchCubit.maxLength));
    expect(usecase.inputs.single.doctor, isEmpty);
    await end(tester);
  });

  test('which texts can be an ID', () {
    expect(typedPatientId('29001011234567')?.typeKey, 'eg_national_id');
    expect(typedPatientId('٢٩٠٠١٠١١٢٣٤٥٦٧')?.value, '29001011234567');
    expect(typedPatientId('0100 123 4567')?.value, '01001234567');
    expect(typedPatientId('1234'), isNull);
    expect(typedPatientId('Ahmed 1234567'), isNull);
  });
}
