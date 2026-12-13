import 'package:dartz/dartz.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/desktop/desktop_consultations_view.dart';
import 'package:flutter_test/flutter_test.dart';

GetCurrentDoctorConsultationModelResponse _c(
  String id,
  String patient,
  String doctor, {
  bool open = true,
}) => GetCurrentDoctorConsultationModelResponse(
  id: id,
  patientName: patient,
  doctorFirstName: doctor,
  doctorLastName: 'Fouad',
  consultMessage: 'Question about $patient',
  isOpen: open,
  createdAt: DateTime.now().toIso8601String(),
);

class _FakeRepo implements ConsultationRepository {
  @override
  Future<Either<Failure, List<GetCurrentDoctorConsultationModelResponse>>>
  getCurrentDoctorConsultation() async =>
      Right([_c('1', 'Ahmed Samir', 'Mohamed')]);

  @override
  Future<Either<Failure, List<GetCurrentDoctorConsultationModelResponse>>>
  getReceivedConsultation() async => Right([
    _c('2', 'Mona Adel', 'Ahmed'),
    _c('3', 'Fatma El-Sayed', 'Khaled', open: false),
  ]);
}

void main() {
  testWidgets('tabs, search, status filter and selection', (tester) async {
    tester.view.physicalSize = const Size(1300, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _FakeRepo();
    final cubit = ConsultationCubit(
      GetCurrentDoctorConsultationUsecase(repo),
      GetReceivedConsultationUsecase(repo),
    );
    final opened = <String>[];

    await tester.pumpWidget(
      BlocProvider<LocalizationBloc>(
        create: (_) => LocalizationBloc(),
        child: BlocProvider<ConsultationCubit>.value(
          value: cubit,
          child: MaterialApp(
            home: Scaffold(
              body: DesktopConsultationsView(
                currentDoctorModel: const DoctorModel(id: 7),
                homeDataModel: const HomeModelResponse(),
                initialTab: 1,
                detailsBuilder: (context, c, isReceived, onClose) {
                  opened.add('${c.id}-$isReceived');
                  return TextButton(
                    onPressed: onClose,
                    child: Text('details ${c.patientName}'),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mona Adel'), findsOneWidget);
    expect(find.text('Fatma El-Sayed'), findsOneWidget);
    expect(find.text(AppStrings.selectAConsultation), findsOneWidget);

    await tester.tap(find.text(AppStrings.closed).first);
    await tester.pump();
    expect(find.text('Mona Adel'), findsNothing);

    await tester.tap(find.text(AppStrings.all));
    await tester.enterText(find.byType(TextField), 'mona');
    await tester.pump();
    expect(find.text('Fatma El-Sayed'), findsNothing);

    await tester.tap(find.text('Mona Adel'));
    await tester.pump();
    expect(find.text('details Mona Adel'), findsOneWidget);
    expect(opened.last, '2-true');

    await tester.tap(find.text('details Mona Adel'));
    await tester.pump();
    expect(find.text(AppStrings.selectAConsultation), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.text(AppStrings.myConsultations));
    await tester.pump();
    expect(find.text('Ahmed Samir'), findsOneWidget);
    expect(find.text('Mona Adel'), findsNothing);

    await cubit.close();
  });
}
