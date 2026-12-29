import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_account/presentation/doctor_tools_page.dart';
import 'package:egy_akin/features/v4_ai/data/ai_api.dart';
import 'package:egy_akin/features/v4_centers/data/centers_api.dart';
import 'package:egy_akin/features/v4_medications/data/medications_api.dart';
import 'package:egy_akin/features/v4_medications/data/templates_api.dart';
import 'package:egy_akin/features/v4_medications/domain/treatment_template.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart' as v4;
import 'package:egy_akin/features/v4_research/data/research_api.dart';
import 'package:egy_akin/features/v4_research/data/research_me_api.dart';
import 'package:flutter_test/flutter_test.dart';

class _Centers extends Fake implements CentersApi {
  @override
  Future<v4.MyCenters> myCenters() async => const v4.MyCenters(
    main: v4.Center(
      id: '1',
      name: 'Mansoura University Hospital',
      city: 'Mansoura',
      governorate: 'Dakahlia',
      verified: true,
    ),
  );

  @override
  Future<v4.AssistantStatus> assistantStatus() async => v4.AssistantStatus.none;
}

class _Ai extends Fake implements AiApi {
  bool fail = false;

  @override
  Future<AiCredits> credits() async {
    if (fail) throw StateError('down');
    return AiCredits(balance: 10, renewsAt: DateTime(2027, 1, 1));
  }
}

class _Templates extends Fake implements TemplatesApi {
  @override
  Future<List<TreatmentTemplate>> templates() async => const [];
}

class _Meds extends Fake implements MedicationsApi {}

class _Me extends Fake implements ResearchMeApi {
  @override
  Future<CertificateStatus> certificates() async =>
      const CertificateStatus(completeCases: 3);
}

class _Research extends Fake implements ResearchApi {
  @override
  Future<ResearchProfile> researchProfile() async => const ResearchProfile();
}

void main() {
  late _Ai ai;

  setUpAll(() async {
    final loader = FontLoader('IBMPlexSans');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(
        File(
          'assets/fonts/ibm_plex/IBMPlexSans-$weight.ttf',
        ).readAsBytes().then(ByteData.sublistView),
      );
    }
    await loader.load();
  });

  setUp(() {
    ai = _Ai();
    sl
      ..registerSingleton<CentersApi>(_Centers())
      ..registerSingleton<AiApi>(ai)
      ..registerSingleton<TemplatesApi>(_Templates())
      ..registerSingleton<MedicationsApi>(_Meds())
      ..registerSingleton<ResearchMeApi>(_Me())
      ..registerSingleton<ResearchApi>(_Research());
  });
  tearDown(sl.reset);

  Future<void> open(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 1100);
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
          builder: (_, __) =>
              const MaterialApp(home: NewLookTheme(child: DoctorToolsPage())),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Rect rect(WidgetTester tester, String key) =>
      tester.getRect(find.byKey(ValueKey(key)));

  for (final width in [320.0, 430.0]) {
    testWidgets('credits and templates sit side by side at $width', (
      tester,
    ) async {
      await open(tester, width);
      final credits = rect(tester, 'ai-credits-row');
      final templates = rect(tester, 'profile-templates-card');
      expect(credits.top, templates.top);
      expect(credits.height, templates.height);
      expect(credits.right, lessThan(templates.left));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('templates take the whole row without credits', (tester) async {
    ai.fail = true;
    await open(tester, 390);
    expect(find.byKey(const ValueKey('ai-credits-row')), findsNothing);
    expect(
      rect(tester, 'profile-templates-card').width,
      rect(tester, 'profile-center-card').width,
    );
  });
}
