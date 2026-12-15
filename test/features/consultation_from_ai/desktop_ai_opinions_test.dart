import 'package:dartz/dartz.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

class _History implements GetAiConsultationHistoryUsecase {
  _History(this.response, {this.olderPage});

  final GetAiConsultationHistoryModelResponse response;

  /// Returned for page 2.
  final GetAiConsultationHistoryModelResponse? olderPage;
  final pages = <int>[];

  @override
  Future<Either<Failure, GetAiConsultationHistoryModelResponse>> execute(
    GetAiConsultationHistoryUsecaseInput input,
  ) async {
    pages.add(input.page);
    return Right(input.page == 2 ? olderPage! : response);
  }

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

  testWidgets('older opinions load when the first page fits the window', (
    tester,
  ) async {
    const older = GetAiConsultationHistoryModelResponse(
      trialCount: 3,
      history: ConsultationHistory(
        currentPage: 2,
        lastPage: 2,
        data: [ConsultationData(id: 0, response: 'First visit opinion')],
      ),
    );
    final history = _History(
      const GetAiConsultationHistoryModelResponse(
        trialCount: 3,
        history: ConsultationHistory(
          currentPage: 1,
          lastPage: 2,
          data: [ConsultationData(id: 1, response: 'Latest opinion')],
        ),
      ),
      olderPage: older,
    );
    final cubit = ConsultationFromAICubit(history, _Send());
    await pumpDesktop(tester, _page(cubit));
    await tester.pumpAndSettle();

    expect(history.pages, [1, 2]);
    expect(
      find.textContaining('First visit', findRichText: true),
      findsOneWidget,
    );
  }, variant: desktopWidths);

  testWidgets('Request is off with no trials left', (tester) async {
    final send = _Send();
    final cubit = ConsultationFromAICubit(
      _History(
        const GetAiConsultationHistoryModelResponse(
          trialCount: 0,
          history: ConsultationHistory(data: []),
        ),
      ),
      send,
    );
    await pumpDesktop(tester, _page(cubit));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ai-request-button')));
    await tester.pumpAndSettle();
    expect(send.requested, isEmpty);
  }, variant: desktopWidths);

  testWidgets('dark RTL: opinions and the request card build', (tester) async {
    final cubit = ConsultationFromAICubit(_History(history), _Send());
    await pumpDesktop(tester, _page(cubit), dark: true, rtl: true);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('ai-request-card')), findsOneWidget);
  }, variant: desktopWidths);
}
