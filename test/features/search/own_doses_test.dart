import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/search/data/datasources/own_doses_api.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:flutter_test/flutter_test.dart';

const _shared = SearchDataForDosesModelResponse(
  id: 1,
  title: 'Amikacin',
  dose: '7.5 mg/kg',
);

SearchDataForDosesModelResponse _mine(String status, {String? note}) =>
    SearchDataForDosesModelResponse.fromJson({
      'id': 8,
      'title': 'Amikacin in dialysis',
      'dose': '5 mg/kg',
      'description': 'After the session',
      'mine': true,
      'status': status,
      'review_note': ?note,
    });

class _Usecase extends Fake implements GetSearchHomeUsecase {
  List<SearchDataForDosesModelResponse> doses = [_shared];
  int searches = 0;

  @override
  Future<Either<Failure, GetSearchModelResponse>> execute(
    GetSearchHomeUsecaseInput input,
  ) async {
    searches++;
    return Right(
      GetSearchModelResponse(
        data: GetSearchDataModelResponse(
          patients: const [],
          doses: doses,
          doctors: const [],
        ),
      ),
    );
  }
}

class _Doses implements OwnDosesApi {
  final calls = <String>[];
  bool refuse = false;

  @override
  Future<SearchDataForDosesModelResponse> add(DoseWords words) async {
    calls.add('add ${words.title} | ${words.dose} | ${words.description}');
    if (refuse) {
      throw const PatientApiException(
        PatientApiFailure.invalid,
        errors: {
          'title': ['You already have a dose with this name.'],
        },
      );
    }
    return _mine('own');
  }

  @override
  Future<SearchDataForDosesModelResponse> update(
    int id,
    DoseWords words,
  ) async {
    calls.add('update $id ${words.dose}');
    return _mine('own');
  }

  @override
  Future<SearchDataForDosesModelResponse> suggest(int id) async {
    calls.add('suggest $id');
    return _mine('suggested');
  }

  @override
  Future<void> delete(int id) async => calls.add('delete $id');
}

class _Home extends Fake implements HomeCubit {
  @override
  DoctorModel currentDoctorModel = const DoctorModel(id: 1);
  @override
  HomeModelResponse homeDataModel = const HomeModelResponse();
  @override
  String currentDoctorRole = 'doctor';
  @override
  bool hideClinicalTabs = false;
  @override
  bool get isClosed => false;
  @override
  Stream<HomeState> get stream => const Stream.empty();
  @override
  HomeState get state => const HomeState.initial();
  @override
  Future<void> close() async {}
}

/// A doctor's own doses, found and written in the search.
void main() {
  late _Usecase usecase;
  late _Doses api;
  late _Home home;
  late SearchCubit cubit;

  setUp(() {
    home = _Home();
    api = _Doses();
    usecase = _Usecase();
    sl
      ..registerSingleton<HomeCubit>(home)
      ..registerSingleton<OwnDosesApi>(api);
    PatientApiSwitch.apply(4);
  });
  tearDown(() async {
    PatientApiSwitch.apply(3);
    await sl.reset();
  });

  Finder key(String name) => find.byKey(ValueKey(name));

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> search(WidgetTester tester) async {
    PermissionHelper.setGrantedForTest({AppPermissions.searchDoses});
    tester.view.physicalSize = const Size(375, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
          builder: (_, __) => const MaterialApp(
            home: SearchScreen(
              currentDoctorModel: DoctorModel(id: 1),
              accountVerification: true,
              isSyndicateCardRequired: 'Verified',
              currentDoctorRole: 'Doctor',
              currentDoctorPoints: 0,
              homeDataModel: HomeModelResponse(),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'ami');
    await tester.pump(SearchCubit.typingDelay);
    await settle(tester);
  }

  Future<void> write(WidgetTester tester, String field, String text) async {
    await tester.enterText(
      find.descendant(of: key(field), matching: find.byType(EditableText)),
      text,
    );
    await tester.pump();
  }

  Future<void> end(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await cubit.close();
    // What was said stays a few seconds.
    await tester.pump(const Duration(seconds: 10));
  }

  testWidgets('a dose that is not there is written and searched again', (
    tester,
  ) async {
    usecase.doses = [];
    await search(tester);
    // Among everything, an empty answer may be about a patient or a doctor.
    expect(key('own-dose-add'), findsNothing);
    await tester.tap(key('search-scope-doses'));
    await settle(tester);
    await tester.tap(key('own-dose-add'));
    await settle(tester);
    expect(
      find.text('Only you see it. You can suggest it for every doctor later.'),
      findsOneWidget,
    );
    // The name starts with what was searched for.
    expect(
      find.descendant(of: key('own-dose-title'), matching: find.text('ami')),
      findsOneWidget,
    );
    await tester.tap(key('own-dose-save'), warnIfMissed: false);
    await settle(tester);
    expect(api.calls, isEmpty, reason: 'no dose yet');
    await write(tester, 'own-dose-title', 'Amikacin in dialysis');
    await write(tester, 'own-dose-dose', '5 mg/kg');
    final before = usecase.searches;
    usecase.doses = [_mine('own')];
    await tester.tap(key('own-dose-save'));
    await settle(tester);
    expect(api.calls, ['add Amikacin in dialysis | 5 mg/kg | ']);
    expect(find.text('Saved with your doses'), findsOneWidget);
    expect(usecase.searches, greaterThan(before));
    expect(key('search-own-dose-8'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await end(tester);
  });

  testWidgets('a refused dose keeps the words and says why', (tester) async {
    api.refuse = true;
    await search(tester);
    await tester.tap(key('own-dose-add'));
    await settle(tester);
    await write(tester, 'own-dose-dose', '5 mg/kg');
    await tester.tap(key('own-dose-save'));
    await settle(tester);
    expect(
      find.text('You already have a dose with this name.'),
      findsOneWidget,
    );
    expect(find.text('5 mg/kg'), findsOneWidget);
    await end(tester);
  });

  testWidgets('a medical reviewer is told every doctor will see it', (
    tester,
  ) async {
    home.currentDoctorRole = 'medical_reviewer';
    await search(tester);
    await tester.tap(key('own-dose-add'));
    await settle(tester);
    expect(find.text('Every doctor will see it.'), findsOneWidget);
    await end(tester);
  });

  testWidgets('one sent back shows the note, and can be suggested again', (
    tester,
  ) async {
    usecase.doses = [_shared, _mine('sent_back', note: 'Name the source.')];
    await search(tester);
    expect(
      find.text('Yours, sent back by the medical reviewer'),
      findsOneWidget,
    );
    await tester.tap(key('search-own-dose-8'));
    await settle(tester);
    expect(find.textContaining('Name the source.'), findsOneWidget);
    await tester.tap(key('own-dose-suggest'));
    await settle(tester);
    expect(api.calls, ['suggest 8']);
    expect(find.text('Sent for medical review'), findsOneWidget);
    await end(tester);
  });

  testWidgets('one that waits is not suggested twice; deleting asks first', (
    tester,
  ) async {
    usecase.doses = [_mine('suggested')];
    await search(tester);
    await tester.tap(key('search-own-dose-8'));
    await settle(tester);
    expect(key('own-dose-suggest'), findsNothing);
    await tester.tap(key('own-dose-delete'));
    await settle(tester);
    expect(find.text('Delete this dose?'), findsOneWidget);
    expect(api.calls, isEmpty);
    await tester.tap(key('nl-question-yes'));
    await settle(tester);
    expect(api.calls, ['delete 8']);
    await end(tester);
  });

  testWidgets('a shared dose has no buttons, and a member writes none', (
    tester,
  ) async {
    await search(tester);
    await tester.tap(key('search-dose-1'));
    await settle(tester);
    expect(key('own-dose-edit'), findsNothing);
    await end(tester);
    home.hideClinicalTabs = true;
    await search(tester);
    expect(key('own-dose-add'), findsNothing);
    await end(tester);
  });
}
