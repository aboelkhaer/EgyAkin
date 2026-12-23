import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../desktop_harness.dart';

const _me = DoctorModel(id: 7, firstName: 'Mohamed', lastName: 'Ibrahim');

class _Server {
  var comments = <CommentModel>[
    const CommentModel(
      id: 1,
      content: 'Creatinine is down to 2.1 today.',
      doctor: DoctorModel(id: 8, firstName: 'Sara', lastName: 'Elhosary'),
    ),
    const CommentModel(id: 2, content: 'Hold the diuretic.', doctor: _me),
  ];
  bool failAdd = false;
}

class _Get extends Fake implements GetPatientCommentsUsecase {
  _Get(this.server);
  final _Server server;
  @override
  Future<Either<Failure, GetPatientCommentsModelResponse>> execute(
    String input,
  ) async =>
      Right(GetPatientCommentsModelResponse(data: [...server.comments]));
}

class _Add extends Fake implements AddPatientCommentsUsecase {
  _Add(this.server);
  final _Server server;
  @override
  Future<Either<Failure, AddPatientCommentsModelResponse>> execute(
    AddCommentUseCaseInput input,
  ) async {
    if (server.failAdd) return Left(Failure(500, 'No connection'));
    server.comments.add(
      CommentModel(id: 3, content: input.content, doctor: _me),
    );
    return const Right(AddPatientCommentsModelResponse());
  }
}

class _Delete extends Fake implements DeletePatientCommentsUsecase {
  final deleted = <String>[];
  @override
  Future<Either<Failure, DeletePatientCommentsModelResponse>> execute(
    String input,
  ) async {
    deleted.add(input);
    return const Right(DeletePatientCommentsModelResponse());
  }
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      AppLocalStrings.permissions:
          '["view-patient-comments","create-patient-comment",'
          '"delete-patient-comment"]',
    });
    final prefs = AppPreferences(await SharedPreferences.getInstance());
    sl.registerSingleton<AppPreferences>(prefs);
    PermissionHelper.clearCache();
  });
  tearDown(() async {
    PermissionHelper.clearCache();
    await sl.reset();
  });

  testWidgets('comments: menu delete, send, and a failed send keeps the text', (
    tester,
  ) async {
    final server = _Server();
    final delete = _Delete();
    final cubit = PatientCommentsCubit(_Get(server), _Add(server), delete);
    addTearDown(cubit.close);
    await pumpDesktop(
      tester,
      const PatientCommentsScreen(
        patientId: '5',
        currentDoctorModel: _me,
        patientName: 'Ahmed Samir',
        accountVerification: true,
        isSyndicateCardRequired: 'Verified',
        currentDoctorPoints: 0,
        currentDoctorRole: 'doctor',
        homeDataModel: HomeModelResponse(verified: true, scoreValue: '0'),
      ),
      providers: [BlocProvider<PatientCommentsCubit>.value(value: cubit)],
    );
    await tester.pumpAndSettle();
    expect(find.text('Hold the diuretic.'), findsOneWidget);
    // Only my own comment has the menu.
    expect(find.byIcon(Icons.more_horiz_rounded), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Potassium 4.8');
    await tester.pump();
    // The app shows one message in a few seconds at most.
    await tester.runAsync(
      () => Future<void>.delayed(
        const Duration(seconds: AppStrings.snackBarDelay, milliseconds: 100),
      ),
    );
    server.failAdd = true;
    await tester.tap(find.text(AppStrings.send));
    await tester.pumpAndSettle();
    // Said in a message; the discussion and the text stay.
    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Hold the diuretic.'), findsOneWidget);
    expect(find.text('Potassium 4.8'), findsOneWidget);

    server.failAdd = false;
    await tester.tap(find.text(AppStrings.send));
    await tester.pumpAndSettle();
    expect(server.comments.last.content, 'Potassium 4.8');
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );

    await tester.tap(find.byIcon(Icons.more_horiz_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.delete));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.areYouSureToDeleteComment), findsOneWidget);
    await tester.tap(find.text(AppStrings.delete).last);
    await tester.pumpAndSettle();
    expect(delete.deleted, ['2']);
    expect(find.text('Hold the diuretic.'), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);
}
