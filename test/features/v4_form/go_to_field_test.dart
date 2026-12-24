import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/domain/patient_calculations.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_form/presentation/section_form.dart';
import 'package:egy_akin/features/v4_labs/data/lab_trends_api.dart';
import 'package:egy_akin/features/v4_labs/domain/lab_trends.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:egy_akin/features/v4_patient_file/data/patient_file_repository.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_summary.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/v4_patient_file_page.dart';
import 'package:flutter_test/flutter_test.dart';

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

/// The contract form; with [hidden], "DM duration" (310, section 1) shows
/// only while "Creatinine" (71, section 6) has no answer, and it has one.
PatientForm _form({bool hidden = false}) {
  final raw = _c('patient-form.json');
  if (hidden) {
    for (final s in raw['data']['sections'] as List) {
      for (final q in s['questions'] as List) {
        if (q['id'] != 310) continue;
        q['conditions'] = [
          {
            'group': 0,
            'depends_on_question_id': 71,
            'operator': 'not_answered',
            'value': null,
          },
        ];
      }
    }
  }
  return PatientForm.fromResponse(raw);
}

class _Repo implements PatientFileRepository {
  @override
  Future<PatientOverview> overview(String patientId) async {
    final body = _c('patient-overview-owner.json');
    body['data']['features'] = {'lab_trends': true};
    return PatientOverview.fromResponse(body);
  }

  @override
  Future<List<JourneyItem>> journey(String patientId) async => const [];

  @override
  Future<PatientSummary> summary(String patientId) async =>
      throw Exception('no summary');

  @override
  Future<List<PatientFileItem>> files(String patientId) async => const [];
}

class _Api implements PatientApiV4 {
  _Api({this.hidden = false, this.fails = false});

  final bool hidden;
  bool fails;

  @override
  Future<PatientForm> form(String patientId, {String? episodeId}) async {
    if (fails) throw Exception('offline');
    return _form(hidden: hidden);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

/// `GET /calculations` as the server sends it: the question of a missing
/// input, never its section.
class _Labs implements LabTrendsApi {
  @override
  Future<List<PatientCalculation>> calculations(String patientId) async =>
      PatientCalculation.listFromResponse({
        'data': [
          for (final (key, id) in [('fena', 71), ('dm_risk', 310), ('x', 999)])
            {
              'key': key,
              'name': key,
              'status': 'not_calculable',
              'reason': 'missing_inputs',
              'missing_inputs': [
                {
                  'question_id': id,
                  'code': null,
                  'label': 'Field $id',
                  'section_id': null,
                },
              ],
            },
        ],
      });

  @override
  Future<List<LabIndexItem>> labs(String patientId) async => const [];

  @override
  Future<List<OutOfRangeLab>> outOfRange(String patientId) async => const [];

  @override
  Future<LabSeries> series(String patientId, String code, LabRange range) =>
      throw UnimplementedError();
}

final _widths = ValueVariant<double>({390, 1200});

Finder _key(String k) => find.byKey(ValueKey(k));

Future<void> _openLabs(WidgetTester tester, _Api api) async {
  final size = Size(_widths.currentValue!, 900);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DesktopShellScope(
      active: size.width >= 900,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: ScreenUtilInit(
          designSize: responsiveDesignSize(size),
          builder: (_, _) => MaterialApp(
            home: V4PatientFilePage(
              patientId: '45',
              repository: _Repo(),
              api: api,
              labTrendsApi: _Labs(),
              openSections: () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.textContaining('Labs').hitTestable().first);
  await tester.pumpAndSettle();
}

Future<void> _go(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await tester.pumpAndSettle();
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a missing input in Labs opens its section at the field', (
    tester,
  ) async {
    // The Data tab was never opened: its forms are read first.
    await _openLabs(tester, _Api());
    await _go(tester, 'computed-go-fena-71');
    expect(find.byType(SectionFormView), findsOneWidget);
    expect(
      tester.widget<SectionFormView>(find.byType(SectionFormView)).sectionId,
      '6',
    );
    expect(_key('v4-question-71').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: _widths);

  testWidgets('a field another answer hides opens at that answer', (
    tester,
  ) async {
    await _openLabs(tester, _Api(hidden: true));
    await _go(tester, 'computed-go-dm_risk-310');
    expect(_key('v4-question-71').hitTestable(), findsOneWidget);
    expect(
      find.text('Answer "Creatinine" first. The field opens after it.'),
      findsOneWidget,
    );
  }, variant: _widths);

  testWidgets('says so when the form cannot be read, and tries again', (
    tester,
  ) async {
    final api = _Api(fails: true);
    await _openLabs(tester, api);
    await _go(tester, 'computed-go-fena-71');
    expect(find.text("Couldn't load. Try again."), findsWidgets);
    expect(_key('v4-question-71'), findsNothing);

    api.fails = false;
    await _go(tester, 'computed-go-fena-71');
    expect(_key('v4-question-71').hitTestable(), findsOneWidget);
  }, variant: _widths);

  group('fieldFor', () {
    Future<DataTabCubit> cubit({bool hidden = false}) async {
      final c = DataTabCubit(
        loadForm: (_) async => _form(hidden: hidden),
        episodes: const [DataEpisode(id: '7', name: 'CKD')],
        activeClassifications: const {'ckd'},
      );
      addTearDown(c.close);
      await c.load();
      return c;
    }

    test('finds the section with only the question known', () async {
      final c = await cubit();
      for (final episode in ['7', null, 'unknown']) {
        final at = c.fieldFor(episode, '71');
        expect(at?.section.id, '6');
        expect(at?.questionId, '71');
        expect(at?.answerFirst, isNull);
      }
      expect(c.fieldFor('7', '999'), isNull);
    });

    test('a hidden question gives the one that opens it', () async {
      final at = (await cubit(hidden: true)).fieldFor('7', '310');
      expect(at?.section.id, '6');
      expect(at?.questionId, '71');
      expect(at?.answerFirst?.id, '71');
    });
  });
}
