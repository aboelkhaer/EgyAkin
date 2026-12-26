import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/consultation_details/presentation/cubit/consultation_details_state.dart';
import 'package:egy_akin/features/consultation_details/data/models/lock_or_unlock_consultation_model_response.dart';
import 'package:egy_akin/features/consultation_details/domain/usecases/lock_or_unlock_consultation_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

class _Server implements ConsultationDetailsRepository {
  final replies = <(String, String?)>[];
  Completer<Either<Failure, AddConsultationReplyModelResponse>>? reply;
  bool? canReply;
  List<DoctorsConsultationDetailsModelResponse> doctors = const [];
  Either<Failure, LockOrUnlockConsultationModelResponse> lock = const Right(
    LockOrUnlockConsultationModelResponse(),
  );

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
      consultationDoctors: doctors,
      canReply: canReply,
    ),
  );

  @override
  Future<Either<Failure, AddConsultationReplyModelResponse>>
  addConsultationReply({
    required String consultationId,
    required String reply,
    String? clientId,
  }) {
    replies.add((reply, clientId));
    return (this.reply = Completer()).future;
  }

  @override
  Future<Either<Failure, LockOrUnlockConsultationModelResponse>>
  lockOrUnlockConsultation(String consultationId, bool isOpen) async => lock;
}

void main() {
  late _Server server;
  late ConsultationDetailsCubit cubit;

  setUp(() {
    server = _Server();
    cubit = ConsultationDetailsCubit(
      GetConsultationDetailsUsecase(server),
      AddConsultationReplyUsecase(server),
      LockOrUnlockConsultationUsecase(server),
    );
  });
  tearDown(() => cubit.close());

  final failed = Left<Failure, AddConsultationReplyModelResponse>(
    Failure(ResponseCode.recieveTimeOut, 'Time out'),
  );
  const sent = Right<Failure, AddConsultationReplyModelResponse>(
    AddConsultationReplyModelResponse(message: 'Sent'),
  );

  Future<String?> send(
    String text,
    Either<Failure, AddConsultationReplyModelResponse> answer,
  ) async {
    final sending = cubit.addConsultationReply(
      consultationId: '5',
      reply: text,
    );
    server.reply!.complete(answer);
    await sending;
    return server.replies.last.$2;
  }

  bool? locked() => cubit.state.maybeMap(
    loaded: (state) => state.isLocked,
    orElse: () => null,
  );

  test('a second try with the same text keeps the id', () async {
    await cubit.getConsultationDetails('5');
    final first = await send('Start now', failed);
    expect(first, isNotNull);
    expect(await send('Start now', sent), first);
    // Sent: the same words again are a new reply.
    expect(await send('Start now', failed), isNot(first));
  });

  test('another text is another reply', () async {
    await cubit.getConsultationDetails('5');
    final first = await send('Start now', failed);
    expect(await send('Start tomorrow', sent), isNot(first));
  });

  test('a closed consultation stays closed when opening it fails', () async {
    await cubit.getConsultationDetails('5');
    await cubit.lockOrUnlockConsultation('5', false);
    expect(locked(), isTrue);
    server.lock = Left(Failure(500, 'No'));
    await cubit.lockOrUnlockConsultation('5', true);
    expect(locked(), isTrue);
  });

  for (final width in [390.0, 1440.0]) {
    testWidgets('$width: a removed doctor keeps their words; one who may not '
        'answer has no box', (tester) async {
      server
        ..canReply = false
        ..doctors = const [
          DoctorsConsultationDetailsModelResponse(
            id: '1',
            doctorId: '3',
            doctorFirstName: 'Mona',
            doctorLastName: 'Samir',
            reply: 'Start dialysis today',
            isRemoved: true,
          ),
        ];
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        DesktopShellScope(
          active: width >= 900,
          child: MultiBlocProvider(
            providers: [
              BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
              BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
              BlocProvider<ConsultationDetailsCubit>.value(value: cubit),
            ],
            child: ScreenUtilInit(
              designSize: responsiveDesignSize(Size(width, 900)),
              builder: (_, __) => const MaterialApp(
                home: Scaffold(
                  body: ConsultationDetailsScreen(
                    currentDoctorModel: DoctorModel(id: 8),
                    homeDataModel: HomeModelResponse(verified: true),
                    isReceivedConsultation: true,
                    consultationId: '5',
                    patientName: 'Ahmed Samir',
                    isOpen: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('Start dialysis today'), findsOneWidget);
      expect(find.text('No longer in the consultation'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('phone: the text stays in the box until the reply is sent', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<ConsultationDetailsCubit>.value(value: cubit),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => const MaterialApp(
            home: ConsultationDetailsScreen(
              currentDoctorModel: DoctorModel(id: 7),
              homeDataModel: HomeModelResponse(verified: true),
              isReceivedConsultation: true,
              consultationId: '5',
              patientName: 'Ahmed Samir',
              isOpen: true,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    final box = find.byType(TextField);
    final sendButton = find.byIcon(Icons.send_rounded);
    String text() => tester.widget<TextField>(box).controller!.text;
    expect(sendButton, findsNothing);

    await tester.enterText(box, 'Start calcium gluconate');
    await tester.pump();
    await tester.tap(sendButton);
    await tester.pump();
    expect(text(), 'Start calcium gluconate');
    expect(sendButton, findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    server.reply!.complete(failed);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(text(), 'Start calcium gluconate');

    // The message about the failure covers the box until it is closed.
    await tester.tap(find.byType(SnackBarAction));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(sendButton);
    await tester.pump();
    server.reply!.complete(sent);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(server.replies, hasLength(2));
    expect(server.replies.toSet(), hasLength(1));
    expect(text(), isEmpty);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 5));
  });
}
