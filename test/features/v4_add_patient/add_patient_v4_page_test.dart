import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_add_patient/presentation/add_patient_v4_cubit.dart';
import 'package:egy_akin/features/v4_add_patient/presentation/add_patient_v4_page.dart';
import 'package:egy_akin/features/v4_add_patient/presentation/add_patient_v4_screen.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart' as v4;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

class _Api implements AddPatientApi {
  bool photoFails = false;
  final uploads = <String>[];

  @override
  Future<List<v4.IdentifierType>> identifierTypes() async => throw Exception();

  @override
  Future<v4.LookupResult> lookup({
    required String type,
    required String value,
    String country = 'EG',
  }) async =>
      v4.LookupResult.fromResponse(_c('patients-lookup-none.json'));

  @override
  Future<List<v4.ClassificationNode>> classifications() async =>
      v4.ClassificationNode.listFromResponse(_c('classifications.json'));

  @override
  Future<List<v4.Center>> centers({String? search}) async =>
      v4.Center.listFromResponse(_c('centers.json'));

  @override
  Future<v4.MyCenters> myCenters() async =>
      v4.MyCenters.fromResponse(_c('me-centers.json'));

  @override
  Future<List<v4.PatientListItem>> ownPatients(String name) async => own;

  List<v4.PatientListItem> own = const [];

  @override
  Future<Map<String, List<String>>> registrationOptions() async => const {};

  @override
  Future<({String id, bool existed})> create(Map<String, dynamic> body) async =>
      (id: '45', existed: existed);

  /// An earlier try had already made the file.
  bool existed = false;

  @override
  Future<void> uploadConsent(
    String patientId, {
    required Map<String, dynamic> fields,
    required String filePath,
  }) async {
    uploads.add('$patientId:$filePath');
    if (photoFails) throw Exception('upload');
  }
}

/// The page as the app opens it: `openFile` replaces the page.
Future<AddPatientV4Cubit> _pump(
  WidgetTester tester,
  _Api api,
  List<String> opened,
) async {
  const size = Size(1280, 1800);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
      ],
      child: ScreenUtilInit(
        designSize: responsiveDesignSize(size),
        builder: (_, __) => MaterialApp(
          home: Builder(
            builder: (context) => AddPatientV4Page(
              doctorId: '1',
              api: api,
              openFile: (id) {
                opened.add(id);
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => const Scaffold(body: Text('the file')),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final cubit = tester
      .element(find.byType(AddPatientV4Screen))
      .read<AddPatientV4Cubit>()
    ..setNoId(true)
    ..setName('Ahmed Ali')
    ..setAge('54')
    ..setGender('male')
    ..toggleClassification('aki')
    ..setConsent(ConsentMethod.written);
  await tester.pumpAndSettle();
  return cubit;
}

Future<void> _create(WidgetTester tester) async {
  final f = find.byKey(const ValueKey('add-create'));
  expect(tester.widget<NLPrimaryButton>(f).onPressed, isNotNull);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    sl.registerSingleton<SharedPreferences>(prefs);
  });
  tearDown(() => sl.reset());

  testWidgets('the new file opens and its center is remembered', (
    tester,
  ) async {
    final opened = <String>[];
    final cubit = await _pump(tester, _Api(), opened);
    await _create(tester);
    expect(tester.takeException(), isNull);
    expect(opened, ['45']);
    expect(
      prefs.getKeys().map(prefs.get).join(),
      contains('"center":"${cubit.state.centerId}"'),
    );
  });

  testWidgets('a file an earlier try had made opens, and the doctor is told', (
    tester,
  ) async {
    final opened = <String>[];
    await _pump(tester, _Api()..existed = true, opened);
    await _create(tester);
    expect(opened, ['45']);
    expect(find.byKey(const ValueKey('file-already-created')), findsOneWidget);
  });

  testWidgets('a consent photo that fails is said, and can be sent again', (
    tester,
  ) async {
    final opened = <String>[];
    final api = _Api()..photoFails = true;
    final cubit = await _pump(tester, api, opened);
    cubit.setConsentPhoto('/tmp/consent.jpg');
    await tester.pumpAndSettle();
    await _create(tester);
    // The file opens all the same, with the message over it.
    expect(opened, ['45']);
    expect(find.text('the file'), findsOneWidget);
    expect(find.byKey(const ValueKey('consent-photo-failed')), findsOneWidget);

    api.photoFails = false;
    await tester.tap(find.byType(SnackBarAction));
    await tester.pumpAndSettle();
    expect(api.uploads, ['45:/tmp/consent.jpg', '45:/tmp/consent.jpg']);
    expect(find.byKey(const ValueKey('consent-photo-failed')), findsNothing);
    expect(find.text('Consent photo saved'), findsOneWidget);
  });
}
