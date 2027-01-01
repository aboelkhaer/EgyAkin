import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_form/presentation/section_form.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/v4_question_field.dart';
import 'package:flutter_test/flutter_test.dart';

/// A date of birth writes the age beside it. An age in another section is
/// left to the server: saved there alone, a wrong one would never be asked
/// about.
Map<String, dynamic> _q(int id, String name, Map<String, dynamic> more) => {
  'id': id,
  'question': name,
  'type': 'string',
  'conditions': <dynamic>[],
  'allowed_states': <String>[],
  'answer': null,
  ...more,
};

Map<String, dynamic> _section(int id, List<Map<String, dynamic>> questions) => {
  'id': id,
  'key': 's$id',
  'name': 'Section $id',
  'sort': id,
  'scope_default': 'patient',
  'questions': questions,
};

Future<DataTabCubit> _pump(WidgetTester tester, {required bool apart}) async {
  tester.view.physicalSize = const Size(390, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final age = _q(7, 'Age', {
    'role': 'age',
    'answer': {'value': '54', 'state': 'answered', 'source': 'manual'},
  });
  final born = _q(325, 'Date of birth', {
    'type': 'date',
    'code': 'shared_date_of_birth',
  });
  final cubit = DataTabCubit(
    loadForm: (_) async => PatientForm.fromResponse({
      'data': {
        'sections': [
          if (apart) _section(1, [age]),
          _section(15, [if (!apart) age, born]),
        ],
      },
    }),
    episodes: const [DataEpisode(id: '7', name: 'AKI')],
    answerHistory: (_) async => const [],
    saveAnswers: (_) async => throw UnimplementedError(),
  );
  await cubit.load();
  addTearDown(cubit.close);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
      ],
      child: ScreenUtilInit(
        designSize: responsiveDesignSize(const Size(390, 3000)),
        builder: (_, __) => MaterialApp(
          home: Scaffold(
            body: BlocProvider.value(
              value: cubit,
              child: const SingleChildScrollView(
                child: SectionFormView(episodeId: '7', sectionId: '15'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return cubit;
}

Future<void> _born(WidgetTester tester, DateTime? day) async {
  tester
      .widgetList<V4QuestionField>(find.byType(V4QuestionField))
      .firstWhere((f) => f.question.id == '325')
      .onChanged(
        day == null
            ? null
            : FormAnswer(value: day.toIso8601String().substring(0, 10)),
      );
  await tester.pumpAndSettle();
}

void main() {
  final now = DateTime.now();

  testWidgets('beside the date the age follows it, and comes back without it', (
    tester,
  ) async {
    final cubit = await _pump(tester, apart: false);
    await _born(tester, DateTime(now.year - 30));
    expect(cubit.state.drafts['7']?['7']?.value, '30');
    expect(
      find.text('Age is worked out from this date: 30 years.'),
      findsOneWidget,
    );

    await _born(tester, null);
    expect(cubit.state.drafts['7']?.containsKey('7'), isFalse);
  });

  testWidgets('an age in another section waits for the save of the date', (
    tester,
  ) async {
    final cubit = await _pump(tester, apart: true);
    await _born(tester, DateTime(now.year, now.month, now.day));
    expect(cubit.state.drafts['7']?.keys, ['325']);
    expect(
      find.text('Age is worked out from this date: less than a month.'),
      findsOneWidget,
    );
  });
}
