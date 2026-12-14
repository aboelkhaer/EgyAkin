import 'package:dartz/dartz.dart' show Either, Right;
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/poll_voters/presentation/cubit/poll_voters_cubit.dart';
import 'package:egy_akin/features/poll_voters/presentation/pages/poll_voters_screen.dart';
import 'package:egy_akin/features/score_history/presentation/widgets/desktop/desktop_score_history.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

class _Scores extends Fake implements GetScoreHistoryUsecase {
  @override
  Future<Either<Failure, GetDoctorProfileScoreModelResponse>> execute(
    GetScoreHistoryUsecaseInput input,
  ) async => Right(
    GetDoctorProfileScoreModelResponse(
      data: GetDoctorProfileScoreDataModelResponse(
        lastPage: 2,
        data: [
          ScoreModel(
            score: '${input.page + 2}',
            action: 'Action ${input.page}',
            updateAt: '2026-01-01T00:00:00Z',
          ),
        ],
      ),
    ),
  );
}

class _Voters extends Fake implements GetPollVotersUsecase {
  @override
  Future<Either<Failure, GetPollVotersModelResponse>> execute(
    GetPollVotersUsecaseInput input,
  ) async => const Right(
    GetPollVotersModelResponse(
      data: [DoctorModel(id: 8, firstName: 'Sara', lastName: 'Elhosary')],
    ),
  );
}

void main() {
  tearDown(() => sl.reset());

  testWidgets('score history opens as a dialog and loads more', (tester) async {
    sl.registerSingleton<GetScoreHistoryUsecase>(_Scores());
    await pumpDesktop(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () =>
              showDesktopScoreHistory(context: context, doctorId: '7'),
          child: const Text('open'),
        ),
      ),
      providers: const [],
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Action 1'), findsOneWidget);
    expect(find.text('+3'), findsOneWidget);
    expect(
      tester.getSize(find.byType(DesktopScoreHistory)).width,
      lessThanOrEqualTo(640),
    );

    await tester.tap(find.text(AppStrings.loadMore));
    await tester.pumpAndSettle();
    expect(find.text('Action 2'), findsOneWidget);
    expect(find.text(AppStrings.loadMore), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('poll voters list in a dialog', (tester) async {
    final cubit = PollVotersCubit(_Voters());
    addTearDown(cubit.close);
    await pumpDesktop(
      tester,
      const Material(
        child: PollVotersScreen(
          pollId: '1',
          optionId: '2',
          currentDoctorModel: DoctorModel(id: 7),
          homeDataModel: HomeModelResponse(),
        ),
      ),
      providers: [BlocProvider<PollVotersCubit>.value(value: cubit)],
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.voters), findsOneWidget);
    expect(find.byType(AppDoctorName), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);
}
