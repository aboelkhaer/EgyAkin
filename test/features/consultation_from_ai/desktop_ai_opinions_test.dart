import 'package:dartz/dartz.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

class _History implements GetAiConsultationHistoryUsecase {
  _History(this.response);

  final GetAiConsultationHistoryModelResponse response;

  @override
  Future<Either<Failure, GetAiConsultationHistoryModelResponse>> execute(
    GetAiConsultationHistoryUsecaseInput input,
  ) async => Right(response);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Send implements SendAiConsultationRequestUsecase {
  final requested = <String>[];

  @override
  Future<Either<Failure, SendAIConsultationRequestModelResponse>> execute(
    String patientId,
  ) async {
    requested.add(patientId);
    return Left(Failure(ResponseCode.badRequest, 'No trials left'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _page(ConsultationFromAICubit cubit) => BlocProvider.value(
  value: cubit,
  child: const ConsultationFromAiScreen(patientId: '12'),
);

void main() {
  const history = GetAiConsultationHistoryModelResponse(
    trialCount: 3,
    history: ConsultationHistory(
      currentPage: 1,
      lastPage: 1,
      data: [
        ConsultationData(id: 2, response: '**Assessment:** CKD stage 4'),
        ConsultationData(id: 1, response: 'Stable CKD stage 3b'),
      ],
    ),
  );

  testWidgets('opinions newest first, with trials and Request beside them', (
    tester,
  ) async {
    final send = _Send();
    final cubit = ConsultationFromAICubit(_History(history), send);
    await pumpDesktop(tester, _page(cubit));
    await tester.pumpAndSettle();

    final newest = find.textContaining('CKD stage 4', findRichText: true);
    final older = find.textContaining('Stable CKD', findRichText: true);
    expect(newest, findsOneWidget);
    expect(tester.getTopLeft(newest).dy, lessThan(tester.getTopLeft(older).dy));
    expect(find.textContaining('3', findRichText: true), findsWidgets);

    final card = find.byKey(const ValueKey('ai-request-card'));
    final list = find.byKey(const ValueKey('ai-opinions-list'));
    if (desktopWidths.currentValue! >= 1000) {
      expect(
        tester.getTopLeft(card).dx,
        greaterThan(tester.getTopRight(list).dx),
      );
    } else {
      expect(
        tester.getBottomLeft(card).dy,
        lessThanOrEqualTo(tester.getTopLeft(list).dy),
      );
    }

    await tester.tap(find.byKey(const ValueKey('ai-request-button')));
    await tester.pumpAndSettle();
    expect(send.requested, ['12']);
    expect(find.byKey(const ValueKey('ai-request-button')), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('no opinions yet shows the empty state', (tester) async {
    final cubit = ConsultationFromAICubit(
      _History(
        const GetAiConsultationHistoryModelResponse(
          trialCount: 1,
          history: ConsultationHistory(data: []),
        ),
      ),
      _Send(),
    );
    await pumpDesktop(tester, _page(cubit));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-opinions-list')), findsNothing);
    expect(find.byKey(const ValueKey('ai-request-button')), findsOneWidget);
  }, variant: desktopWidths);
}
