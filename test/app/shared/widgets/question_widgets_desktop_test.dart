import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hosts [child] in a window [width] px wide inside a form.
Future<GlobalKey<FormState>> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 1440,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final formKey = GlobalKey<FormState>();
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: SingleChildScrollView(child: child),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return formKey;
}

QuestionModel _question(List<dynamic> values, {bool mandatory = false}) =>
    QuestionModel(
      id: 7,
      question: 'Q',
      type: 'select',
      values: values,
      mandatory: mandatory,
    );

void main() {
  group('BuildSelectValueQuestion on desktop', () {
    Widget select({
      required List<dynamic> values,
      dynamic selected,
      ValueChanged<dynamic>? onChanged,
      String? Function(dynamic)? validator,
    }) => BuildSelectValueQuestion(
      questionList: [_question(values)],
      index: 0,
      isAddPatient: true,
      overlayLeadingInset: 0,
      showFieldBorder: true,
      selected: selected,
      formData: const {},
      validator: validator,
      onChanged: onChanged,
      onChangedForOtherField: (_) {},
    );

    testWidgets('2 options show segmented buttons', (tester) async {
      dynamic changed;
      await _pump(
        tester,
        select(values: const ['Male', 'Female'], onChanged: (v) => changed = v),
      );
      expect(find.byType(AppSegmentedChoice), findsOneWidget);
      await tester.tap(find.text('Female'));
      expect(changed, 'Female');
    });

    testWidgets('tapping the chosen option clears it', (tester) async {
      dynamic changed = 'unset';
      await _pump(
        tester,
        select(
          values: const ['Yes', 'No'],
          selected: 'Yes',
          onChanged: (v) => changed = v,
        ),
      );
      await tester.tap(find.text('Yes'));
      expect(changed, '');
    });

    testWidgets('validator error shows under the segmented buttons', (
      tester,
    ) async {
      final form = await _pump(
        tester,
        select(values: const ['Yes', 'No'], validator: (_) => 'Required'),
      );
      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);
    });

    testWidgets('4 or more options keep the dropdown', (tester) async {
      await _pump(tester, select(values: const ['A', 'B', 'C', 'D']));
      expect(find.byType(AppSegmentedChoice), findsNothing);
      expect(find.text(AppStrings.choose), findsOneWidget);
      expect(
        tester.getSize(find.text(AppStrings.choose)).height,
        lessThanOrEqualTo(AppSize.control),
      );
    });

    testWidgets('phone width keeps the dropdown for 2 options', (tester) async {
      await _pump(tester, select(values: const ['Yes', 'No']), width: 390);
      expect(find.byType(AppSegmentedChoice), findsNothing);
    });
  });

  group('BuildMultipleValueQuestion on desktop', () {
    Widget multiple({
      required List<dynamic> selected,
      required ValueChanged<dynamic> onToggle,
    }) => BuildMultipleValueQuestion(
      questionList: [
        _question(const ['A', 'B', 'C']),
      ],
      index: 0,
      initialValue: '',
      validator: (_) => null,
      onChanged: (_) {},
      listContainOther: selected,
      options: const ['A', 'B', 'C'],
      selectedOptions: selected,
      onToggleOption: onToggle,
      children: const [Text('phone chip')],
    );

    testWidgets('shows chips and toggles through the callback', (tester) async {
      dynamic toggled;
      await _pump(
        tester,
        multiple(selected: const ['B'], onToggle: (v) => toggled = v),
      );
      expect(find.byType(AppChipsChoice), findsOneWidget);
      expect(find.text('phone chip'), findsNothing);
      await tester.tap(find.text('C'));
      expect(toggled, 'C');
    });

    testWidgets('phone width keeps the caller chips', (tester) async {
      await _pump(
        tester,
        multiple(selected: const [], onToggle: (_) {}),
        width: 390,
      );
      expect(find.byType(AppChipsChoice), findsNothing);
      expect(find.text('phone chip'), findsOneWidget);
    });
  });

  group('BuildStringValueQuestions on desktop', () {
    testWidgets('compact field is 44px tall', (tester) async {
      await _pump(
        tester,
        BuildStringValueQuestions(
          questionList: [_question(const [])],
          index: 0,
          compact: true,
          onChanged: (_) {},
          validator: (_) => null,
        ),
      );
      final field = find.byType(TextField);
      final box = find.ancestor(of: field, matching: find.byType(Container));
      expect(tester.getSize(box.first).height, AppSize.control);
    });
  });
}
