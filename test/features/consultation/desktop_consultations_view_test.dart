import 'package:dartz/dartz.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/consultation/data/models/asked_doctor.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/desktop/desktop_consultations_view.dart';
import 'package:egy_akin/features/consultation_details/data/models/lock_or_unlock_consultation_model_response.dart';
import 'package:egy_akin/features/consultation_details/domain/usecases/lock_or_unlock_consultation_usecase.dart';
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

class _FakeDetailsRepo implements ConsultationDetailsRepository {
  final locks = <bool>[];

  @override
  Future<Either<Failure, GetConsultationDetailsModelResponse>>
  getConsultationDetails(String consultationId) async => Right(
    GetConsultationDetailsModelResponse(
      id: consultationId,
      doctorId: '7',
      doctorFirstName: 'Mohamed',
      doctorLastName: 'Ibrahim',
      consultMessage: 'Is it time to start dialysis?',
      isOpen: true,
      createdAt: DateTime.now().toIso8601String(),
      asked: const [
        AskedDoctor(id: '11', name: 'Sara Elhosary', answered: true),
        AskedDoctor(id: '12', name: 'Omar Khaled'),
      ],
      consultationDoctors: const [
        DoctorsConsultationDetailsModelResponse(
          doctorId: '11',
          doctorFirstName: 'Sara',
          doctorLastName: 'Elhosary',
          reply: 'Start calcium gluconate now.',
        ),
        DoctorsConsultationDetailsModelResponse(
          doctorId: '12',
          doctorFirstName: 'Omar',
          doctorLastName: 'Khaled',
          reply: 'No reply available remove this',
        ),
      ],
    ),
  );

  @override
  Future<Either<Failure, AddConsultationReplyModelResponse>>
  addConsultationReply({
    required String consultationId,
    required String reply,
    String? clientId,
  }) async => const Right(AddConsultationReplyModelResponse(message: 'ok'));

  @override
  Future<Either<Failure, LockOrUnlockConsultationModelResponse>>
  lockOrUnlockConsultation(String consultationId, bool isOpen) async {
    locks.add(isOpen);
    return const Right(LockOrUnlockConsultationModelResponse());
  }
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

    await tester.tap(find.text('consultation_closed').first);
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

  testWidgets('details pane: request, doctors, replies; lock updates the row', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _FakeRepo();
    final cubit = ConsultationCubit(
      GetCurrentDoctorConsultationUsecase(repo),
      GetReceivedConsultationUsecase(repo),
    );
    final details = _FakeDetailsRepo();
    sl.registerFactory<ConsultationDetailsCubit>(
      () => ConsultationDetailsCubit(
        GetConsultationDetailsUsecase(details),
        AddConsultationReplyUsecase(details),
        LockOrUnlockConsultationUsecase(details),
      ),
    );
    addTearDown(() => sl.unregister<ConsultationDetailsCubit>());

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<ConsultationCubit>.value(value: cubit),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: DesktopConsultationsView(
              currentDoctorModel: DoctorModel(id: 7),
              homeDataModel: HomeModelResponse(verified: true),
              initialTab: 0,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    Finder rowLabel(String label) => find.descendant(
      of: find.byType(DesktopConsultationRow),
      matching: find.text(label),
    );
    expect(rowLabel('consultation_open'), findsOneWidget);

    await tester.tap(find.text('Ahmed Samir'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Is it time to start dialysis?'), findsOneWidget);
    // Both invited doctors are tagged; only the real answer is a reply.
    expect(find.textContaining('Omar'), findsOneWidget);
    expect(find.text('Start calcium gluconate now.'), findsOneWidget);
    expect(find.text('${AppStrings.replies} · 1'.toUpperCase()), findsOneWidget);
    expect(find.text(AppStrings.openPatient), findsNothing);
    expect(find.byKey(const ValueKey('consultation-reply-field')), findsOneWidget);

    // Closing is under the three dots.
    expect(find.text('Close consultation'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('consultation-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('consultation-lock')));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(details.locks, [false]);
    expect(rowLabel('consultation_closed'), findsOneWidget);
    expect(rowLabel('consultation_open'), findsNothing);
    // Closed: no reply box and no Add doctors.
    expect(find.byKey(const ValueKey('consultation-reply-field')), findsNothing);
    expect(find.text(AppStrings.addDoctors), findsNothing);
    await tester.tap(find.byKey(const ValueKey('consultation-menu')));
    await tester.pumpAndSettle();
    expect(find.text('Reopen'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await cubit.close();
  });

  group('details opened on its own (a pushed page)', () {
    Future<_FakeDetailsRepo> pumpDetails(
      WidgetTester tester,
      double width,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final details = _FakeDetailsRepo();
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
            BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          ],
          child: ScreenUtilInit(
            designSize: responsiveDesignSize(Size(width, 900)),
            builder: (_, __) => MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              BlocProvider<ConsultationDetailsCubit>(
                                create: (_) => ConsultationDetailsCubit(
                                  GetConsultationDetailsUsecase(details),
                                  AddConsultationReplyUsecase(details),
                                  LockOrUnlockConsultationUsecase(details),
                                ),
                                child: const ConsultationDetailsScreen(
                                  currentDoctorModel: DoctorModel(id: 7),
                                  homeDataModel: HomeModelResponse(
                                    verified: true,
                                  ),
                                  isReceivedConsultation: false,
                                  consultationId: '5',
                                  patientName: 'Ahmed Samir',
                                  isOpen: true,
                                ),
                              ),
                        ),
                      ),
                      child: const Text('go'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      return details;
    }

    testWidgets('wide desktop: back in the header, request beside replies', (
      tester,
    ) async {
      await pumpDetails(tester, 1300);

      expect(find.byKey(const ValueKey('consultation-back')), findsOneWidget);
      expect(find.byTooltip(AppStrings.close), findsNothing);
      final request = find.byKey(const ValueKey('consultation-request-card'));
      final replies = find.byKey(const ValueKey('consultation-replies-card'));
      expect(request, findsOneWidget);
      expect(replies, findsOneWidget);
      expect(tester.getTopLeft(request).dx, 40);
      expect(tester.getTopLeft(replies).dx, greaterThan(400));
      expect(tester.getTopRight(replies).dx, 1260);
      expect(
        find.descendant(
          of: request,
          matching: find.text('Is it time to start dialysis?'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: replies,
          matching: find.byKey(const ValueKey('consultation-reply-field')),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('consultation-back')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('go'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('narrow desktop: the request still stands beside the replies', (
      tester,
    ) async {
      await pumpDetails(tester, 960);

      expect(find.byKey(const ValueKey('consultation-back')), findsOneWidget);
      final request = find.byKey(const ValueKey('consultation-request-card'));
      final replies = find.byKey(const ValueKey('consultation-replies-card'));
      expect(
        tester.getTopRight(request).dx,
        lessThan(tester.getTopLeft(replies).dx),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('phone keeps its own screen', (tester) async {
      await pumpDetails(tester, 400);

      expect(find.byKey(const ValueKey('consultation-back')), findsNothing);
      expect(
        find.byKey(const ValueKey('consultation-replies-card')),
        findsNothing,
      );
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
