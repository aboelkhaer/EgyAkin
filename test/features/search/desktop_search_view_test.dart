import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/search/presentation/widgets/desktop/desktop_search_view.dart';
import 'package:flutter_test/flutter_test.dart';

/// Content widths: a 900px window minus the sidebar, a small laptop, and a
/// wide screen.
final _widths = ValueVariant<double>({652, 1000, 1440});

Future<void> _pumpDesktop(WidgetTester tester, Widget app) =>
    tester.pumpWidget(DesktopShellScope(active: true, child: app));

class _FakeUsecase extends Fake implements GetSearchHomeUsecase {
  final inputs = <GetSearchHomeUsecaseInput>[];

  @override
  Future<Either<Failure, GetSearchModelResponse>> execute(
    GetSearchHomeUsecaseInput input,
  ) async {
    inputs.add(input);
    return Right(
      GetSearchModelResponse(
        data: GetSearchDataModelResponse(
          patients: input.patient.isEmpty
              ? const []
              : const [
                  PatientHomeDataModel(
                    id: 7,
                    name: 'Ahmed Samir',
                    hospital: 'Mansoura University Hospital',
                    egfr: 38,
                    doctor: DoctorModel(firstName: 'Mohamed', lastName: 'Ibrahim'),
                  ),
                ],
          doses: input.dose.isEmpty
              ? const []
              : const [
                  SearchDataForDosesModelResponse(
                    id: 1,
                    title: 'Amikacin',
                    description: 'Aminoglycoside',
                    dose: '7.5 mg/kg every 24 to 48 h',
                  ),
                ],
        ),
      ),
    );
  }
}

void main() {
  testWidgets('desktop search: pills, grouped results, Ctrl K focus', (
    tester,
  ) async {
    tester.view.physicalSize = Size(_widths.currentValue!, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final usecase = _FakeUsecase();
    final cubit = SearchCubit(usecase);
    addTearDown(cubit.close);
    final opened = <int?>[];

    await _pumpDesktop(tester, 
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, __) => MaterialApp(
            home: Scaffold(
              body: DesktopSearchView(
                cubit: cubit,
                patientsOnly: false,
                showFilters: true,
                hint: 'Search...',
                onSearch: () => cubit.getSearchHome(true),
                onOpenPatient: (p) => opened.add(p.id),
                onOutcome: (_) {},
                onAddComment: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.typeAtLeastOneCharacterToSearch),
        findsOneWidget);

    // Searches by itself a moment after the last key, once.
    final field0 = find.byKey(const ValueKey('desktop-search-field'));
    await tester.enterText(field0, 'a');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(AppStrings.typeAtLeastOneCharacterToSearch), findsNothing);
    await tester.enterText(field0, 'ami');
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    expect(usecase.inputs.map((i) => i.dose), ['ami']);
    expect(find.byKey(const ValueKey('search-doses-card')), findsOneWidget);
    await tester.enterText(field0, '');
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.typeAtLeastOneCharacterToSearch),
        findsOneWidget);

    // All searches patients and doses; both cards show with counts.
    await tester.tap(find.byKey(const ValueKey('search-scope-all')));
    await tester.enterText(
        find.byKey(const ValueKey('desktop-search-field')), 'am');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(usecase.inputs.last.patient, 'am');
    expect(usecase.inputs.last.dose, 'am');
    expect(find.byKey(const ValueKey('search-patients-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('search-doses-card')), findsOneWidget);
    expect(find.text('${AppStrings.patients} 1'), findsOneWidget);
    expect(find.textContaining('Amikacin', findRichText: true), findsOneWidget);

    // Doses only re-runs the search without patients.
    await tester.tap(find.byKey(const ValueKey('search-scope-doses')));
    await tester.pumpAndSettle();
    expect(usecase.inputs.last.patient, isEmpty);
    expect(find.byKey(const ValueKey('search-patients-card')), findsNothing);
    expect(find.byKey(const ValueKey('search-doses-card')), findsOneWidget);

    // Patients only; the row opens the patient.
    await tester.tap(find.byKey(const ValueKey('search-scope-patients')));
    await tester.pumpAndSettle();
    expect(usecase.inputs.last.dose, isEmpty);
    expect(find.byKey(const ValueKey('search-doses-card')), findsNothing);
    await tester.tap(find.text('Ahmed Samir'));
    expect(opened, [7]);

    // The shell's Ctrl/Cmd+K handler focuses the field.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    DesktopShellController.instance.searchFocusHandler!();
    await tester.pump();
    final field = tester.widget<TextField>(
        find.byKey(const ValueKey('desktop-search-field')));
    expect(field.focusNode!.hasFocus, isTrue);

    // Clear resets to the idle state.
    await tester.tap(find.byTooltip(AppStrings.clear));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.typeAtLeastOneCharacterToSearch),
        findsOneWidget);
  }, variant: _widths);
}
