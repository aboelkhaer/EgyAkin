import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/domain/form_status.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/v4_question_field.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/weeks_days_field.dart';
import 'package:egy_akin/features/v4_registries/data/registries_api.dart';
import 'package:egy_akin/features/v4_registries/domain/registry_models.dart';
import 'package:egy_akin/features/v4_registries/presentation/suggestions_banner.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(390, 1200);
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
        builder: (_, __) => MaterialApp(
          home: NewLookTheme(
            child: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: child,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

FormQuestion _q(Map<String, Object?> raw) =>
    FormQuestion.fromJson({'id': 501, 'question': 'Gestational age', ...raw})!;

class _Api implements RegistriesApi {
  final accepted = <List<String>>[];

  @override
  Future<List<RegistrySuggestion>> suggestions(String patientId) async =>
      RegistrySuggestion.listFromResponse({
        'data': [
          {
            'id': 90,
            'kind': 'population',
            'classification_key': 'pregnancy',
            'message': 'Add Pregnancy to this patient?',
          },
        ],
      });

  @override
  Future<List<RegistrySuggestion>?> accept(
    String patientId,
    List<String> ids,
  ) async {
    accepted.add(ids);
    return const [];
  }

  @override
  Future<List<RegistrySuggestion>?> dismiss(
    String patientId,
    List<String> ids,
  ) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('weeks + days: split and format', () {
    expect(WeeksDays.split('228'), (32, 4));
    expect(WeeksDays.split(null), isNull);
    expect(WeeksDays.format(228), '32 w 4 d');
    expect(WeeksDays.format('7', lang: 'ar'), '1 أسبوع 0 يوم');
  });

  testWidgets('weeks + days field stores total days, hard limits', (
    tester,
  ) async {
    FormAnswer? last;
    await _pump(
      tester,
      V4QuestionField(
        question: _q({'type': 'double', 'input_format': 'weeks_days'}),
        answer: const FormAnswer(value: '228'),
        status: QuestionStatus.answered,
        onChanged: (a) => last = a,
      ),
    );
    expect(find.byKey(const ValueKey('weeks-days-501')), findsOneWidget);
    expect(find.text('32'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('days-501')), '6');
    expect(last!.value, '230');

    // Days above 6 and weeks above 45 are refused.
    await tester.enterText(find.byKey(const ValueKey('days-501')), '9');
    expect(last!.value, '230');
    await tester.enterText(find.byKey(const ValueKey('weeks-501')), '50');
    expect(last!.value, '230');
    await tester.enterText(find.byKey(const ValueKey('weeks-501')), '40');
    expect(last!.value, '286');
  });

  testWidgets('lookup with several items shows chips, stores codes', (
    tester,
  ) async {
    FormAnswer? last;
    await _pump(
      tester,
      V4QuestionField(
        question: _q({
          'question': 'Organisms',
          'type': 'lookup',
          'dictionary_key': 'organisms',
          'input_format': 'multiple',
        }),
        answer: const FormAnswer(value: ['ECOLI', 'KPNEU']),
        status: QuestionStatus.answered,
        onChanged: (a) => last = a,
      ),
    );
    expect(find.byKey(const ValueKey('lookup-chip-ECOLI')), findsOneWidget);
    expect(find.byKey(const ValueKey('lookup-chip-KPNEU')), findsOneWidget);
    tester
        .widget<InputChip>(find.byKey(const ValueKey('lookup-chip-ECOLI')))
        .onDeleted!();
    await tester.pumpAndSettle();
    expect(last!.value, ['KPNEU']);
  });

  testWidgets('suggested population: Confirm and population_confirmed', (
    tester,
  ) async {
    final api = _Api();
    final events = <String, Map<String, Object>>{};
    final cubit = SuggestionsCubit(api, '45', track: (e, p) => events[e] = p)
      ..load();
    await _pump(
      tester,
      BlocProvider.value(value: cubit, child: const SuggestionsBanner()),
    );
    expect(
      find.byKey(const ValueKey('suggestion-population-90')),
      findsOneWidget,
    );
    expect(find.text('Suggested group'), findsOneWidget);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(api.accepted.single, ['90']);
    expect(events['population_confirmed'], {'key': 'pregnancy'});
    await cubit.close();
  });
}
